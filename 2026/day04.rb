filename = ARGV[0] || "input/test#{File.basename(__FILE__)[/\d+/]}.txt"

barcodes = []
File.foreach(filename, chomp: true).each do |line|
  barcodes << line.chars
end

def check_pattern(barcode, pattern)
  check = "".ljust(barcode.length, pattern)
  barcode.each_with_index do |char, index|
    if check[index] != char && char != '?'
      return false
    end
  end
  return true
end

def find_pattern(barcode)
  pattern = ''
  barcode.each do |char|
    if char == '?'
      scores = {'r': nil, 'o': nil, 'y': nil, 'g': nil, 'b': nil, 'v': nil}
      scores.keys.each do |char_try|
        pattern << char_try.to_s
        return pattern if check_pattern(barcode, pattern)
        pattern.chop!
      end
      return nil
    else
      pattern << char
      return pattern if check_pattern(barcode, pattern)
    end
  end
end

def try_barcode(barcode)
  found = find_pattern(barcode)
  if found
    return found
  else
    scores = {'r': nil, 'o': nil, 'y': nil, 'g': nil, 'b': nil, 'v': nil}
    index = barcode.index('?')
    return nil unless index > -1
    scores.keys.each do |char_try|
      barcode[index] = char_try.to_s
      scores[char_try] = try_barcode(barcode.dup)
    end
    found = scores.values.compact.sort_by(&:length).first
    if found
      return found
    end
  end
  return nil
end

scores = []
barcodes.each_with_index do |barcode, index|
  found = try_barcode(barcode)
  if found
    # puts "found #{found}"
    scores << found.length
  else
    puts "not found?"
  end
end
puts "Part 1: #{scores.sum}"

barcode_full = ''
File.foreach(filename, chomp: true).each do |line|
  barcode_full += line
end

def find_char(barcode, char, start, space)
  (start..barcode.length-1).step(space).each do |idx|
    if barcode[idx] != char && barcode[idx] != '?' && char != '?'
      return false
    end
  end
  return true
end

def check_space(barcode, space)
  barcode.chars.each_with_index do |char, index|
    return false if !find_char(barcode, char, index, space)
  end
  return true
end

(1..barcode_full.length-1).each do |space|
  return puts "Part 2: #{space}" if check_space(barcode_full, space)
end
