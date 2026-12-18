#!/usr/bin/env ruby
# Strict YAML check: syntax errors AND duplicate keys (which plain YAML.load_file silently accepts).
# Usage: ruby _tools/check_yaml.rb file1.yml [file2.yml ...]
require 'yaml'

def dup_keys(node, path, found)
  case node
  when Psych::Nodes::Mapping
    seen = {}
    node.children.each_slice(2) do |k, v|
      key = k.respond_to?(:value) ? k.value : k.to_s
      if seen[key]
        found << "duplicate key '#{key}' at #{path.empty? ? 'top level' : path.join('.')} (lines #{seen[key]} and #{k.start_line + 1})"
      end
      seen[key] ||= k.start_line + 1
      dup_keys(v, path + [key], found)
    end
  when Psych::Nodes::Sequence, Psych::Nodes::Document, Psych::Nodes::Stream
    node.children.each { |c| dup_keys(c, path, found) }
  end
end

bad = false
ARGV.each do |f|
  begin
    ast = Psych.parse_file(f)
    found = []
    dup_keys(ast, [], found) if ast
    if found.empty?
      puts "ok    #{f}"
    else
      bad = true
      puts "FAIL  #{f}"
      found.each { |m| puts "      #{m}" }
    end
  rescue Psych::SyntaxError => e
    bad = true
    puts "FAIL  #{f}\n      #{e.message}"
  end
end
exit(bad ? 1 : 0)
