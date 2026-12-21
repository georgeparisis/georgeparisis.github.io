require 'yaml'
require 'json'
require 'bibtex'
require 'date'

module SiteRecords
  module_function
  def list(value)
    value.to_s.split(';').map(&:strip).reject(&:empty?).uniq
  end

  def journal(f)
    parts=[f.fetch('journal')]
    if f['volume']
      volume=f['volume'].gsub('--','–')
      parts << "#{volume.include?('–') ? 'vols.' : 'vol.'} #{volume}"
    end
    parts << "no. #{f['number']}" if f['number']
    parts << "article #{f['articleno']}" if f['articleno']
    parts << "pp. #{f['pages'].gsub('--','–')}" if f['pages']
    parts.join(', ')
  end

  def paper(entry)
    f=entry.fields.to_h { |k,v| [k.to_s,v.to_s.strip] }
    names=entry[:author].map { |n| [n.prefix,n.last,n.suffix].compact.map(&:to_s).reject(&:empty?).unshift(n.first.to_s).join(' ').strip }
    f['byline'] ||= names.size<2 ? names.first : names[0...-1].join(', ')+' and '+names.last
    f['venue'] ||= journal(f) if entry.type==:article
    f['key']=entry.key
    f['type']=entry.type.to_s
    f
  end

  # Standalone readers use the same collection front matter as Jekyll.
  def research
    config=YAML.safe_load_file('_data/research.yml')
    config['areas']=Dir['_research/*.md'].sort.to_h do |file|
      [File.basename(file,'.md'), YAML.safe_load(File.read(file).split(/^---\s*$/,3).fetch(1))]
    end
    config
  end

  def classify(entries,projects,research)
    topics=research.fetch('topics')
    areas=research.fetch('areas')
    ids=projects.map { |p| p.fetch('id') }
    raise 'Duplicate project identifier' unless ids.uniq==ids
    areas.each do |key,a|
      raise "Use a simple filename for #{key}" unless key.match?(/\A[a-z0-9-]+\z/)
      %w[title order summary topics].each { |field| a.fetch(field) }
      a['description'] ||= a['summary']
      bad=a.fetch('topics')-topics.keys
      raise "#{key}: unknown topics #{bad}" unless bad.empty?
      a['id']=key
      a['url']="/research/#{key}/"
      a['papers']=[]
    end
    projects.each { |p| p.delete('papers') }
    entries.to_h do |e|
      f=paper(e)
      tags=list(f['topics'])
      memberships=list(f['areas'])
      grants=list(f['projects'])
      bad=(tags-topics.keys)+(memberships-areas.keys)+(grants-ids)
      raise "#{e.key}: unknown topic, area or project #{bad}" unless bad.empty?
      projects.each { |p| (p['papers'] ||= []) << e.key if grants.include?(p['id']) }
      areas.each do |k,a|
        next unless memberships.include?(k) || !(a['topics'] & tags).empty?
        a['papers'] << e.key
      end
      f['topic_labels']=tags.map { |id| topics.fetch(id) }
      [e.key,f]
    end
  end

  def period(item)
    a=item.fetch('start')
    b=item['end'] || 'present'
    a==b ? a.to_s : "#{a}–#{b}"
  end

  def enrich(data)
    p=data.fetch('profile')
    job=p.fetch('appointments').select { |x| !x['end'] }.max_by { |x| x['start'] }
    p['role']=job&.fetch('title') || ''
    p['institution']=job&.fetch('institution') || p['institution']
    p['leadership'].sort_by! { |x| -x['start'] }
    p['position']=p['leadership'].find { |x| !x['end'] }&.fetch('title') || ''
    data.fetch('supervisions').each_value do |rows|
      rows.sort_by!.with_index { |x,i| [-(x['end'] || 9999),i] }
      rows.each do |row|
        co=Array(row['cosupervisors'])
        row['topic']=row.fetch('title').delete_suffix('.')+(co.empty? ? '' : " (with #{co.join(', ')})")
      end
    end
    s=data.fetch('service')
    s['conferences'].each do |c|
      c['roles'].each do |role|
        role['period']=role.fetch('years').map(&:to_i).uniq.sort.slice_when { |x,y| y!=x+1 }.map { |range| [range.first,range.last].uniq.join('–') }.join(', ')
      end
    end
    [p['appointments'],p['leadership'],s['university'],s['advisory'],data['teaching'],*data['supervisions'].values].each do |rows|
      rows.each { |r| r['period']=period(r) }
    end
    data['teaching_groups']=['Current teaching','Previous teaching'].map do |title|
      rows=data['teaching'].select { |x| x['end'].nil? == (title=='Current teaching') }
      {'title'=>title,'schools'=>rows.group_by { |x| [x['institution'],x['unit']] }.values}
    end
  end
end
