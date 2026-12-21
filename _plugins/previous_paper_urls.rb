# Scholar generates the current details pages at high priority. Never shadow
# a real paper, including future conference entries numbered C26 or higher.
module Jekyll
  class PreviousPaperURLs < Generator
    priority :low
    def generate(site)
      paths = site.pages.map(&:url)
      site.data.fetch('previous_paper_ids').each do |old, current|
        path = "/publications/#{old}/"
        target = "/publications/#{current}/"
        raise "Missing paper #{current}" unless paths.include?(target)
        next if paths.include?(path)
        page = PageWithoutAFile.new(site, site.source, "publications/#{old}", "index.html")
        page.data.merge!('layout' => nil, 'permalink' => path, 'sitemap' => false)
        url = site.config['baseurl'].to_s.sub(%r{/$}, '') + target
        page.content = <<~HTML
          <!doctype html><html lang="en-GB"><head><meta charset="utf-8">
          <title>Publication #{current} | George Parisis</title>
          <link rel="canonical" href="#{url}">
          <meta http-equiv="refresh" content="0; url=#{url}">
          </head><body><main><h1>Publication moved</h1>
          <p><a href="#{url}">Continue to publication #{current}</a></p></main></body></html>
        HTML
        site.pages << page
      end
    end
  end
end
