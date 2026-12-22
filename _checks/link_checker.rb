# Shared by the weekly and monthly checks. Never pass GitHub credentials to curl.
require 'open3'
require 'uri'
require 'json'
require 'yaml'
require 'date'
require 'cgi'
require 'nokogiri'

class LinkChecker
  STATES = %w[Verified Restricted Unverified].push('Potentially broken').freeze
  Result = Struct.new(:url,:sources,:kind,:state,:detail,:repo,keyword_init:true)
  def initialize(wait: ->(seconds){ sleep seconds }, request: nil)
    @wait=wait
    @request=request || method(:curl)
    @exceptions=YAML.safe_load_file('_data/review_exceptions.yml',permitted_classes:[Date]).fetch('unverified_external_links',[])
    @mutex=Mutex.new
    @starts={}
  end

  def curl(url,mode)
    host=URI(url).host
    # Space requests even when multiple workers check the same provider.
    gap=host=='export.arxiv.org' ? 3.1 : 0.45
    delay=@mutex.synchronize do
      now=Process.clock_gettime(Process::CLOCK_MONOTONIC)
      start=[now,@starts.fetch(host,0)].max
      @starts[host]=start+gap
      start-now
    end
    sleep(delay) if delay.positive?
    args=['curl','-q','-gsS','--proto','=http,https','--proto-redir','=http,https',
          '--max-redirs','5','--connect-timeout','6','--max-time','16',
          '-A','AcademicSiteLinkCheck/1.0 (+https://georgeparisis.github.io/)',
          '-w',"\n%{http_code}"]
    args << '-L' unless mode==:repo
    if [:head,:get].include?(mode)
      args << '-I' if mode==:head
      args+=['-o',File::NULL,'--max-filesize','2000000']
    else
      args+=['-H','Accept: application/json'] unless mode==:atom
      args+=['--max-filesize','2000000']
    end
    body,_,status=Open3.capture3(*args,'--',url)
    _,_,code=body.rpartition("\n")
    return [0,''] unless status.success? || (mode==:get && status.exitstatus==63 && code.start_with?('2'))
    [code.to_i,body.rpartition("\n").first]
  end

  def json(url,mode=:json)
    code,raw=@request.call(url,mode)
    data=JSON.parse(raw) if code==200
    [code,data.is_a?(Hash) ? data : {}]
  rescue JSON::ParserError
    [0,{}]
  end

  def kind(host,path)
    case host
    when 'doi.org','dx.doi.org' then 'DOI'
    when 'dl.acm.org' then path.start_with?('/doi/') ? 'DOI' : 'Publisher'
    when 'www.acm.org' then 'Publisher'
    when 'github.com' then 'GitHub'
    when 'arxiv.org','www.arxiv.org' then 'arXiv'
    when 'orcid.org' then 'ORCID'
    when 'scholar.google.com' then 'Google Scholar'
    when /(?:\A|\.)linkedin\.com\z/ then 'LinkedIn'
    when /(?:\A|\.)figshare\.com\z/ then 'Figshare'
    else 'Other'
    end
  end

  def evidence(group,path)
    case group
    when 'DOI'
      id=URI::DEFAULT_PARSER.unescape(path.sub(%r{\A/(?:doi/(?:abs/|full/|pdf/)?)?},''))
      return unless id.match?(%r{\A10\.\d{4,9}/\S+\z})
      key=id.split('/',2).map{|s| URI.encode_www_form_component(s)}.join('/')
      _,record=json("https://api.crossref.org/works/#{key}")
      return 'Crossref DOI registration' if record.dig('message','DOI').to_s.casecmp?(id)
      _,record=json("https://api.datacite.org/dois/#{key}")
      return 'DataCite DOI registration' if record.dig('data','id').to_s.casecmp?(id)
    when 'ORCID'
      id=path[%r{\A/([0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9X])/?\z},1]
      return unless id
      _,record=json("https://pub.orcid.org/v3.0/#{id}/person")
      return 'ORCID record' if record['path']=="/#{id}/person"
    when 'arXiv'
      id=path[%r{\A/(?:abs|pdf)/([a-zA-Z.-]+/\d{7}|\d{4}\.\d{4,5})(v\d+)?(?:\.pdf)?\z},0]
      return unless id
      id=id.sub(%r{^/(abs|pdf)/},'').delete_suffix('.pdf')
      code,raw=@request.call("https://export.arxiv.org/api/query?id_list=#{id}",:atom)
      return unless code==200
      keys=Nokogiri::XML(raw){|c| c.nonet}.remove_namespaces!.xpath('//entry/id').map{|n| n.text.split('/abs/').last}
      return 'arXiv record' if keys.any?{|k| k && (k==id || k.sub(/v\d+$/,'')==id)}
    when 'Figshare'
      if (id=path[%r{\A/files/(\d+)/?\z},1])
        status,_=@request.call("https://api.figshare.com/v2/file/download/#{id}",:head)
        return 'Figshare file endpoint' if (200..299).cover?(status)
      elsif (id=path[%r{\A/articles/(?:[^/]+/)*(\d+)/?\z},1])
        _,record=json("https://api.figshare.com/v2/articles/#{id}")
        return 'Figshare article' if record['id'].to_s==id
      end
    end
    nil
  end

  def check(url,sources)
    row=Result.new(url:url,sources:sources.uniq.sort,kind:'Other',state:'Unverified',detail:'Invalid URL')
    uri=URI(URI::DEFAULT_PARSER.escape(url,/[^[:ascii:]]/))
    return row unless uri.is_a?(URI::HTTP) && uri.host
    group=row.kind=kind(uri.host.downcase,uri.path)
    repo_path=uri.path[%r{\A/([\w.-]+/[\w.-]+)(?:/|$)},1] if group=='GitHub'
    if repo_path
      repo_path=repo_path.delete_suffix('.git')
      code,info=json("https://api.github.com/repos/#{repo_path}",:repo)
      row.repo= if code==301
        'Repository moved'
      elsif code!=200 || !info['full_name'].to_s.casecmp?(repo_path)
        'Repository status unverified'
      elsif info['disabled']
        'Repository disabled'
      elsif info['archived']
        'Repository archived'
      end
    end
    missing=nil
    [0,5,20].each_with_index do |delay,i|
      @wait.call(delay) if delay>0
      code,_=@request.call(uri.to_s,i.zero? ? :head : :get)
      row.detail=code.zero? ? 'Connection failed' : "HTTP #{code}"
      if (200..299).cover?(code)
        row.state='Verified'
        return row
      end
      if [404,410].include?(code)
        if missing
          row.state='Potentially broken'
          row.detail="HTTP #{missing} then HTTP #{code}"
          return row
        end
        missing=code
      end
      next if missing
      if code==403 || code==999 || i==2
        proof=evidence(group,uri.path) if code!=429
        if proof
          row.state='Verified'
          row.detail="#{proof} verified. Direct access: #{row.detail}"
          return row
        end
        known=(code==999 && group=='LinkedIn') ||
          (code==403 && ['LinkedIn','Google Scholar','Figshare','Publisher'].include?(group))
        reviewed=@exceptions.any?{|e| e['url']==url && e['status']==code && e['reviewed'] && !e['reason'].to_s.empty?}
        if known || reviewed
          row.state='Restricted'
          row.detail+=' — manual access check recommended'
          return row
        end
      end
    end
    row.detail="HTTP #{missing} not confirmed. Last check: #{row.detail}" if missing
    row
  rescue URI::InvalidURIError
    row
  end

  def run(links)
    queue=Queue.new
    groups=links.group_by{|u,_| u.split('/')[2]}
    groups.values.map(&:size).max.to_i.times { |i| groups.each_value { |g| queue << g[i] if g[i] } }
    queue.close
    workers=Array.new(8) do
      Thread.new do
        results=[]
        while (pair=queue.pop)
          results << check(*pair)
        end
        results
      end
    end
    workers.flat_map(&:value).sort_by(&:url)
  end

  def self.report(rows)
    lines=['## External links','', '| Resource | '+STATES.join(' | ')+' | Total |','|---|---:|---:|---:|---:|---:|']
    groups=rows.group_by(&:kind).sort.to_h.merge('Total'=>rows)
    groups.each do |kind,list|
      lines << "| #{kind} | "+STATES.map{|s| list.count{|r| r.state==s}}.join(' | ')+" | #{list.size} |"
    end
    lines+=['','A metadata match verifies the identifier. Access to the page or full text may still be restricted.','']
    (STATES.reverse).each do |state|
      list=rows.select{|r| r.state==state}
      lines << "### #{state} (#{list.size})" << ''
      list.each do |r|
        lines << "- <code>#{CGI.escapeHTML(r.url)}</code> — #{CGI.escapeHTML(r.detail)} · #{CGI.escapeHTML(r.sources.join(', '))}"
      end
      lines << ''
    end
    lines
  end
end
