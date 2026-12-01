# frozen_string_literal: true

# Builds the site once (production mode) into a temp dir, then lets tests
# assert on the generated files.

require "minitest/autorun"
require "tmpdir"
require "open3"
require "fileutils"

module SiteBuild
  ROOT = File.expand_path("..", __dir__)

  def self.dir
    @dir ||= begin
      dir = Dir.mktmpdir("joelgaff-test")
      out, status = Open3.capture2e({ "JEKYLL_ENV" => "production" },
                                    "bundle", "exec", "jekyll", "build", "-q", "-s", ROOT, "-d", dir,
                                    chdir: ROOT)
      abort "Site build failed:\n#{out}" unless status.success?
      Minitest.after_run { FileUtils.remove_entry(dir) }
      dir
    end
  end
end

class SiteTest < Minitest::Test
  def read(path) = File.read(File.join(SiteBuild.dir, path))
  def exist?(path) = File.exist?(File.join(SiteBuild.dir, path))
end
