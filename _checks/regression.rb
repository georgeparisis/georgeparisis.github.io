require 'open3'
module Regression
  def self.capture(*cmd)
    value,status=Open3.capture2(*cmd)
    abort "Cannot inspect CV using #{cmd.first}" unless status.success?
    value
  end

  def self.run(docs,entries,errors)
    home=docs.fetch('/')
    menu=->(page){page.css('#main-links a').map { |a| a['href'] }}
    # Derive the expected menu from each source page's front matter.
    expected=['/']
    Dir['_pages/*'].each do |path|
      fields=YAML.safe_load(File.read(path).split(/^---\s*$/,3).fetch(1))
      expected << fields.fetch('permalink') if fields['nav'] && fields['permalink']!='/'
    end
    docs.each do |path,page|
      next if path.match?(%r{\A/google[0-9a-f]+\.html\z}) || page.at_css('meta[http-equiv="refresh"]')
      errors << "#{path}: missing or duplicate navigation" unless menu[page].sort==expected.uniq.sort && menu[page]==menu[home]
    end
    picks=entries.select { |e| e[:selected].to_s=='true' }
    parts=YAML.safe_load(File.read('_pages/about.md').split(/^---\s*$/,3).fetch(1)).fetch('sections')
    picks.each { |e| errors << "Missing selected paper #{e.key}" unless docs.key?("/publications/#{e.key}/") }
    expected_picks=parts.include?('selected_publications') ? picks : []
    actual=home.css('a.pick').map { |a| a['href'] }
    errors << 'Selected publications differ from BibTeX' unless actual.sort==expected_picks.map { |e| "/publications/#{e.key}/" }.sort
    areas=SiteRecords.research.fetch('areas')
    urls=home.css('.iv-research-areas a').map { |a| a['href'] }
    errors << 'Research area list or order differs' unless urls==(parts.include?('research') ? areas.sort_by { |k,a| SiteRecords.area_rank(k,a) }.map { |k,_| "/research/#{k}/" } : [])
    index=JSON.parse(docs.fetch('/publications/').at_css('#research-filters').text).to_h { |a| [a.fetch('id'),a] }
    sitemap=Nokogiri::XML(File.read('_site/sitemap.xml')) { |c| c.strict }.remove_namespaces!.xpath('//loc').map { |n| URI(n.text).path }
    areas.each do |key,area|
      url="/research/#{key}/"
      errors << "#{url}: missing or duplicate sitemap entry" unless sitemap.count(url)==1
      ids=entries.select { |e| SiteRecords.list(e[:areas]).include?(key) || !(area['topics'] & SiteRecords.list(e[:topics])).empty? }.map(&:key)
      errors << "#{url}: incorrect filter" unless index.fetch(key).fetch('papers').sort==ids.sort
      visible=docs.fetch(url).css('.research-papers a').map { |a| a['href'].split('/').last }
      errors << "#{url}: incorrect recent papers" unless visible.uniq.size==[5,ids.size].min && (visible-ids).empty?
      entries.each do |e|
        page=docs.fetch("/publications/#{e.key}/")
        errors << "#{e.key}: mismatch for #{key}" if !!page.at_css(".topic-links a[href='#{url}']") != ids.include?(e.key)
      end
    end
    pdf='_site/George-Parisis-CV.pdf'
    text=capture('pdftotext',pdf,'-')
    links=capture('pdfinfo','-url',pdf).lines.map { |l| l.split.last }.compact.grep(%r{/publications/})
    base=YAML.safe_load_file('_config.yml').fetch('url')
    ids=entries.reject { |e| e.type==:misc }.map(&:key)
    errors << 'CV publication links differ from bibliography' unless links.sort==ids.map { |k| "#{base}/publications/#{k}/" }.sort
    errors << 'CV numbering, preprints or readability failed' unless text.scan(/\[([CJWP]\d+)\]/).flatten.sort==ids.sort && !text.match?(/^Preprints\s*$/) && text.include?(YAML.safe_load_file('_data/profile.yml')['name'])
    errors << 'Repository documentation leaked into Pages' if File.exist?('_site/docs') || !Dir['_site/Website-Maintenance*'].empty?
    %w[gp-400.webp gp.webp gp.jpg].each do |f|
      errors << "Missing or oversized portrait #{f}" unless File.size?("_site/assets/img/#{f}").to_i.between?(1,600000)
    end
    puts "Checked #{ids.size} CV records, #{areas.size} areas and #{picks.size} selected papers"
  end
end
