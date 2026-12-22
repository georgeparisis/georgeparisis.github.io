require 'date'
require 'yaml'
require 'uri'

module ProjectRecords
  module_function
  SYMBOLS={'GBP'=>'£','EUR'=>'€','USD'=>'$'}.freeze

  def month(value,last=false)
    s=value.to_s
    raise "Use YYYY or YYYY-MM: #{s}" unless s.match?(/\A[1-9]\d{3}(-(?:0[1-9]|1[0-2]))?\z/)
    s.size==4 ? s+(last ? '-12' : '-01') : s
  end

  def money(amount,currency)
    main,frac=amount.to_s.split('.')
    SYMBOLS.fetch(currency)+main.reverse.scan(/.{1,3}/).join(',').reverse+(frac ? '.'+frac.ljust(2,'0') : '')
  end

  def funding(p)
    f=p['funding']
    if !f && p['amount']
      m=/\A([£€$])(\d{1,3}(?:,\d{3})+|\d+)( in AWS credits)?\z/.match(p['amount'].to_s)
      raise "#{p['id']}: use structured funding" unless m
      f={'amount'=>m[2].delete(',').to_i,'currency'=>SYMBOLS.key(m[1]),'basis'=>m[3] ? 'credits' : 'award'}
      p['funding']=f
    elsif f && p['amount']
      raise "#{p['id']}: supply either amount or funding"
    end
    return unless f
    basis=f.fetch('basis','award')
    curr=f.fetch('currency')
    raise "#{p['id']}: unsupported funding currency or basis" unless SYMBOLS.key?(curr) && %w[award consortium credits].include?(basis)
    [f.fetch('amount'),f['sussex_share']].compact.each do |v|
      raise "#{p['id']}: invalid funding value" unless v.is_a?(Numeric) && v.to_s.match?(/\A\d+(?:\.\d{1,2})?\z/) && v>0
    end
    raise "#{p['id']}: missing amount" unless f['amount']
    if f['sussex_share'] && (f['sussex_share']>f['amount'] || basis=='credits')
      raise "#{p['id']}: invalid Sussex allocation"
    end
    p['amount']=money(f['amount'],curr)
    p['amount']+=' consortium total' if basis=='consortium'
    p['amount']+=' in '+f.fetch('credit_label','credits') if basis=='credits'
    p['amount']+=" (Sussex share #{money(f['sussex_share'],curr)})" if f['sussex_share']
  end

  def stats(rows,public_view=false)
    grants=rows.select { |p| p['count_grants'] }
    lines=["#{grants.size} grant projects (#{grants.count { |p| p['phase']=='current' }} ongoing)",
           "#{rows.flat_map { |p| Array(p['papers']) }.uniq.size} distinct publication records linked to projects"]
    totals=Hash.new(0)
    grants.each do |p|
      next if public_view && !p.fetch('website_amount',true)
      f=p['funding']
      next unless f
      category={'award'=>'Recorded award values','consortium'=>'Consortium totals','credits'=>'Non-cash credits'}.fetch(f.fetch('basis','award'))
      totals[[category,f['currency']]]+=(f['amount'].to_r*100).round
      totals[['Reported Sussex allocations',f['currency']]]+=(f['sussex_share'].to_r*100).round if f['sussex_share']
    end
    totals.sort.each do |(label,currency),cents|
      value=cents%100==0 ? cents/100 : format('%.2f',cents/100.0)
      lines << "#{label} (#{currency}): #{money(value,currency)}"
    end
    lines
  end

  def prepare(projects,settings,areas,today=Date.today)
    now=today.strftime('%Y-%m')
    cats=settings.fetch('categories')
    by_id=cats.to_h { |c| [c.fetch('id'),c] }
    raise 'Duplicate project category' unless by_id.size==cats.size
    used=%w[ongoing upcoming]
    cats.each do |c|
      raise 'Invalid project category ID' unless c['id'].to_s.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/)
      c['anchor'] ||= 'category-'+c['id']
      c['label'] ||= c.fetch('heading')
      c['cv_heading'] ||= c['heading']
      %w[count_grants review_papers].each { |k| raise "Invalid #{k}" unless [true,false].include?(c.fetch(k,false)) }
      used << c['anchor']
    end
    raise 'show_stats must be boolean' unless [true,false].include?(settings.fetch('show_stats',false))
    warnings=[]
    raise 'Duplicate project identifier' unless projects.map { |p| p.fetch('id') }.uniq.size==projects.size
    projects.each do |p|
      id=p.fetch('id')
      used << id
      cat=by_id.fetch(p.fetch('group'))
      %w[title funder].each { |k| raise "#{id}: missing #{k}" if p[k].to_s.strip.empty? }
      %w[website cv website_amount cv_amount website_summary cv_summary].each do |k|
        raise "#{id}: invalid #{k}" unless [true,false].include?(p.fetch(k,true))
      end
      p['website']=p.fetch('website',true)
      p['category_label']=cat['label']
      p['count_grants']=cat['count_grants']
      p['start']=p.fetch('start').to_s
      p['end']=p['end'].to_s if p['end']
      a=month(p['start'])
      b=p['end'] && month(p['end'],true)
      raise "#{id}: end before start" if b && b<a
      raise "#{id}: only upcoming can be overridden" if p['status'] && p['status']!='upcoming'
      p['phase']=if p['status']=='upcoming' || a>now then 'upcoming'
                 elsif b && b<now then 'past'
                 else 'current' end
      p['sort_end']=p['end'] || '9999-12'
      p['years']=p['start'][0,4]
      last=b ? b[0,4] : (p['phase']=='upcoming' ? 'TBC' : 'present')
      p['years']+="–#{last}" unless last==p['years']
      if p['cv_dates']
        first,last=p['cv_dates']
        raise "#{id}: inconsistent CV dates" unless first.to_s.start_with?(p['start']) && b && last.to_s.start_with?(p['end']) && month(first)<=month(last,true)
        p['cv_dates']=[first.to_s,last.to_s]
      end
      raise "#{id}: areas must be a list"  unless p.fetch('areas',[]).is_a?(Array)
      bad=Array(p['areas'])-areas.keys
      raise "#{id}: unknown areas #{bad}" unless bad.empty?
      Array(p['resources']).each do |link|
        uri=URI.parse(link.fetch('url'))
        raise "#{id}: invalid resource" unless uri.is_a?(URI::HTTP) && uri.host && !link.fetch('label').strip.empty?
      end
      funding(p)
      skip=Array(p['review_skip'])
      raise "#{id}: unknown review exception" unless (skip-%w[papers open_end ending funding]).empty?
      warnings << "#{id}: completed grant without linked papers" if cat['review_papers'] && p['phase']=='past' && Array(p['papers']).empty? && !skip.include?('papers')
      warnings << "#{id}: check open-ended duration" if !b && !skip.include?('open_end')
      warnings << "#{id}: ends #{b}" if b && p['phase']=='current' && b<=(today >> 3).strftime('%Y-%m') && !skip.include?('ending')
      warnings << "#{id}: check upcoming override" if p['status'] && a<=now
      if !skip.include?('funding') && cat['count_grants']
        warnings << "#{id}: check missing funding amount" unless p['funding']
        warnings << "#{id}: confirm Sussex allocation" if p.dig('funding','basis')=='consortium' && !p.dig('funding','sussex_share')
      end
    end
    raise 'Project IDs and anchors must be unique lowercase slugs' unless used.uniq==used && used.all? { |id| id.is_a?(String) && id.match?(/\A[a-z0-9]+(?:-[a-z0-9]+)*\z/) }
    visible=projects.select { |p| p['website'] }
    groups=[['upcoming','Upcoming projects','Upcoming','upcoming'],['current','Ongoing projects','Ongoing','ongoing']].map do |phase,title,label,anchor|
      items=visible.select { |p| p['phase']==phase }.sort_by { |p| p['start'] }
      items.reverse! if phase=='current'
      {'heading'=>title,'label'=>label,'anchor'=>anchor,'items'=>items}
    end
    cats.each do |c|
      items=visible.select { |p| p['phase']=='past' && p['group']==c['id'] }.sort_by { |p| [p['sort_end'],-p['start'].delete('-').ljust(6,'0').to_i] }.reverse
      groups << c.merge('items'=>items)
    end
    {'groups'=>groups.reject { |g| g['items'].empty? },'warnings'=>warnings,'stats'=>stats(projects),
     'public_stats'=>settings['show_stats'] ? stats(visible,true) : [],
     'categories'=>cats}
  end
end
