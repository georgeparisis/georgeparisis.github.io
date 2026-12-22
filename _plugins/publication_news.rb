require 'bibtex'
require 'date'
require_relative 'project_records'
require_relative 'paper_versions'
require_relative 'site_records'

module Jekyll
  class PublicationNews < Generator
    priority :highest

    def generate(site)
      data=site.data
      SiteRecords.enrich(data)
      profile=data.fetch('profile')
      %w[email linkedin_username scholar_userid orcid_id].each { |k| site.config[k]=profile[k] }
      site.config['title']=profile['name']
      site.config['description']="#{profile['name']}, #{profile['current_titles'].join(' and ')} at #{profile['institution']}. Research, publications and teaching."
      home=site.pages.find { |p| p.url=='/' }.data
      home['profile']=profile
      parts=home.fetch('sections')
      valid=%w[background leadership research selected_publications news]
      raise 'Check sections in about.md for duplicates or unknown names' unless parts.is_a?(Array) && parts.uniq==parts && (parts-valid).empty?
      data['home_sections']=parts
      limit=home.fetch('news_limit',6)
      raise 'news_limit must be a non-negative integer' unless limit.is_a?(Integer) && limit>=0
      research=data.fetch('research')
      pages=site.collections.fetch('research').docs.to_h { |doc| [File.basename(doc.path,'.md'),doc] }
      research['areas']=pages.transform_values { |doc| doc.data.slice('title','order','summary','description','topics') }
      events = []
      entries = BibTeX.open(site.in_source_dir('_bibliography', 'papers.bib')).data.grep(BibTeX::Entry)
      home['has_picks']=entries.any? { |e| e[:selected].to_s=='true' }
      data['cards']=SiteRecords.classify(entries,data.fetch('projects'),research)
      data['research_list']=research['areas'].values.sort_by { |area| SiteRecords.area_rank(area['id'],area) }
      data['research_list'].each do |area|
        page=pages.fetch(area['id'])
        raise "Missing research page #{area['url']}" unless page
        if area['topics'].size==1
          label=research['topics'].fetch(area['topics'].first)
          topic_keys=data['cards'].values.select { |f| f['topic_labels'].include?(label) }.map { |f| f['key'] }
          area['filter']=label if topic_keys.sort==area['papers'].sort
        end
        area['filter'] ||= area['title']
        page.data.merge!('area_id'=>area['id'],'title'=>area['title'],'description'=>area['description'],'research_order'=>area['order'],
                         'paper_keys'=>area['papers'],'filter_name'=>area['filter'])
      end
      aliases, versions, duplicates = PaperVersions.resolve(entries, site.data.fetch('projects'), site.data.fetch('research_resources').fetch('labels',{}))
      data['project_view']=ProjectRecords.prepare(data['projects'],data['project_settings'],research['areas'],site.time.to_date)
      site.data['paper_versions'] = versions
      duplicates.each_value { |ids| Jekyll.logger.warn "Check duplicate preprints: #{ids.join(', ')}" }
      aliases.each do |former, key|
        path = "/publications/#{former}/"
        target = "/publications/#{key}/"
        redirect = PageWithoutAFile.new(site, site.source, "publications/#{former}", 'index.html')
        redirect.data.merge!('layout'=>nil, 'permalink'=>path, 'sitemap'=>false)
        redirect.content = <<~HTML
          <!doctype html><html lang="en-GB"><head><meta charset="utf-8">
          <title>Publication #{key} | George Parisis</title>
          <link rel="canonical" href="#{site.config['url']}#{target}">
          <meta http-equiv="refresh" content="0; url=#{target}">
          </head><body><main><h1>Publication moved</h1>
          <a href="#{target}">Continue to publication #{key}</a></main></body></html>
        HTML
        site.pages << redirect
      end
      entries.each do |paper|
        value = ->(field) { paper[field].to_s.strip }
        next if value[:newsdate].empty?
        date = value[:newsdate]
        unless date.match?(/\A\d{4}-\d{2}-\d{2}\z/) && Date.iso8601(date).iso8601 == date
          raise "Invalid newsdate for #{paper.key}"
        end
        title = value[:newstitle]
        if title.empty?
          title = case paper.type.to_s
                  when 'article' then "Paper accepted at #{value[:journal]}"
                  when 'misc' then "New preprint on #{value[:howpublished].empty? ? 'arXiv' : value[:howpublished]}"
                  else "Paper accepted at #{value[:venue]} #{value[:year]}"
                  end
        end
        events << {'date'=>date, 'title'=>title, 'paper_title'=>value[:title],
                   'url'=>"/publications/#{paper.key}/"}
      end
      docs = site.collections.fetch('news').docs
      # Ignore old paper announcement files during a staged migration.
      docs.reject! { |doc| doc.data['paper_news'] }
      docs.each do |doc|
        next unless doc.data['standalone'] && doc.write?
        events << {'date'=>doc.date.strftime('%F'), 'title'=>doc.data.fetch('title'), 'url'=>doc.url}
      end
      site.data['announcements'] = events.sort_by { |e| [e['date'], e['url']] }.reverse
    end
  end
end
