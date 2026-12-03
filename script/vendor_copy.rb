#!/usr/bin/env ruby
# frozen_string_literal: true

# Copies the theme's files into a site or add-on folder, for places that use
# the theme without the gem (museum-theme_cb-add-on, CB-multilingual).
#
#   ruby script/vendor_copy.rb DIR            # write the files into DIR
#   ruby script/vendor_copy.rb DIR --check    # exit 1 if DIR's copy differs from this checkout
#
# The gem stays the source of truth: do not edit the copies, fix the gem and
# run this again.
#
# The files go to the same paths as in the gem (_includes/, _layouts/, _sass/),
# so they sit among the site's own files. MUSEUM-THEME.md in DIR records the
# version and the list of copied files; the next run uses that list to remove
# files the gem no longer has.
#
# Slot files (museum-nav-extra.html) are written only when DIR has none: a
# site puts its own items there, so its version is kept and not checked.

require "fileutils"

ROOT = File.expand_path("..", __dir__)
# The gemspec lists its files with Dir[], relative to the current folder: load it from ROOT.
SPEC = Dir.chdir(ROOT) { Gem::Specification.load("cb-museum-theme.gemspec") }
VERSION = SPEC.version.to_s
NOTE = "MUSEUM-THEME.md"
SLOTS = %w[_includes/museum-nav-extra.html].freeze
FILES = Dir.chdir(ROOT) { SPEC.files.select { |f| File.file?(f) } - %w[LICENSE README.md] }.sort.freeze
COPIED = (FILES - SLOTS).freeze

NOTE_TEXT = <<~MD
  # cb-museum-theme #{VERSION} (copied files)

  The files listed below are a copy of the
  [cb-museum-theme](https://github.com/nakamura196/cb-museum-theme) gem, version #{VERSION}.
  They let this site use the theme without the gem in its `Gemfile`.

  Do not edit these files here. Send fixes to cb-museum-theme (issue or pull request),
  then update the copy with `ruby script/vendor_copy.rb <this folder>` in a checkout of
  cb-museum-theme (`--check` tells whether the copy matches).

  Files (MIT License, see the gem's `LICENSE`):

  #{COPIED.map { |f| "- `#{f}`" }.join("\n")}

  The menu slot `#{SLOTS.join('`, `')}` is copied only when missing: a site may put its own
  items there (for example a language switch), and that version is kept.
MD

def listed(dir)
  path = File.join(dir, NOTE)
  return [] unless File.file?(path)

  File.read(path).scan(/^- `([^`]+)`$/).flatten
end

dir, flag = ARGV
abort "usage: ruby script/vendor_copy.rb DIR [--check]" if dir.nil? || (flag && flag != "--check")
abort "cb-museum-theme: #{dir} is not a folder" unless File.directory?(dir)

want = COPIED.to_h { |f| [f, File.binread(File.join(ROOT, f))] }.merge(NOTE => NOTE_TEXT)

if flag == "--check"
  stale = (listed(dir) - COPIED).select { |f| File.exist?(File.join(dir, f)) }
  diff = want.keys.reject { |f| File.file?(File.join(dir, f)) && File.binread(File.join(dir, f)) == want[f] }
  missing_slots = SLOTS.reject { |f| File.file?(File.join(dir, f)) }
  problems = diff + stale.map { |f| "#{f} (no longer in the gem)" } + missing_slots.map { |f| "#{f} (missing)" }
  if problems.empty?
    puts "cb-museum-theme: #{dir} matches #{VERSION}"
  else
    warn "cb-museum-theme: #{dir} differs from #{VERSION}: #{problems.join(', ')}"
    exit 1
  end
else
  (listed(dir) - COPIED).each { |f| FileUtils.rm_f(File.join(dir, f)) }
  want.each do |f, content|
    path = File.join(dir, f)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, content)
  end
  added = SLOTS.reject { |f| File.file?(File.join(dir, f)) }
  added.each do |f|
    FileUtils.mkdir_p(File.dirname(File.join(dir, f)))
    FileUtils.cp(File.join(ROOT, f), File.join(dir, f))
  end
  puts "cb-museum-theme: wrote #{want.length + added.length} files to #{dir} (#{VERSION})"
end
