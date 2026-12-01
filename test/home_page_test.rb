# The home page.
require_relative "test_helper"

class HomePageTest < SiteTest
  def test_sf_ruby_banner_is_gone
    refute_includes read("index.html"), "sfruby.joelgaff.com"
  end
end
