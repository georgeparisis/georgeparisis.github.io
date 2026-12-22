require 'bibtex'
require 'nokogiri'
require 'uri'
require 'json'
require 'cgi'
require 'set'
errors, notes = [], []
root = File.expand_path('_site')
docs = Dir['_site/**/*.html'].to_h do |file|
  [file.delete_prefix('_site').sub(/index\.html$/, ''), Nokogiri::HTML5(File.read(file))]
end
pub = docs.fetch('/publications/')
papers = pub.css('.paper-entry')
bib = BibTeX.open('_bibliography/papers.bib')
errors << 'BibTeX parse errors' unless bib.errors.empty?
entries = bib.data.grep(BibTeX::Entry)
keys = entries.map(&:key)
raw_keys = File.read('_bibliography/papers.bib').scan(/^\s*@(?>article|inproceedings|misc)\s*[{(]\s*([^,\s]+)/i).flatten
errors << 'Missing or unparsed bibliography entries' if keys.empty? || keys.sort != raw_keys.sort
def duplicates(values)
  values.tally.select { |_,n| n>1 }.keys
end
duplicates(raw_keys.map(&:downcase)).each { |k| errors << "Duplicate BibTeX key #{k}" }
ids = papers.map { |p| p['id'].to_s.delete_prefix('paper-') }
errors << 'Rendered paper IDs do not match source keys' unless ids.sort == keys.sort
labels, dois = [], {}
def norm(text)
  text.to_s.downcase.gsub(/[^a-z0-9]/,'')
end
# Reviewed exceptions use BibTeX keys and normalised titles, not display numbers.
accepted = []
require_relative '../_plugins/site_records'
rules=YAML.safe_load_file('_data/review_exceptions.yml', permitted_classes:[Date])
no_link=rules.fetch('no_link')
titles = {}
entries.each do |entry|
  k = entry.key
  card=SiteRecords.paper(entry)
  field = ->(name) { card[name.to_s].to_s.strip }
  type = entry.type.to_s
  group = field[:category]
  prefix = type=='article' ? 'J' : type=='misc' ? 'P' : group=='workshop' ? 'W' : 'C'
  label = field[:displayid].empty? ? k : field[:displayid]
  labels << label
  name = k
  path="/publications/#{k}/"
  detail=docs[path]
  errors << "#{k}: number and URL disagree" unless label==k && detail && (type=='misc' ? !detail.at_css('.where').text.include?("[#{k}]") : detail.at_css('.where').text.start_with?("[#{k}]")) && norm(detail.at_css('h1')&.text)==norm(field[:title])
  errors << "#{k}: incorrect details link" unless papers.find { |node| node['id']=="paper-#{k}" }&.at_css('.paper-tools a')&.[]('href')==path
  errors << "#{name}: wrong series" unless label.match?(/\A#{prefix}[1-9]\d*\z/)
  if type=='inproceedings' && !%w[conference workshop].include?(group)
    errors << "#{name}: set category to conference or workshop"
  end
  required = [:author,:year,:title,:byline,:venue] + { 'article'=>[:journal], 'inproceedings'=>[:booktitle], 'misc'=>[:eprint,:preprint] }.fetch(type,[])
  required.each { |f| errors << "#{name}: missing #{f}" if field[f].empty? }
  errors << "#{name}: invalid year" unless field[:year].match?(/\A\d{4}\z/)
  former=field[:formerkey]
  unless former.empty?
    old="/publications/#{former}/"
    errors << "#{k}: incorrect former URL" unless docs[old]&.at_css('meta[http-equiv="refresh"]')&.[]('content')=="0; url=#{path}"
    errors << "#{k}: former URL in sitemap" if File.read('_site/sitemap.xml').include?("#{old}</loc>")
  end
  parent=field[:extends]
  unless parent.empty?
    earlier="/publications/#{parent}/"
    errors << "#{k}: missing version links" unless detail.at_css(".paper-version a[href='#{earlier}']") && docs[earlier]&.at_css(".paper-version a[href='#{path}']")
  end
  title=norm(field[:title])
  if titles[title]
    previous_key, previous_name = titles[title]
    reviewed = rules.fetch('duplicate_titles').any? { |v| v['keys'].sort==[previous_key,k].sort && norm(v['title'])==title }
    (reviewed ? accepted : notes) << "#{name}: same title as #{previous_name}"
  end
  titles[title]=[k,name]
  doi=field[:doi].downcase.sub(%r{\A(?:https?://(?:dx\.)?doi\.org/|doi:\s*)},'')
  unless doi.empty?
    errors << "#{name}: duplicate DOI with #{dois[doi]}" if dois[doi]
    dois[doi]=name
    notes << "#{name}: check DOI syntax" unless doi.match?(%r{\A10\.\d{4,9}/\S+\z})
  end
  if [:doi,:url,:pdf,:preprint].all? { |f| field[f].empty? }
    reviewed = no_link.key?(k) && title == norm(no_link[k])
    (reviewed ? accepted : notes) << "#{name}: no DOI, URL, PDF or preprint recorded"
  end
  paper=papers.find { |p| p['id']=="paper-#{k}" }
  next unless paper
  errors << "#{name}: missing or incorrect number or BibTeX" unless paper['data-label']==label && paper.at_css('details summary') && paper.at_css('pre')&.text&.start_with?("@#{type}{#{label},")
  notes << "#{name}: no research area" if paper['data-areas'].to_s.strip.empty?
  [:code,:dataset,:archiveurl,:preprint,:pdf,:ratesource].each do |f|
    value=field[f]
    next if value.empty?
    urls=paper.css('a[href]').map { |a| a['href'] }
    notes << "#{name}: check #{f} in rendered links" unless urls.include?(value) || urls.include?(value.sub('/abs/','/pdf/'))
  end
  notes << "#{name}: acceptance rate without source" if !field[:rate].empty? && field[:ratesource].empty?
end
duplicates(labels).each { |label| errors << "Duplicate public number #{label}" }
%w[J C W].each do |letter|
  numbers=labels.grep(/^#{letter}/).map { |l| l[1..].to_i }.sort
  errors << "Check gaps in #{letter} series: #{numbers}" unless numbers==(1..numbers.size).to_a
end
links=Hash.new { |h,k| h[k]=[] }
home='https://georgeparisis.github.io'
announcements=docs.fetch('/news/').css('.iv-event')
events=docs.fetch('/').css('.iv-news .iv-event')
signature=->(a) { [a['href'],a.at_css('time')['datetime']] }
about=YAML.safe_load(File.read('_pages/about.md').split(/^---\s*$/,3).fetch(1))
limit=about['sections'].include?('news') ? about.fetch('news_limit',6) : 0
archive=announcements.map(&signature)
errors << 'Homepage news differs from archive' unless events.map(&signature)==archive.first(limit)
errors << 'Missing archive link' if limit>0 && archive.size>limit && !docs['/'].at_css('.iv-news a[href="/news/"]')
errors << 'News dates out of order' unless archive.map(&:last)==archive.map(&:last).sort.reverse
actual=archive.select { |href,_| href.start_with?('/publications/') }
expected=entries.filter_map do |entry|
  date=entry[:newsdate].to_s.strip
  next if date.empty?
  target="/publications/#{entry.key}/"
  a=announcements.find { |row| row['href']==target }
  errors << "#{entry.key}: incorrect news title" unless a && norm(a.at_css('small')&.text)==norm(entry[:title])
  errors << "#{entry.key}: missing research link" unless docs[target]&.at_css('.topic-links a')
  [target,date]
end
errors << 'News links differ from bibliography' unless actual.sort==expected.sort
errors << 'Duplicate paper announcements' if docs.values.any? { |d| d.at_css('.iv-paper-news') }
docs.each do |path,d|
  duplicates(d.css('[id]').map{|el|el['id']}).each { |id| errors << "#{path}: duplicate HTML id #{id}" }
  d.css('a[href],img[src],script[src],link[rel=stylesheet][href]').each do |el|
    raw=(el['href']||el['src']).strip
    next if raw.match?(/\A(?:mailto|tel|data|javascript):/i)
    notes << "#{path}: whitespace in link #{raw.inspect}" if raw.match?(/[[:space:]]/)
    begin
      uri=URI.join(home+path,URI::DEFAULT_PARSER.escape(raw,/[^[:ascii:]]| /))
      if uri.host != 'georgeparisis.github.io'
        if el.name=='a' && %w[http https].include?(uri.scheme)
          uri.fragment=nil
          links[uri.to_s] << path
        end
        next
      end
      target=URI::DEFAULT_PARSER.unescape(uri.path)
      target+='/' if docs.key?(target+'/')
      target=target.sub(/\/index\.html$/,'/')
      file=File.expand_path('.'+target,root)
      unless docs.key?(target) || (file.start_with?(root+'/') && File.file?(file))
        errors << "#{path}: missing #{raw}"
        next
      end
      if docs[target] && !uri.fragment.to_s.empty?
        id=URI::DEFAULT_PARSER.unescape(uri.fragment)
        errors << "#{path}: missing anchor #{raw}" unless docs[target].at_xpath('//*[@id=$id]',nil,{'id'=>id})
      end
    rescue URI::Error, ArgumentError
      errors << "#{path}: malformed URL #{raw}"
    end
  end
end
require_relative 'regression'
Regression.run(docs,entries,errors)
# Include the landing pages even when a P record only displays its PDF.
entries.each do |entry|
  link=entry[:preprint].to_s
  links[link] << "/publications/#{entry.key}/" if link.start_with?('https://arxiv.org/abs/')
end
File.write('links.json',links.to_json)
lines=["### Site integrity", "", "#{docs.size} pages · #{keys.size} papers · #{announcements.size} announcements · #{links.size} external destinations", ""]
[['Errors',errors],['Review',notes],['Previously reviewed',accepted]].each do |kind,list|
  lines << "**#{kind} (#{list.uniq.size})**" << ''
  list.uniq.each { |msg| lines << "- <code>#{CGI.escapeHTML(msg)}</code>" }
  lines << ''
end
File.open(ENV.fetch('GITHUB_STEP_SUMMARY','report.md'),'a'){ |f| f.puts lines }
puts lines
puts '::warning::Review metadata findings in the job summary.' unless notes.empty?
abort 'Site integrity checks failed. See job summary.' unless errors.empty?
