require 'bibtex'
require_relative '../_plugins/project_records'
require 'yaml'
require 'json'
require 'cgi'
require 'open3'
require 'uri'
require 'date'

def data(name)
  YAML.safe_load_file("_data/#{name}.yml", permitted_classes:[Date])
end
def norm(s)
  s.to_s.downcase.gsub(/[^[:alnum:]]/,'')
end
def present(s)
  !s.to_s.strip.empty?
end
issues = Hash.new { |h,k| h[k]=[] }
note = ->(section,msg){issues[section] << msg}
b='Bibliography'
r='Resources and associations'
u='Access could not be verified'
source=File.read('_bibliography/papers.bib')
bib=BibTeX.parse(source)
entries=bib.data.grep(BibTeX::Entry)
abort 'Cannot parse bibliography' if entries.empty? || !bib.errors.empty?
keys=entries.map(&:key)
refs=data('research_resources')
projects=data('projects')
require_relative '../_plugins/paper_versions'
require_relative '../_plugins/site_records'
research=SiteRecords.research
homepage='Homepage'
SiteRecords.profile_roles(data('profile')).each { |msg| note[homepage,msg] }
about=YAML.safe_load(File.read('_pages/about.md').split(/^---\s*$/,3).fetch(1))
if about['sections'].include?('selected_publications') && entries.none? { |e| e[:selected].to_s=='true' }
  note[homepage,'No publications are selected for the homepage']
end
ranks=research['areas'].values.map { |area| area['order'] }
note[homepage,'Research areas need distinct positive integer order values'] unless ranks.uniq==ranks && ranks.all? { |n| n.is_a?(Integer) && n>0 }
cards=SiteRecords.classify(entries,projects,research)
rules=data('review_exceptions')
_,_,duplicates=PaperVersions.resolve(entries,projects,refs.fetch('labels',{}))
duplicates.each_value { |ids| note[b,"Review duplicate preprint links for #{ids.join(', ')}"] }
news=entries.select { |entry| present(entry[:newsdate]) }
linked=projects.flat_map do |project|
  ids=Array(project['papers'])
  (ids-keys).each { |k| note[r,"#{project['id']} references unknown paper #{k}"] }
  ids
end
labels=refs.fetch('labels',{})
(labels.keys-keys).each { |k| note[r,"Resource label for unknown paper #{k}"] }
names=Hash.new { |h,k| h[k]=[] }
resources=Hash.new { |h,k| h[k]=[] }
# Match permanent keys and titles. Display numbers may change.
no_project=rules.fetch('no_project')
no_abstract=rules.fetch('no_abstract')
exceptions=[]
missing=[]
pending=[]
entries.each do |e|
  k=e.key
  f=->(field){cards.fetch(k)[field.to_s].to_s.strip}
  id=f[:displayid].empty? ? k : f[:displayid]
  title=norm(f[:title])
  if f[:status]=='accepted'
    note[b,"#{id} accepted: check final publication metadata"] if f[:year].to_i<Date.today.year || !f[:doi].empty? || !f[:pages].empty?
    note[b,"#{id} accepted for over a year: verify publication status"] if !f[:newsdate].empty? && Date.iso8601(f[:newsdate]) < (Date.today << 12)
  end
  cat=f[:category]
  reviewed=rules['conference_category'].key?(k) && title==norm(rules['conference_category'][k])
  note[b,"#{id} conference entry mentions workshop, poster or demo"] if !reviewed && cat=='conference' && [f[:booktitle],f[:presentation],f[:venue]].join(' ').match?(/\b(workshops?|wkshps|posters?|demos?)\b/i)
  note[b,"#{id} acceptance rate and source are incomplete"] if f[:rate].empty? != f[:ratesource].empty?
  note[b,"#{id} missing journal volume"] if e.type==:article && f[:volume].empty? && f[:status]!='accepted' && f[:year].to_i<Date.today.year
  note[b,"#{id} no pages or article number"] if [:article,:inproceedings].include?(e.type) && f[:pages].empty? && f[:articleno].empty? && f[:status]!='accepted' && f[:year].to_i<Date.today.year && f[:presentation].empty?
  unless present(f[:abstract])
    missing << id
    if no_abstract.key?(k) && title==norm(no_abstract[k]) && f[:presentation]=='Presentation'
      exceptions << "#{id} — workshop presentation without an available original abstract"
    else
      pending << id
    end
    note[b,"#{id} has neither abstract nor summary"] unless present(f[:synopsis])
  end
  if e[:author].respond_to?(:map)
    authors=e[:author].map do |person|
      surname=person.last.to_s
      names[norm(surname)] << [surname,id]
      [person.first.to_s.split.map{|part| norm(part)[0]}.join,surname].join
    end
    expected=norm(authors.join)
    actual=norm(f[:byline].gsub(/\band\b/i,''))
    note[b,"#{id} check author initials, spelling or order against byline"] unless expected==actual || norm(e[:author].map{|n| n.first.to_s+n.last.to_s}.join)==actual
  end
  urls=refs.fetch('fields').filter_map do |field|
    url=f[field.to_sym]
    next if url.empty?
    resources[url] << [id,field]
    url
  end
  note[r,"#{id} has a resource label but no resource URL"] if labels.key?(k) && urls.empty?
  if urls.any? && !linked.include?(k)
    if no_project.key?(k) && title==norm(no_project[k])
      exceptions << "#{id} — no associated project"
    else
      note[r,"#{id} has resources but no project association. Check whether a project applies."]
    end
  end
end
names.each_value do |pairs|
  note[b,"Check surname variants #{pairs.uniq.inspect}"] if pairs.map(&:first).uniq.size>1
end
require_relative 'link_checker'
project_section='Projects and funding'
view=ProjectRecords.prepare(projects,data('project_settings'),SiteRecords.research['areas'])
view['warnings'].each { |msg| note[project_section,msg] }
project_links=Hash.new { |h,k| h[k]=[] }
projects.each do |project|
  Array(project['resources']).each do |link|
    project_links[link['url']] << "Project #{project['id']} (#{link['label']})"
  end
end
targets=resources.to_h do |url,pairs|
  ids=pairs.map(&:first).uniq
  note[r,"#{ids.join(', ')} use different resource fields for #{url}"] if pairs.map(&:last).uniq.size>1
  [url,ids]
end
project_links.each { |url,ids| (targets[url] ||= []).concat(ids) }
sup_section='Supervision records'
groups,stats,findings=SiteRecords.supervision_data(data('supervisions'),entries)
findings.each { |msg| note[sup_section,msg] }
groups.each do |group|
  group['items'].each do |person|
    next unless person['thesis'] && person.fetch('website',true)
    (targets[person['thesis']] ||= []) << "Thesis: #{person['name']}"
  end
end
rows=LinkChecker.new.run(targets)
rows.each do |row|
  context="#{row.sources.join(', ')} #{row.url}"
  note[r,"#{row.repo}: #{context}"] if row.repo
  case row.state
  when 'Potentially broken'
    note[r,"#{context} — #{row.detail}"]
  when 'Unverified'
    note[u,"#{context} — #{row.detail}"]
  end
end
report=["# Monthly research review","","#{keys.size} papers · #{projects.size} projects · #{resources.size} distinct resource links · #{news.size} announcements","","Review only. A missing association can be intentional. A blocked request does not prove a resource is unavailable.",""]
[b,r,homepage,project_section,sup_section,u].each do |section|
  report << "## #{section} (#{issues[section].uniq.size})"
  report << "No findings." if issues[section].empty?
  issues[section].uniq.each{|s|report << "- <code>#{CGI.escapeHTML(s)}</code>"}
  report << ""
end
report << "## Project statistics"
report.concat(view['stats'].map { |line| "- #{line}" })
report << ''
report << "Grant figures use count_grants categories only. These are recorded project values, not personal income or an audited funding total. Publication records cover all projects. Allocations are part of awards, not additional income. Missing amounts are omitted. Includes non-displayed records."
report << ""
report << "## Public supervision counts"
report << "#{stats['active']} current PhD records · #{stats['completed']} completed PhDs · #{stats['associates']} research associate appointments"
report << ""
report << "## Abstract coverage"
report << "#{keys.size-missing.size} papers with abstracts. #{missing.size} without a full abstract."
report << "Abstracts to review: #{CGI.escapeHTML(pending.join(', '))}" if pending.any?
report << ""
report << "## Previously reviewed exceptions (#{exceptions.size})"
report << "None currently apply." if exceptions.empty?
exceptions.each { |line| report << "- #{CGI.escapeHTML(line)}" }
report << ""
report.concat(LinkChecker.report(rows))
puts "::warning::Research records or links need review. See report." if [b,r,homepage,project_section,sup_section,u].any? { |section| issues[section].any? } || pending.any?
File.write('research-review.md',report.join("\n")+"\n")
puts report
File.open(ENV.fetch('GITHUB_STEP_SUMMARY','report.md'),'a'){|file|file.puts report}
