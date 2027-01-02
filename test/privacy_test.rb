require_relative "test_helper"
require "uri"

class PrivacyTest < Minitest::Test
  def setup
    @page = BuiltSite.page("/privacy/")
  end

  def test_privacy_is_kept_out_of_search
    robots = @page.at_css('meta[name="robots"]')
    refute_nil robots, "/privacy/ needs a robots meta tag"
    assert_includes robots["content"], "noindex"
  end
end

class PrivacyLinksTest < Minitest::Test
  # Part L, decision 6: the app and the Play listing link here, so this page
  # must never lead to the rest of the site (and so to the tips link).
  ALLOWED_EXTERNAL = %w[www.openstreetmap.org open-meteo.com].freeze

  def test_privacy_links_only_to_its_anchors_credits_and_email
    hrefs = BuiltSite.page("/privacy/").css("a[href]").map { |a| a["href"] }
    refute_empty hrefs

    hrefs.each do |href|
      next if href.start_with?("#", "mailto:")

      uri = URI(href)
      assert_includes ALLOWED_EXTERNAL, uri.host, "/privacy/ must not link to #{href}"
    end
  end

  def test_privacy_has_no_site_navigation_back_to_the_landing_page
    hrefs = BuiltSite.page("/privacy/").css("a[href]").map { |a| a["href"] }
    landing = hrefs.select { |h| h.match?(%r{\A(/|/uk/?|https?://trailmur\.app(/|/uk/?)?)\z}) }
    assert_empty landing
  end
end
