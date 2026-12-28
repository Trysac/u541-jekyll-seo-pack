# frozen_string_literal: true

require "fileutils"
require "jekyll"

# Builds a real Jekyll site from a hash of files in a temporary folder.
module FixtureSite
  LAYOUT = "<!DOCTYPE html>\n<html>\n<head>\n{% seo_pack %}\n</head>\n<body>\n{{ content }}\n</body>\n</html>\n"

  def self.build(root, files, config = {}, name: "_site")
    source = File.join(root, "src")
    write(source, { "_layouts/default.html" => LAYOUT }.merge(files))
    site = Jekyll::Site.new(Jekyll.configuration(settings(source, File.join(root, name)).merge(config)))
    site.process
    site
  end

  def self.write(source, files)
    files.each do |relative, content|
      path = File.join(source, relative)
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, content)
    end
  end

  def self.settings(source, destination)
    {
      "source" => source, "destination" => destination, "url" => "https://example.com", "baseurl" => "/blog",
      "title" => "My Blog", "author" => "Ann", "permalink" => "/:title/", "quiet" => true,
      "disable_disk_cache" => true,
      "defaults" => [{ "scope" => { "path" => "" }, "values" => { "layout" => "default" } }]
    }
  end
end
