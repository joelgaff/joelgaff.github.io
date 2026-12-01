# _plugins/markdown_output.rb
#
# Makes the site machine-readable, following the conventions SF Ruby and
# Evil Martians use (and llmstxt.org):
#
#   * Every page and post gets a markdown sibling at its URL + ".md":
#       /                    -> /index.md
#       /about/              -> /about.md
#       /blog/some-title/    -> /blog/some-title.md
#     Posts use their markdown source. Pages are built from includes and data,
#     so their rendered <main> is converted back to markdown instead.
#   * Each HTML page advertises its markdown with
#     <link rel="alternate" type="text/markdown"> (see _includes/head.html,
#     which reads page.markdown_url set here).
#   * /llms.txt is a short index of the site; /llms-full.txt has every page and
#     post in one file.
#
# GitHub Pages serves static files only, so there is no `Accept: text/markdown`
# content negotiation; the .md URLs and the alternate links cover discovery.
#
# Requires building with GitHub Actions (custom plugins don't run on the
# default GitHub Pages build).
require "reverse_markdown"

module MarkdownOutput
  module_function

  RECENT_POSTS = 10

  def markdown_url(url)
    url == "/" ? "/index.md" : url.sub(%r{/\z}, "") + ".md"
  end

  # Content pages only: no stylesheets/feeds, no 404, no /pageN/ pagination copies.
  def page?(page)
    page.output_ext == ".html" &&
      page.url.end_with?("/") &&
      page.url !~ %r{\A/page\d+/\z} &&
      page.data["markdown"] != false
  end

  def absolute(site, path)
    path.start_with?("/") && !path.start_with?("//") ? site.config["url"] + path : path
  end

  def header(site, title, url, extra = [])
    lines = ["# #{title}", "", *extra, "URL: #{site.config['url']}#{url}", "", "---", "", ""]
    lines.join("\n")
  end

  def page_markdown(site, page)
    html = File.read(page.destination(site.dest))
    main = Nokogiri::HTML(html).at_css("main") or return
    main.css(".page-hero .kicker, .home-hero .byline, .num, script, style, form, noscript").each(&:remove)
    # The page title becomes the only H1; push the body's headings down a level.
    5.downto(1) { |n| main.css("h#{n}").each { |h| h.name = "h#{n + 1}" } }
    main.css("[href]").each { |el| el["href"] = absolute(site, el["href"]) }
    main.css("[src]").each { |el| el["src"] = absolute(site, el["src"]) }

    body = ReverseMarkdown.convert(main.inner_html, unknown_tags: :bypass, github_flavored: true)
    title = page.data["title"] || site.config["title"]
    header(site, title, page.url) + body.gsub("&nbsp;", " ").gsub(/\n{3,}/, "\n\n").strip + "\n"
  end

  def post_markdown(site, post)
    raw = File.read(post.path).sub(/\A---.*?---\s*/m, "")
    raw = raw.gsub(%r{(\]\(|href="|src=")/(?!/)}) { "#{Regexp.last_match(1)}#{site.config['url']}/" }
    meta = ["Date: #{post.data['date'].strftime('%Y-%m-%d')}"]
    tags = Array(post.data["tags"])
    meta << "Tags: #{tags.join(', ')}" unless tags.empty?
    header(site, post.data["title"], post.url, meta) + raw
  end

  def llms_txt(site, pages, posts)
    url = site.config["url"]
    link = ->(title, doc) { "- [#{title}](#{url}#{doc.data['markdown_url']})" }
    out = +"# #{site.config['title']}\n\n> #{site.config['description'].strip}\n\n"
    out << "Every page on this site is available as Markdown by appending `.md` to its URL " \
           "(the home page is #{url}/index.md). Every page and post in one file: #{url}/llms-full.txt\n\n"
    out << "## Pages\n\n"
    pages.each do |p|
      out << link.(p.url == "/" ? "Home" : p.data["title"], p)
      out << ": #{p.data['description']}" if p.data["description"]
      out << "\n"
    end
    out << "\n## Recent writing\n\n"
    posts.first(RECENT_POSTS).each do |p|
      out << link.(p.data["title"], p) << ": #{p.data['date'].strftime('%Y-%m-%d')}\n"
    end
    out << "\n## Optional\n\n"
    out << "- [RSS feed](#{url}/feed.xml)\n"
    out << "- [GitHub](https://github.com/#{site.config['github_username']})\n" if site.config["github_username"]
    out
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  site.pages.each do |page|
    page.data["markdown_url"] = MarkdownOutput.markdown_url(page.url) if MarkdownOutput.page?(page)
  end
  site.posts.docs.each { |post| post.data["markdown_url"] = MarkdownOutput.markdown_url(post.url) }
end

Jekyll::Hooks.register :site, :post_write do |site|
  pages = site.pages.select { |p| p.data["markdown_url"] }
                    .sort_by { |p| [p.url == "/" ? 0 : 1, p.data["title"].to_s] }
  posts = site.posts.docs.reverse
  write = lambda do |path, body|
    dest = File.join(site.dest, path)
    FileUtils.mkdir_p(File.dirname(dest))
    File.write(dest, body)
  end

  docs = pages.map { |p| MarkdownOutput.page_markdown(site, p) } +
         posts.map { |p| MarkdownOutput.post_markdown(site, p) }
  (pages + posts).zip(docs).each { |doc, md| write.(doc.data["markdown_url"], md) if md }

  write.("llms.txt", MarkdownOutput.llms_txt(site, pages, posts))
  write.("llms-full.txt", docs.compact.join("\n\n"))
end
