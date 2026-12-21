require 'bibtex'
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
cards=SiteRecords.classify(entries,projects,SiteRecords.research)
rules=data('review_exceptions')
blocked=->(url,status) { rules.fetch('unverified_external_links',[]).any? { |x| x['url']==url && x['status']==status && x['reviewed'] && !x['reason'].to_s.empty? } }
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
def request(url,api=false)
  args=['curl','-q','-gsS','--proto','=https','--connect-timeout','6','--max-time','18','--max-filesize',api ? '2000000' : '200000','-w',"\n%{http_code}"]
  args+=['-L','--max-redirs','5','-I'] unless api
  body,_,ok=Open3.capture3(*args,'--',url)
  status=body.lines.last.to_i
  [ok.success? ? status : 0,body.lines[0...-1].join]
end
resources.each do |url,pairs|
  ids=pairs.map(&:first).join(', ')
  note[r,"#{ids} use different resource fields for #{url}"] if pairs.map(&:last).uniq.size>1
  if (m=url.match(%r{\Ahttps://github\.com/([\w.-]+)/([\w.-]+)(?:/|$)}))
    code,body=request("https://api.github.com/repos/#{m[1]}/#{m[2].delete_suffix('.git')}",true)
    if code==200
      repo=JSON.parse(body)
      note[r,"#{ids} archived repository #{url}"] if repo['archived']
      note[r,"#{ids} disabled repository #{url}"] if repo['disabled']
      next if url.sub(%r{/$},'')==repo['html_url']
    elsif code==301
      note[r,"#{ids} repository moved. Review #{url}"]
    end
  end
  status,_=request(url)
  if [0,404,410,405].include?(status)
    out,_,ok=Open3.capture3('curl','-q','-gsSL','--proto','=https','--max-redirs','5','--max-time','18','--range','0-4095','--max-filesize','2000000','-o','/dev/null','-w','%{http_code}','--',url)
    status=ok.success? ? out.to_i : 0
  end
  if [404,410].include?(status)
    note[r,"#{ids} possible missing or private resource (#{status}) #{url}"]
  elsif !(200..299).cover?(status) && !blocked[url,status]
    note[u,"#{ids} #{status.zero? ? 'Connection failed' : status} #{url}"]
  end
  note[u,"#{ids} could not verify archive status for #{url}"] if m && code!=200
end
report=["# Monthly research review","","#{keys.size} papers · #{projects.size} projects · #{resources.size} distinct resource links · #{news.size} announcements","","Review only. A missing association can be intentional. A blocked request does not prove a resource is unavailable.",""]
[b,r,u].each do |section|
  report << "## #{section} (#{issues[section].uniq.size})"
  report << "No findings." if issues[section].empty?
  issues[section].uniq.each{|s|report << "- <code>#{CGI.escapeHTML(s)}</code>"}
  report << ""
end
report << "## Abstract coverage"
report << "#{keys.size-missing.size} papers with abstracts. #{missing.size} without a full abstract."
report << "Abstracts to review: #{CGI.escapeHTML(pending.join(', '))}" if pending.any?
report << ""
report << "## Previously reviewed exceptions (#{exceptions.size})"
report << "None currently apply." if exceptions.empty?
exceptions.each { |line| report << "- #{CGI.escapeHTML(line)}" }
File.write('research-review.md',report.join("\n")+"\n")
puts report
File.open(ENV.fetch('GITHUB_STEP_SUMMARY','report.md'),'a'){|file|file.puts report}
