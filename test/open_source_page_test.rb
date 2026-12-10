# The open source page.
require_relative "test_helper"

class OpenSourcePageTest < SiteTest
  def test_obsidian_plugins_link_to_their_listings_side_by_side
    html = read("open-source/index.html")
    plugins = html[/Plugins I maintain.*?<\/section>/m]
    refute_nil plugins, "no plugins section"
    links = plugins.scan(%r{href="(https?://[^"]+)"}).flatten.uniq
    obsidian = links.each_index.select { |i| links[i].start_with?("https://community.obsidian.md/plugins/") }
    assert_includes links, "https://community.obsidian.md/plugins/solid-voice-memos-sync"
    assert_includes links, "https://community.obsidian.md/plugins/notes-columns"
    assert_equal 1, obsidian.last - obsidian.first, "Obsidian plugins should be listed next to each other"
  end
end
