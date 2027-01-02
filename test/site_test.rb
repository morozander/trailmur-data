require_relative "test_helper"
require "uri"

class SiteTest < Minitest::Test
  def test_data_repository_files_stay_out_of_the_site
    %w[/README.md /README.html /Gemfile /Rakefile /mise.toml /test/].each do |path|
      refute BuiltSite.exist?(path), "#{path} must not be in the built site"
    end
  end

  def test_custom_domain_is_kept
    assert_equal "trailmur.app", BuiltSite.path("/CNAME").read.strip
  end

  def test_every_internal_link_resolves_to_a_built_file
    BuiltSite.html_files.each do |page_path|
      BuiltSite.page(page_path).css("a[href], link[href], script[src], img[src]").each do |node|
        target = node["href"] || node["src"]
        uri = URI.join("https://trailmur.app#{page_path}", target)
        next unless uri.host == "trailmur.app" && !target.start_with?("#")

        assert BuiltSite.exist?(uri.path), "#{page_path} links to #{target}, which is not built"
      end
    end
  end
end

