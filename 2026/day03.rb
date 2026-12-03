filename = ARGV[0] || "input/test#{File.basename(__FILE__)[/\d+/]}.txt"

grid = []
File.foreach(filename, chomp: true).each do |line|
  grid << line.chars
end

squares = 0

grid.each_with_index do |row, row_index|
  row.each_with_index do |spot, col_index|
    # look for trees
    next if col_index == row.length - 1 # skip the last column
    if spot == '#'
      (col_index+1..row.length-1).each_with_index do |i, steps|
        steps += 1
        # check for right corner
        if row[i] == '#'
          # find bottom left and right corner
          if grid.dig(row_index+steps, col_index) == '#' && grid.dig(row_index+steps,col_index+steps) == '#'
            squares += 1
          end
        end
      end
    end
  end
end
puts "Part 1: #{squares}"

squares = 0

grid.each_with_index do |row, row_index|
  row.each_with_index do |spot, col_index|
    # look for trees
    if spot == '#'
      # look for any tree to the right and equal or below, so need x steps and y steps
      (row_index..grid.length-1).each_with_index do |search_y, y_steps|
        (col_index..row.length-1).each_with_index do |search_x, x_steps|
          next if search_y == row_index && search_x == col_index
          next if search_x == col_index
          next if row_index + x_steps < 0
          next if col_index - y_steps < 0
          if grid.dig(search_y, search_x) == '#'
            # found upper right corner, potentially angled
            # check bottom left and bottom right corners at x-y_steps and y+x_steps from the start and upper right corner
            if grid.dig(row_index+x_steps, col_index-y_steps) == '#' && grid.dig(search_y+x_steps, search_x-y_steps) == '#'
              squares += 1
            end
          end
        end
      end
    end
  end
end
puts "Part 2: #{squares}"