# The about page.
require_relative "test_helper"

class AboutPageTest < SiteTest
  def test_omarchy_builders_interview_is_listed_first
    html = read("about/index.html")
    builders = html.index("https://omarchy.builders/builders/joel-gaff/")
    stories = html.index("https://www.youtube.com/watch?v=gb3AXT06fzI")
    refute_nil builders, "Omarchy Builders interview missing from podcast appearances"
    assert builders < stories, "newest appearance should be listed first"
  end
end
