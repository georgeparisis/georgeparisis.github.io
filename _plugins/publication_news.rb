require 'bibtex'
require 'date'
require_relative 'paper_versions'

module Jekyll
  class PublicationNews < Generator
    priority :highest

    def generate(site)
      areas = {}
      events = []
      entries = BibTeX.open(site.in_source_dir('_bibliography', 'papers.bib')).data.grep(BibTeX::Entry)
      aliases, versions, duplicates = PaperVersions.resolve(entries, site.data.fetch('projects'), site.data.fetch('research_resources').fetch('labels',{}))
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
        value[:topics].split(';').map(&:strip).reject(&:empty?).uniq.each do |topic|
          (areas[topic] ||= []) << paper.key
        end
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
      site.data['publication_areas'] = areas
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
