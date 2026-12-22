require_relative 'project_records'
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
      %w[title summary topics].each { |field| a.fetch(field) }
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

  def phase(row,today)
    first=ProjectRecords.month(row.fetch('start'))
    last=row['end'] && ProjectRecords.month(row['end'],true)
    raise "End before start: #{first} to #{last}" if last && first>last
    now=today.strftime('%Y-%m')
    return :future if first>now
    last && last<now ? :past : :current
  end

  def period(item)
    [item.fetch('start'),item['end'] || 'present'].map do |v|
      v.to_s.size==7 && v!='present' ? Date.strptime(v.to_s,'%Y-%m').strftime('%b %Y') : v.to_s
    end.uniq.join('–')
  end

  def supervision_groups(raw)
    return raw['sections'] if raw['sections']
    [['research_associates','Research associates','Research Associates'],['phd','PhD students','PhD Student Supervisions']].map do |kind,name,cv|
      {'kind'=>kind,'heading'=>name,'cv_heading'=>cv,'items'=>raw.fetch(kind)}
    end
  end

  def supervision_data(raw,entries,today=Date.today)
    groups=supervision_groups(raw)
    issues=[]
    index=Hash.new { |h,k| h[k]=[] }
    norm=->(s){s.to_s.downcase.gsub(/[^[:alnum:]]/,'')}
    entries.each do |paper|
      authors=paper[:author].map { |n| norm[[n.first,n.prefix,n.last,n.suffix].compact.join(' ')] }.uniq
      next if (authors & %w[gparisis georgeparisis]).empty?
      authors.each { |a| index[a] << paper.key }
    end
    stats={'active'=>0,'completed'=>0,'associates'=>0}
    groups.each do |group|
      label=group.fetch('heading')
      kind=group.fetch('kind','other')
      raise "Invalid supervision category #{label}" unless %w[phd research_associates other].include?(kind)
      seen={}
      group.fetch('items').reject! { |row| phase(row,today)==:future }
      group['items'].each do |row|
        name=row.fetch('name')
        start=row.fetch('start')
        finish=row['end']
        who="#{label} / #{name}"
        row['current']=phase(row,today)==:current
        %w[website cv].each { |k| raise "#{who}: invalid #{k}" unless [true,false].include?(row.fetch(k,true)) }
        %w[profile thesis].each { |k| raise "#{who}: invalid #{k}" if row[k] && !row[k].match?(%r{\Ahttps?://[^\s]+\z}i) }
        key=[norm[name],start,finish]
        issues << "#{who}: duplicate appointment" if seen[key]
        seen[key]=true
        skip=Array(row['review_skip'])
        raise "#{who}: unknown review exception" unless (skip-%w[profile thesis]).empty?
        issues << "#{who}: missing profile" unless row['profile'] || skip.include?('profile')
        show=row.fetch('website',true)
        if kind=='phd'
          status=row['status'] || (row['current'] ? 'active' : 'ended')
          raise "#{who}: check status and end year" unless %w[active completed ended].include?(status) && (status=='active' ? row['current'] : finish && ProjectRecords.month(finish)<=today.strftime('%Y-%m'))
          row['current']=status=='active'
          issues << "#{who}: confirm completion status" if !row['current'] && !row['status']
          issues << "#{who}: active student with a thesis" if status=='active' && row['thesis']
          issues << "#{who}: missing thesis PDF" if status=='completed' && !row['thesis'] && !skip.include?('thesis')
          stats[status]+=1 if show && stats.key?(status)
        elsif kind=='research_associates' && show
          stats['associates']+=1
        end
        co=Array(row['cosupervisors'])
        tail=co.empty? ? '' : " (with #{co.join(', ')})"
        row['topic']=row.fetch('title').delete_suffix('.')+tail
        row['cv_topic']=row.fetch('thesis_title',row['title']).delete_suffix('.')+tail
        row['period']=period(row)
        row['papers']=Array(row['publication_author']).flat_map do |author|
          ids=index[norm[author]]
          issues << "#{who}: unmatched author #{author}" if ids.empty?
          ids
        end.uniq
      end
      group['items'].sort_by!.with_index { |x,i| [x['current'] ? -999999 : -ProjectRecords.month(x['end'],true).delete('-').to_i,i] }
    end
    [groups,stats,issues]
  end

  def profile_roles(profile,today=Date.today)
    now=today.strftime('%Y-%m')
    alerts=[]
    %w[appointments leadership].each do |field|
      rows=profile.fetch(field)
      rows.each do |x|
        first=ProjectRecords.month(x.fetch('start'))
        last=x['end'] && ProjectRecords.month(x['end'],true)
        raise "Invalid dates for #{x['title']}" if last && first>last
        raise 'Use a boolean for primary' unless [true,false].include?(x.fetch('primary',false))
        x['current']=first<=now && (!last || last>=now)
        x['sort_start']=first
        format_date=lambda { |v| v.to_s.size==7 ? Date.strptime(v.to_s,'%Y-%m').strftime('%b %Y') : v.to_s }
        x['period']=[format_date.call(x['start']),x['end'] ? format_date.call(x['end']) : 'present'].uniq.join('–')
        if field=='leadership' && x['current'] && last && last<=(today >> 3).strftime('%Y-%m')
          alerts << "#{x['title']} ends #{last}"
        end
      end
      rows.reject! { |x| x['sort_start']>now }
      rows.sort_by! { |x| x['sort_start'] }.reverse!
      active=rows.select { |x| x['current'] }
      main=active.select { |x| x['primary'] }
      chosen=main.first || active.first
      if field=='appointments'
        alerts << 'No current academic appointment' if active.empty?
        alerts << 'Concurrent appointments: mark exactly one as primary' if active.size>1 && main.size!=1
        profile['role']=chosen&.fetch('title') || ''
        profile['institution']=chosen&.fetch('institution') || profile['institution']
      else
        alerts << 'Check concurrent leadership roles' if active.size>1
        profile['position']=chosen&.fetch('title') || ''
      end
    end
    profile['current_titles']=[profile['role'],profile['position']].reject(&:empty?)
    alerts
  end

  def area_rank(key,area)
    rank=area['order']
    [rank.is_a?(Integer) && rank>0 ? rank : 999999,key]
  end

  def enrich(data,today=Date.today)
    p=data.fetch('profile')
    profile_roles(p,today)
    entries=BibTeX.open('_bibliography/papers.bib').data.grep(BibTeX::Entry)
    groups,stats,_=supervision_data(data.fetch('supervisions'),entries,today)
    data['supervision_stats']=stats
    %w[website cv].each do |flag|
      data["#{flag}_supervisions"]=groups.filter_map do |g|
        rows=g['items'].select { |x| x.fetch(flag,true) }
        g.merge('items'=>rows) unless rows.empty?
      end
    end
    service=data.fetch('service')
    # Keep older data readable while the page and CV are upgraded.
    if service.is_a?(Hash)
      service=[
        ['grants','Grant reviewing','list',nil],
        ['conferences','Conference service','conferences',nil],
        ['journals','Journal and magazine reviewing','venues',nil],
        ['advisory','Advisory roles','appointments','memberships'],
        ['university','University service','appointments','leadership']
      ].map { |key,title,kind,group| {'heading'=>title,'type'=>kind,'cv_group'=>group,'items'=>service.fetch(key)} }
    end
    service ||= []
    raise 'service.yml must contain a list of sections' unless service.is_a?(Array)
    validated=service.select.with_index do |section,i|
      label="service.yml section #{i+1}"
      raise "#{label}: expected a heading and type" unless section.is_a?(Hash)
      items=section['items'] || []
      raise "#{label}: items must be a list" unless items.is_a?(Array)
      next false if items.empty?
      kind=section['type']
      raise "#{label}: missing heading" if section['heading'].to_s.strip.empty?
      raise "#{label}: invalid type" unless %w[list venues conferences appointments].include?(kind)
      [section,*items].grep(Hash).each do |record|
        %w[website cv].each do |flag|
          raise "#{label}: #{flag} must be true or false" unless [true,false].include?(record.fetch(flag,true))
        end
      end
      group=section['cv_group']
      if group && !(kind=='appointments' && %w[leadership memberships].include?(group))
        raise "#{label}: invalid cv_group for #{kind}"
      end
      items.each do |item|
        case kind
        when 'list','venues'
          item=item.fetch('text') if item.is_a?(Hash)
          raise "#{label}: expected text, quote entries containing a colon" unless item.is_a?(String) && !item.strip.empty?
        when 'appointments'
          %w[role organisation start].each { |field| item.fetch(field) }
          item['period']=period(item)
          item['sort_start']=ProjectRecords.month(item['start'])
        when 'conferences'
          item.fetch('name')
          roles=item.fetch('roles')
          raise "#{label}: supply at least one conference role" unless roles.is_a?(Array) && roles.any?
          roles.each do |role|
            role.fetch('role')
            years=role.fetch('years')
            unless years.is_a?(Array) && years.any? && years.all? { |yr| yr.to_s.match?(/\A[0-9]{4}\z/) }
              raise "#{label}: years must be a list of four-digit years"
            end
            role['period']=years.map(&:to_i).uniq.sort.slice_when { |x,y| y!=x+1 }.map { |range| [range.first,range.last].uniq.join('–') }.join(', ')
          end
        end
      end
      true
    end
    {'website'=>'service_sections','cv'=>'cv_service_sections'}.each do |flag,key|
      data[key]=validated.filter_map do |section|
        next unless section.fetch(flag,true)
        visible=section['items'].filter_map do |item|
          next item if item.is_a?(String)
          next unless item.fetch(flag,true)
          next if section['type']=='appointments' && phase(item,today)==:future
          %w[list venues].include?(section['type']) ? item.fetch('text') : item
        end
        section.merge('items'=>visible) unless visible.empty?
      end
    end
    defaults = ['Current teaching', 'Previous teaching']
    modules = data.fetch('teaching').reject { |m| phase(m,today)==:future }
    modules.each do |m|
      %w[website cv].each do |key|
        raise "#{m['title']}: #{key} must be true or false" unless [true,false].include?(m.fetch(key,true))
      end
      m['period']=period(m)
      heading = m['heading'].to_s.strip
      m['teaching_heading'] = heading.empty? ? defaults[phase(m,today)==:current ? 0 : 1] : heading
      urls = m.fetch('urls', {})
      raise "#{m['title']}: urls must map module codes to links" unless urls.is_a?(Hash)
      codes = Array(m['codes']).map(&:to_s)
      urls.each do |code, link|
        raise "#{m['title']}: unknown code #{code} in urls" unless codes.include?(code.to_s)
        raise "#{m['title']}: invalid link for #{code}" unless link.to_s.match?(%r{\Ahttps?://[^\s]+\z}i)
      end
      unless urls.empty?
        links = urls.transform_keys(&:to_s)
        m['code_links'] = codes.map { |code| {'label'=>code, 'link'=>links[code] || m['url']} }
      end
    end
    {'website'=>'teaching_groups','cv'=>'cv_teaching_groups'}.each do |flag, key|
      groups = modules.select { |m| m.fetch(flag,true) }.group_by { |m| m['teaching_heading'] }
      data[key] = (defaults | groups.keys).filter_map do |title|
        next unless groups.key?(title)
        schools = groups[title].group_by { |m| [m['institution'],m['unit']] }.values
        {'title'=>title, 'custom'=>!defaults.include?(title), 'schools'=>schools}
      end
    end
  end
end
