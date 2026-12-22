require_relative 'link_checker'
rows=LinkChecker.new.run(JSON.parse(File.read('links.json')))
report=["# Weekly website maintenance","",*LinkChecker.report(rows)].join("\n")+"\n"
File.write('weekly-links.md',report)
File.open(ENV.fetch('GITHUB_STEP_SUMMARY','report.md'),'a'){|file| file.puts report}
count=rows.count{|r| ['Potentially broken','Unverified'].include?(r.state)}
puts "#{rows.size} destinations, #{count} for review"
puts "::warning::#{count} external links need review. See the weekly report." if count>0
