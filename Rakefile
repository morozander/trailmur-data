require "rake/testtask"

desc "Build the site exactly as GitHub Pages does"
task :build do
  sh "bundle exec jekyll build --strict_front_matter"
end

Rake::TestTask.new(:check) do |t|
  t.libs << "test"
  t.test_files = FileList["test/**/*_test.rb"]
  t.warning = false
end

task default: %i[build check]
