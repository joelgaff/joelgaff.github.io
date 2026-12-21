# Visitor counts: every published page reports to Cloudflare Web Analytics (no cookies),
# so the dashboard can say how many people came and from which sites.
require_relative "test_helper"
require "yaml"

class AnalyticsTest < SiteTest
  BEACON = %r{<script defer src="https://static\.cloudflareinsights\.com/beacon\.min\.js" data-cf-beacon='\{"token": "([0-9a-f]{32})"\}'></script>}

  def token = YAML.load_file(File.join(SiteBuild::ROOT, "_config.yml"))["cloudflare_web_analytics_token"]

  def pages = Dir.glob("**/*.html", base: SiteBuild.dir).sort

  def test_the_site_knows_its_analytics_token
    assert_match(/\A[0-9a-f]{32}\z/, token.to_s)
  end

  def test_every_page_carries_the_beacon_once_with_the_sites_token
    assert_operator pages.size, :>, 10
    pages.each do |page|
      found = read(page).scan(BEACON).flatten
      assert_equal [token], found, "#{page} should carry the analytics beacon exactly once"
    end
  end

  def test_the_beacon_is_left_out_of_the_markdown_copies
    refute_includes read("index.md"), "cloudflareinsights"
    refute_includes read("llms-full.txt"), "cloudflareinsights"
  end

  def test_the_beacon_is_only_for_the_published_site_not_for_local_previews
    head = File.read(File.join(SiteBuild::ROOT, "_includes/head.html"))
    assert_match(/if jekyll\.environment == "production" and site\.cloudflare_web_analytics_token.*?cloudflareinsights.*?endif/m, head)
  end
end
