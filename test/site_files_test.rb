# Files the published site should and shouldn't contain.
require_relative "test_helper"

class SiteFilesTest < SiteTest
  def test_repo_only_files_are_not_published
    %w[CLAUDE.md README-REDESIGN.md mise.toml bin test Gemfile Gemfile.lock vendor].each do |path|
      refute exist?(path), "/#{path} should not be published"
    end
  end

  def test_robots_txt_allows_search_and_ai_input_but_not_training
    robots = read("robots.txt")
    assert_includes robots, "User-agent: *\n"
    assert_includes robots, "Allow: /\n"
    assert_includes robots, "Content-Signal: search=yes, ai-input=yes, ai-train=no\n"
  end

  PAGES = %w[about hire now work writing open-source newsletter].freeze

  def test_every_page_has_its_own_meta_description
    site_description = "Joel Gaff, Jr. is a Rails developer based in Portland, Oregon."
    PAGES.each do |page|
      meta = read("#{page}/index.html")[/<meta name="description" content="([^"]*)"/, 1]
      refute_nil meta, "#{page} has no meta description"
      refute_equal site_description, meta, "#{page} still uses the site-wide description"
    end
  end

  def test_llms_txt_describes_every_page
    txt = read("llms.txt")
    (PAGES + ["index"]).each do |page|
      assert_match %r{^- \[[^\]]+\]\(https://joelgaff\.com/#{page}\.md\): \S}, txt, "#{page} has no description in llms.txt"
    end
  end
end
