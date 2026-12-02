#!/usr/bin/env ruby
# Lists Trial Odds drugs that have no hand-written background yet, and background entries that match no drug
# (usually a typo in the slug). Exits 1 if either list is non-empty, so a daily job can flag it.
# Run from the repo root: ruby _scripts/check_trialodds_background.rb
require "json"
require "yaml"
require "date"

root = File.expand_path("..", __dir__)
topics = JSON.parse(File.read(File.join(root, "_data/trialodds.json")))["topics"]
bg_path = File.join(root, "_data/trialodds_background.yml")
bg = File.exist?(bg_path) ? (YAML.safe_load(File.read(bg_path), permitted_classes: [Date]) || {}) : {}

slugs = topics.map { |t| t["slug"] }
missing = topics.reject { |t| bg.key?(t["slug"]) }
unused = bg.keys - slugs

missing.each { |t| puts "No background for #{t['drug']}: add a '#{t['slug']}:' entry to _data/trialodds_background.yml" }
unused.each { |s| puts "Background entry '#{s}' matches no drug in _data/trialodds.json (check the spelling)" }
puts "All #{slugs.size} drugs have background." if missing.empty? && unused.empty?
exit(missing.empty? && unused.empty? ? 0 : 1)
