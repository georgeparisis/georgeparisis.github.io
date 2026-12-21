# Shared by Jekyll and the standalone monthly review.
module PaperVersions
  def self.resolve(entries, projects, labels)
    records = entries.to_h { |e| [e.key, e] }
    aliases = {}
    versions = {}
    links = {}
    entries.each do |e|
      key = e.key
      former = e[:formerkey].to_s.strip
      parent = e[:extends].to_s.strip
      status = e[:status].to_s.strip
      unless status.empty? || (status == 'accepted' && e.type != :misc)
        raise "#{key}: use status = {accepted} only on a journal, conference or workshop record"
      end
      raise "#{key}: convert the preprint in place and use formerkey" if e[:publishedas]
      unless former.empty?
        unless former.match?(/\AP[1-9]\d*\z/) && !records.key?(former) && !aliases.key?(former) &&
               key.match?(/\A[JCW][1-9]\d*\z/) && [:article,:inproceedings].include?(e.type)
          raise "#{key}: invalid or reused formerkey #{former}"
        end
        raise "#{key}: keep the original preprint link" if e[:preprint].to_s.strip.empty?
        aliases[former] = key
      end
      unless parent.empty?
        source = records[parent]
        unless e.type == :article && source && source.type == :inproceedings && %w[conference workshop].include?(source[:category].to_s)
          raise "#{key}: extends must link a journal article to an existing conference or workshop paper"
        end
        [[key,source,'Earlier '+source[:category].to_s+' version'],[parent,e,'Extended journal version']].each do |from,to,label|
          (versions[from] ||= []) << {'key'=>to.key,'title'=>to[:title].to_s,'label'=>label}
        end
      end
      url=e[:preprint].to_s.strip.sub(%r{\Ahttps?://(?:www\.)?arxiv\.org/(?:abs|pdf)/},'').sub(/(?:v\d+)?(?:\.pdf)?\/?\z/,'')
      (links[url] ||= []) << key unless url.empty?
    end
    projects.each do |project|
      next unless project['papers']
      project['papers'] = project['papers'].map { |k| aliases.fetch(k,k) }.uniq
    end
    aliases.each { |old,key| labels[key] ||= labels.delete(old) if labels.key?(old) }
    [aliases,versions,links.select { |_,ids| ids.size>1 && ids.any? { |id| id.start_with?('P') } }]
  end
end
