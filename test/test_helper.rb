require "minitest/autorun"
require "nokogiri"
require "pathname"

# The one seam: the built site in _site/, read the way a browser or a
# crawler reads it. `rake` builds it first; see Rakefile.
module BuiltSite
  ROOT = Pathname(__dir__).join("..", "_site").expand_path

  def self.path(url_path)
    file = ROOT.join(url_path.delete_prefix("/"))
    file = file.join("index.html") if url_path.end_with?("/")
    file
  end

  def self.exist?(url_path) = path(url_path).exist?

  def self.page(url_path)
    file = path(url_path)
    raise "#{url_path} is not in the built site (#{file})" unless file.exist?
    Nokogiri::HTML5(file.read)
  end

  def self.html_files
    Dir.glob(ROOT.join("**", "*.html")).map { |f| "/" + Pathname(f).relative_path_from(ROOT).to_s.sub(%r{(^|/)index\.html\z}, '\1') }
  end
end

abort "No built site in #{BuiltSite::ROOT}: run `bundle exec rake`." unless BuiltSite::ROOT.exist?
