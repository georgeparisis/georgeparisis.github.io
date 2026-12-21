require 'json'
require 'open3'
require 'uri'
require 'cgi'
# Run on scheduled/manual builds only. Never send credentials or follow non-web redirects.
def probe(url, head)
  cmd = %w[curl -q -g -sL --proto =http,https --max-redirs 6 --connect-timeout 6 --max-time 16 -o /dev/null -w %{http_code}]
  cmd << '-I' if head
  out, _, status = Open3.capture3(*cmd, '--', URI::DEFAULT_PARSER.escape(url, /[^[:ascii:]]/))
  status.success? ? out.to_i : 0
end
require 'yaml'
require 'date'
exceptions=YAML.safe_load_file('_data/review_exceptions.yml',permitted_classes:[Date]).fetch('unverified_external_links',[])
links = JSON.parse(File.read('links.json'))
queue = Queue.new
links.group_by { |url,_| url.split('/')[2] }.each_value { |batch| queue << batch }
queue.close
results = Queue.new
Array.new(6) do
  Thread.new do
    while batch = queue.pop
      puts "Checking #{batch.size} link(s) on #{batch.first.first.split('/')[2]}"
      throttled = false
      batch.each do |url, sources|
        code = throttled ? 429 : probe(url,true)
        code = probe(url,false) unless (200..299).cover?(code) || code == 429
        throttled = true if code == 429
        unless (200..299).cover?(code)
          next if ![404,410].include?(code) && exceptions.any? { |x| x['url']==url && x['status']==code && x['reviewed'] && !x['reason'].to_s.empty? }
          kind = [404,410].include?(code) ? 'Possible broken link' : 'Unverified'
          results << "#{kind} (#{code.zero? ? 'connection failed' : code}) — #{url} on #{sources.uniq.join(', ')}"
        end
        sleep 0.3 unless throttled
      end
    end
  end
end.each(&:value)
results.close
lines=[]
while line=results.pop
  lines << line
end
File.open(ENV.fetch('GITHUB_STEP_SUMMARY','report.md'),'a') do |f|
  f.puts "\n### External links\n\n#{links.size} destinations, #{lines.size} for review. A blocked request or timeout does not establish that a link is broken.\n"
  lines.sort.each { |line| f.puts "- <code>#{CGI.escapeHTML(line)}</code>" }
end
puts "#{links.size} external destinations, #{lines.size} for review"
puts '::warning::Some external links need review. See job summary.' unless lines.empty?
