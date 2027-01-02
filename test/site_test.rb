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

class PlaceholderHomeTest < Minitest::Test
  # Until the landing page (ticket 02) replaces it, the root must not 404
  # now that the README is out of the site, and must stay out of search.
  def test_root_answers_with_a_page_kept_out_of_search
    page = BuiltSite.page("/")
    assert_includes page.at_css('meta[name="robots"]')&.[]("content").to_s, "noindex"
    assert_includes page.text, "Trailmur"
  end
end
