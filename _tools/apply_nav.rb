#!/usr/bin/env ruby
# Reads _tools/nav.yml and writes `nav:` and `nav_order:` into each page's front matter.
# Usage (from repo root):  ruby _tools/apply_nav.rb [--dry-run]
require 'yaml'

tools = __dir__
root  = File.expand_path('..', tools)
cfg   = YAML.load_file(File.join(tools, 'nav.yml'))
dry   = ARGV.include?('--dry-run')

def set_key(fm, key, value)
  line = "#{key}: #{value}"
  if fm =~ /^#{key}:.*$/
    fm.sub(/^#{key}:.*$/, line)
  else
    fm.chomp + "\n" + line
  end
end

changed = 0
rows = []
cfg.each do |stem, opt|
  path = [File.join(root, '_pages', "#{stem}.md"), File.join(root, "#{stem}.md")].find { |f| File.exist?(f) }
  unless path
    puts "SKIP  #{stem}: no #{stem}.md in _pages/ or repo root"
    rows << [stem, opt, 'file not found']
    next
  end
  text = File.read(path)
  m = text.match(/\A---[ \t]*\n(.*?)\n---[ \t]*\n/m)
  unless m
    puts "SKIP  #{stem}: no front matter in #{path}"
    rows << [stem, opt, 'no front matter']
    next
  end
  fm = m[1]
  new_fm = set_key(fm, 'nav', opt['show'] ? 'true' : 'false')
  new_fm = set_key(new_fm, 'nav_order', opt['order'])
  if new_fm == fm
    puts "ok    #{stem}: already up to date"
    rows << [stem, opt, 'unchanged']
  else
    changed += 1
    rows << [stem, opt, dry ? 'would update' : 'UPDATED']
    File.write(path, text.sub(m[1], new_fm)) unless dry
    puts "#{dry ? 'would set' : 'set  '} #{stem}: nav: #{opt['show']}, nav_order: #{opt['order']}"
  end
end

puts
puts changed.zero? ? 'Nav settings: no changes.' : "Nav settings: #{changed} page(s) #{dry ? 'would be ' : ''}updated."
puts
puts format('%-14s %-9s %-6s %s', 'PAGE', 'VISIBLE', 'ORDER', 'STATUS')
rows.sort_by { |_, o, _| o['order'] }.each do |stem, o, status|
  puts format('%-14s %-9s %-6s %s', stem, o['show'] ? 'yes' : 'hidden', o['order'], status)
end
