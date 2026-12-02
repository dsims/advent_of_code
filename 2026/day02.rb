filename = ARGV[0] || "input/test#{File.basename(__FILE__)[/\d+/]}.txt"

data = File.foreach(filename, chomp: true).first

instructions = data.chars
pattern = 'roygbv'

def calc(prgrm)
  distance = 0
  pattern = 'roygbv'
  prgrm.each do |v|
    pos = pattern.index(v)
    pos = 6 if pos == 0
    distance += pos
    pattern = pattern[pos..-1] + pattern[0...pos]
  end
  return distance
end
puts "Part 1: #{calc(instructions)}"

pattern = 'rvbgyo'
final = []
pattern.chars.each do |p|
  while !(idx = instructions.index{|i| i == p}).nil?
    final << p
    instructions[idx] = nil
  end
end
puts "Part 2: #{calc(final)}"
