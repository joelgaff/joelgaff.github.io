# Products (_data/products.yml) and the surfaces they reach.
require_relative "test_helper"

class ProductsTest < SiteTest
  def test_solid_voice_memos_is_the_newest_product
    work = read("work/index.html")[/<main.*<\/main>/m]
    assert_includes work, "https://solidvoicememos.com"
    assert work.index("solidvoicememos.com") < work.index("railsguild.com"), "should be listed first on /work"
    assert_includes read("index.html"), "Shipping <a href=\"https://solidvoicememos.com\""
  end

  def test_homepage_title_tagline_matches_products
    title = read("index.html")[/<title>([^<]*)/, 1]
    assert_includes title, "Shipping solidvoicememos.com, railsguild.com, omarchyguild.com, cucamonga.app &amp; podiumstats.com."
  end

  def test_now_page_mentions_it_and_is_redated
    now = read("now/index.html")
    assert_includes now, "https://solidvoicememos.com"
    assert_includes now, "Updated Dec 10, 2026"
  end
end
