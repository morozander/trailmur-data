require_relative "test_helper"
require "json"
require "uri"

# Part L, decisions 11 and 16: the English landing page at /.
class LandingEnglishTest < Minitest::Test
  SITE = "https://trailmur.app"

  # The app's current Disclaimer, from the Android strings (disclaimer_text).
  DISCLAIMER = "Trailmur is an assistant, not a navigation or rescue device. " \
               "Map data, GPS and springs can all be wrong. In an emergency, " \
               "call your local emergency number (112 in Europe)."

  def setup
    @page = BuiltSite.page("/")
  end

  def meta(selector) = @page.at_css(selector)&.[]("content")

  def test_page_is_english_and_can_be_found
    assert_equal "en", @page.at_css("html")["lang"]
    assert_nil @page.at_css('meta[name="robots"][content*="noindex"]'), "/ must be indexable"
    title = @page.at_css("title").text
    assert_includes title, "Trailmur"
    refute_equal BuiltSite.page("/privacy/").at_css("title").text, title
    assert_operator meta('meta[name="description"]').to_s.length, :>=, 70
  end

  def test_canonical_points_at_itself
    assert_equal "#{SITE}/", @page.at_css('link[rel="canonical"]')["href"]
  end

  def test_structured_data_says_free_android_app
    apps = @page.css('script[type="application/ld+json"]')
                .map { |s| JSON.parse(s.text) }
                .select { |d| d["@type"] == "MobileApplication" }
    assert_equal 1, apps.size, "one MobileApplication block"
    app = apps.first
    assert_equal "Trailmur", app["name"]
    assert_equal "Android", app["operatingSystem"]
    assert_equal "en", app["inLanguage"]
    assert_equal 0, Float(app.dig("offers", "price"))
  end

  def test_share_image_is_the_english_one
    image = meta('meta[property="og:image"]')
    assert_equal "#{SITE}/assets/share/share-en.png", image
    assert BuiltSite.exist?(URI(image).path)
    assert_equal "summary_large_image", meta('meta[name="twitter:card"]')
  end

  def test_sitemap_lists_the_landing_page_and_not_privacy
    locs = Nokogiri::XML(BuiltSite.path("/sitemap.xml").read).remove_namespaces!.css("loc").map(&:text)
    assert_includes locs, "#{SITE}/"
    refute locs.any? { |l| l.include?("/privacy") }
    assert_includes BuiltSite.path("/robots.txt").read, "Sitemap: #{SITE}/sitemap.xml"
  end

  def test_sections_in_order
    headings = @page.css("main h2").map { |h| h.text.strip }
    assert_equal [
      "Three steps, then the phone stays in your pocket",
      "It speaks only when it matters",
      "Honest by design",
      "Before you go"
    ], headings
    assert_equal "Trailmur", @page.at_css("main h1").text.strip
  end

  def test_disclaimer_uses_the_app_wording
    assert_includes @page.text.gsub(/\s+/, " "), DISCLAIMER
  end

  def test_announcements_and_lock_screen_questions
    text = @page.text
    ["Point ahead", "Off route", "Trail ahead", "Next water", "Sunset", "Weather",
     "GPS lost and back", "Still with you", "Where am I?", "What’s ahead?", "Mute"].each do |words|
      assert_includes text, words
    end
  end

  def test_play_note_is_not_a_link_before_launch
    assert_includes @page.text, "Coming to"
    assert_includes @page.text, "Google Play"
    assert_empty @page.css('a[href*="play.google.com"]')
  end

  def test_nothing_loads_from_another_host
    nodes = @page.css("link[href], script[src], img[src], source[srcset]")
    nodes.reject { |n| n.name == "link" && %w[canonical alternate].include?(n["rel"]) }.each do |n|
      ref = n["href"] || n["src"] || n["srcset"]
      uri = URI.join("#{SITE}/", ref)
      assert_equal "trailmur.app", uri.host, "#{n.name} loads #{ref} from another host"
    end
  end

  def test_fonts_are_self_hosted
    css = BuiltSite.path("/assets/css/site.css")
    assert css.exist?, "the site stylesheet is built"
    urls = css.read.scan(/url\(["']?([^"')]+)/).flatten
    fonts = urls.select { |u| u.end_with?(".woff2") }
    refute_empty fonts
    fonts.each { |u| assert BuiltSite.exist?(u), "#{u} is not built" }
    assert BuiltSite.exist?("/assets/fonts/OFL.txt")
  end
end
