# Builds the whole site once into a temp dir and checks the machine-readable
# outputs: a .md sibling for every page and post, the <link rel="alternate">
# that advertises it, and /llms.txt + /llms-full.txt.
#
#   bin/test
require_relative "test_helper"

class MarkdownOutputTest < SiteTest
  # --- pages ---------------------------------------------------------------

  def test_every_content_page_has_a_markdown_sibling
    %w[index.md about.md hire.md now.md work.md writing.md open-source.md newsletter.md].each do |md|
      assert exist?(md), "expected /#{md}"
    end
  end

  def test_pagination_and_404_pages_are_skipped
    refute exist?("page2.md")
    refute exist?("404.md")
  end

  def test_page_markdown_has_title_and_canonical_url
    md = read("about.md")
    assert md.start_with?("# About\n"), md[0, 80]
    assert_includes md, "URL: https://joelgaff.com/about/"
  end

  def test_page_markdown_is_body_only_and_has_no_html
    md = read("work.md")
    assert_includes md, "railsguild.com"
    refute_match(/<(div|section|nav|footer|header|a|p)\b/, md)
    refute_includes md, "site-header", "header/nav chrome leaked in"
  end

  def test_page_markdown_has_no_entities_or_byline_chrome
    md = read("index.md")
    refute_includes md, "&nbsp;"
    refute_includes md, "Jr.Portland"
  end

  def test_page_markdown_has_a_single_h1
    assert_equal 1, read("work.md").scan(/^# /).size
  end

  def test_page_markdown_links_are_absolute
    md = read("work.md")
    assert_includes md, "(https://joelgaff.com/writing/)"
    refute_match(/\]\(\//, md)
  end

  # --- posts ---------------------------------------------------------------

  def test_post_markdown_still_generated_with_absolute_images
    md = read("blog/a-little-ironman-mixed-in.md")
    assert md.start_with?("# ")
    assert_includes md, "URL: https://joelgaff.com/blog/a-little-ironman-mixed-in/"
    refute_match(/\]\(\//, md, "root-relative link left in post markdown")
  end

  # --- discovery -------------------------------------------------------------

  def test_html_pages_advertise_their_markdown
    assert_includes read("about/index.html"),
      %(<link rel="alternate" type="text/markdown" href="/about.md">)
    assert_includes read("index.html"),
      %(<link rel="alternate" type="text/markdown" href="/index.md">)
    assert_includes read("blog/a-little-ironman-mixed-in/index.html"),
      %(<link rel="alternate" type="text/markdown" href="/blog/a-little-ironman-mixed-in.md">)
  end

  def test_pages_without_markdown_do_not_advertise_it
    refute_includes read("page2/index.html"), "text/markdown"
    refute_includes read("404.html"), "text/markdown"
  end

  def test_llms_txt
    txt = read("llms.txt")
    assert txt.start_with?("# Joel Gaff, Jr.\n\n> ")
    assert_includes txt, "appending `.md`"
    assert_includes txt, "- [About](https://joelgaff.com/about.md)"
    assert_includes txt, "https://joelgaff.com/llms-full.txt"
    assert_match %r{- \[.+\]\(https://joelgaff\.com/blog/[^)]+\.md\)}, txt
  end

  def test_llms_full_txt_concatenates_pages_and_posts
    full = read("llms-full.txt")
    assert_includes full, read("about.md")
    assert_includes full, read("blog/a-little-ironman-mixed-in.md")
  end
end
