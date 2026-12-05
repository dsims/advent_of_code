filename = ARGV[0] || "input/test#{File.basename(__FILE__)[/\d+/]}.txt"

all_buttons = []
all_buttons = File.foreach(filename, chomp: true).first.split(' ').map do |btn|
  btn.gsub('[', '').gsub(']', '')
end

def press_button(value, button)
  case button
  # Digit: 9
  when /^(\d)$/
    digit = Regexp.last_match(1)
    value = value == "0" ? digit : value + digit
  # Multiply: *11
  when /^\*(\d+)$/
    value = (value.to_i * Regexp.last_match(1).to_i).to_s
  # Divide: /7
  when /^\/(\d+)$/
    divisor = Regexp.last_match(1).to_i
    value = (value.to_i / divisor).to_s
  # Replace: 1->8
  when /^(\d)->(\d)$/
    from, to = Regexp.last_match.captures
    value = value.gsub(from, to)
  when "oct"
    value = value.to_i.to_s(8) 
  when "bksp"
    value = value.length == 1 ? "0" : value.chop
  else
    raise "Unknown button: #{button}"
  end
end

def calculate(combos,combo)
  value = "0"
  combo.each do |button|
    value = press_button(value, button)
  end
  combos[value.to_i] = "#{combo.join(' ')}" if value.to_i != 0 && !combos[value.to_i]
  value.to_i
end

combos = {}
values = []
(1..3).each do |size|
  all_buttons.repeated_permutation(size) do |combo|
    values << calculate(combos, combo)
  end
end
puts combos.sort_by{|k, v| k}.map{|k, v| "#{k}: #{v}"}
puts "Part 1: #{values.uniq.sum}"

# DFS: stackoverflow :)
# BFS:
seen = {"0" => true}
queue = ["0"]
index = 0
while index < queue.length
  value = queue[index]
  index += 1
  all_buttons.each do |button|
    new_value = press_button(value, button)
    next if new_value.length > 4 || seen[new_value]

    seen[new_value] = true
    queue << new_value
  end
end

puts "Part 2: #{seen.keys.map(&:to_i).sum}"