filename = ARGV[0] || "input/test#{File.basename(__FILE__)[/\d+/]}.txt"

things = Hash.new(0)
File.readlines(filename, chomp: true).each_with_index do |val, i|
  things[val] += 1
end

things1 = things.sort_by { |k, v| -v }.to_h
puts things1.take(3).to_h
puts things1.take(3).to_h.keys.map(&:to_i).reduce(:*)

things2 = things.sort_by { |k, v| v }.to_h
puts things2.take(3).to_h
puts things2.take(3).to_h.keys.map(&:to_i).reduce(:*)
