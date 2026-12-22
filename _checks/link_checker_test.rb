require_relative 'link_checker'

def expect(url,codes,state,apis={},waits:nil,repo:nil)
  pauses=[]
  requests=->(target,mode) do
    if target==url
      raise 'Too many requests' if codes.empty?
      [codes.shift,'']
    else
      apis.fetch(target,[404,''])
    end
  end
  checker=LinkChecker.new(wait:->(n){ pauses<<n },request:requests)
  row=checker.check(url,['test'])
  raise "#{url}: #{row.inspect} waits=#{pauses}" unless row.state==state && (!waits || waits==pauses) && repo==row.repo
end

url='https://example.org/one'
expect(url,[200],'Verified')
expect(url,[503,0,200],'Verified',waits:[5,20])
expect(url,[429,429,429],'Unverified',waits:[5,20])
expect(url,[403,403,403],'Unverified')
expect(url,[405,200],'Verified')
expect(url,[404,200],'Verified')
expect(url,[404,403,403],'Unverified')
expect(url,[500,500,404],'Unverified')
expect('https://uk.linkedin.com/in/example',[999,999],'Restricted')
expect('https://linkedin.com.example.org/test',[999,999,999],'Unverified')
expect('https://figshare.com/s/example',[403,403],'Restricted')
expect('https://figshare.com/s/example',[410,410],'Potentially broken')
expect('https://scholar.google.com/citations',[404,404],'Potentially broken')
doi='https://doi.org/10.1234/test'
match={'https://api.crossref.org/works/10.1234/test'=>[200,'{"message":{"DOI":"10.1234/TEST"}}']}
expect(doi,[404,410],'Potentially broken',match)
expect(doi,[403,403],'Verified',match)
expect(doi,[403,403,403],'Unverified',{'https://api.crossref.org/works/10.1234/test'=>[200,'{"message":{"DOI":"10.1234/wrong"}}']})
expect(doi,[0,0,0],'Verified',{'https://api.datacite.org/dois/10.1234/test'=>[200,'{"data":{"id":"10.1234/test"}}']})
expect('https://orcid.org/0000-0002-1298-7143',[403,403],'Verified',{'https://pub.orcid.org/v3.0/0000-0002-1298-7143/person'=>[200,'{"path":"/0000-0002-1298-7143/person"}']})
expect('https://arxiv.org/pdf/2512.00844',[0,0,0],'Verified',{'https://export.arxiv.org/api/query?id_list=2512.00844'=>[200,'<feed><entry><id>http://arxiv.org/abs/2512.00844v1</id></entry></feed>']})
expect('https://ndownloader.figshare.com/files/45',[403,403],'Verified',{'https://api.figshare.com/v2/file/download/45'=>[200,'']})
repo={'https://api.github.com/repos/test/repo'=>[200,'{"full_name":"test/repo","archived":true}']}
expect('https://github.com/test/repo/tree/old',[404,404],'Potentially broken',repo,repo:'Repository archived')
puts 'Link checks passed'
