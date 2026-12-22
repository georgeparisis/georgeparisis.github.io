require_relative '../_plugins/project_records'
require_relative '../_plugins/site_records'
require_relative '../_plugins/paper_versions'
Dir.chdir(File.expand_path('..',__dir__)) do
  data = %w[profile projects project_settings cv teaching supervisions service research research_resources].to_h do |name|
    [name,YAML.safe_load_file("_data/#{name}.yml", permitted_classes:[Date])]
  end
  data['research']=SiteRecords.research
  SiteRecords.enrich(data)
  entries=BibTeX.open('_bibliography/papers.bib').data.grep(BibTeX::Entry)
  data['papers']=SiteRecords.classify(entries,data['projects'],data['research']).values
  PaperVersions.resolve(entries,data['projects'],data['research_resources'].fetch('labels',{}))
  ProjectRecords.prepare(data['projects'],data['project_settings'],data['research']['areas'])
  data['url']=YAML.safe_load_file('_config.yml',aliases:true).fetch('url')
  puts JSON.generate(data)
end
