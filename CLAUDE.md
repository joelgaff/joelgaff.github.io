# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Jekyll-based personal blog for Joel Gaff, Jr. The site uses the default **Minima** theme and is hosted on GitHub Pages at joelgaff.com.

## Architecture

### Jekyll Structure
- **Theme**: Uses default `minima` gem-based theme (v2.5.2)
- **Content**: Blog posts are stored in `_posts/` with `YYYY-MM-DD-title.md` naming convention
- **Configuration**: `_config.yml` contains minimal site settings
- **Permalinks**: Posts use `/blog/:title/` format (custom, to preserve Google rankings)
- **No custom layouts or includes**: Everything comes from the Minima theme

### Key Files
- `index.markdown`: Homepage using the `home` layout (automatically lists posts)
- `about.markdown`: About page with contact information
- `404.html`: Custom error page
- `_posts/`: All blog posts
- `images/`: All blog post images
- `_site/`: Generated static site output (excluded from git)

### Post Structure
Posts use YAML front matter with:
- `title`: Post title
- `date`: Publication date (YYYY-MM-DD)
- `categories`: Array of categories (typically "blog")
- `tags`: Array of tags for categorization

## Development Commands

### Setup
```bash
bundle install
```

### Local Development
```bash
bundle exec jekyll serve
# Site will be available at http://localhost:4000
```

### Build Site
```bash
bundle exec jekyll build
# Output goes to _site/ directory
```

### Watch Mode (auto-rebuild)
```bash
bundle exec jekyll serve --watch
# Jekyll automatically rebuilds when files change
```

### Tests and local CI
```bash
bin/setup   # fresh clone: gems + enable the pre-push guard (core.hooksPath = .githooks)
bin/test    # Minitest suite in test/ (builds the site once in production mode, asserts on the output)
bin/ci      # production build with no warnings, post front matter, internal links/images, bin/test
```
`.githooks/pre-push` runs `bin/ci` before every push and blocks it on failure (a push to `main` deploys). Canonical hook: `~/Work/ci-template/pre-push`. Emergency bypass: `git push --no-verify`. Work test-first.

## Machine-readable site (markdown for AI agents)
`_plugins/markdown_output.rb` gives every page and post a markdown sibling at its URL + `.md` (`/` -> `/index.md`, `/about/` -> `/about.md`, `/blog/x/` -> `/blog/x.md`), advertised by `<link rel="alternate" type="text/markdown">` in `_includes/head.html`, plus `/llms.txt` (index; page entries use each page's `description:`) and `/llms-full.txt` (everything). Posts use their markdown source; pages convert their rendered `<main>` with reverse_markdown. Pagination pages and 404 are skipped; set `markdown: false` in front matter to skip a page. GitHub Pages can't do `Accept: text/markdown` negotiation. `robots.txt` allows search and AI input, opts out of training (Content-Signal). Give new pages a `description:`.

## Visitor counts (Cloudflare Web Analytics)
`_includes/head.html` adds Cloudflare's cookieless beacon to every page in production builds only, using `cloudflare_web_analytics_token` from `_config.yml` (a public site token, not a secret). The domain is not proxied through Cloudflare, so the dashboard's automatic install does nothing here: the script line is what makes the counts work. Visits and referrers (e.g. tinypdx.com) show in the Cloudflare dashboard under Web Analytics > joelgaff.com. `test/analytics_test.rb` covers it.

## Ruby Environment
- Ruby version: 3.3.6 (specified in `.ruby-version`)
- Jekyll version: ~> 4.4.1
- Theme: minima ~> 2.5
- Plugins: jekyll-feed

## Bundle Configuration
- Gems are installed to `vendor/bundle/` (use `bundle exec` for commands)
- Gemfile.lock is committed (CI installs from it)

## Content Guidelines

### Creating New Posts
1. Create file in `_posts/` with format: `YYYY-MM-DD-post-title.md`
2. Add front matter:
   ```yaml
   ---
   title: "Post Title"
   date: YYYY-MM-DD
   categories:
     - "blog"
   tags:
     - "tag1"
     - "tag2"
   ---
   ```
3. Write content in Markdown below front matter

### Adding Images
- Place images in `/images/` directory
- Reference in posts: `![alt text](/images/filename.jpg)`

## Git Workflow
- Main branch: `main`
- Site is deployed via GitHub Pages
- CNAME file configures custom domain (joelgaff.com)
- `.gitignore` excludes: `_site`, `.jekyll-cache`, `.sass-cache`, `.jekyll-metadata`, `vendor`
