filename = ARGV[0] || "input/test#{File.basename(__FILE__)[/\d+/]}.txt"

light_connections = Hash.new([])
known_coordinates = {}
File.foreach(filename, chomp: true) do |line|
  light, connections = line.split('-')
  connections = connections.split(',').map{ |conn| conn.to_i }
  light_connections[light.to_i] = light_connections[light.to_i] |= connections
  connections.each do |conn|
    light_connections[conn.to_i] = light_connections[conn.to_i] |= [light.to_i]
  end
end

target_length = (Math.sqrt(light_connections.keys.length) - 1) / 2
border_lights = light_connections.collect{ |k, v| k if v.length < 4 }.compact
interior_lights = light_connections.collect{ |k, v| k if v.length == 4 }.compact

# BFS again!
# Get distance from start to every other light
def distances_from(light_connections, start, border_lights=nil, target_length=nil)
  distances = {start => 0}
  queue = [start]
  index = 0

  while index < queue.length
    light = queue[index]
    index += 1

    light_connections[light].each do |connection|
      # already seen
      next if distances.key?(connection)

      distances[connection] = distances[light] + 1
      if target_length && border_lights.include?(connection)
        # Part 1 only cares about shortest distance to border so return early
        return distances[connection] == target_length
      end

      queue << connection
    end
  end
  return false if target_length
  return distances
end

# check each interior lights to see if distance to border is same on all sides
interior_lights.each do |light|
  break puts "Part 1: #{light}" if distances_from(light_connections, light, border_lights, target_length)
end

known_coordinates[1] = [47, 30]
known_coordinates[2] = [29, 59]
known_coordinates[3] = [56, 35]
target_light = 2026

if filename.include?('test')
  known_coordinates[1] = [11, 20]
  known_coordinates[2] = [10, 22]
  known_coordinates[3] = [12, 20]
  target_light = 7
end

# shortest-path distances to every light.
distances_from_anchors = {
  1 => distances_from(light_connections, 1),
  2 => distances_from(light_connections, 2),
  3 => distances_from(light_connections, 3)
}

# Check every light to see if we can find a single spot that has the correct distance to every known "anchor" light, then use that new spot to find more.
loop do
  occupied = known_coordinates.values.to_h { |position| [position, true] }
  newly_located = {}

  # for each light, check every possible position within the distance
  light_connections.keys.each do |light|
    next if known_coordinates.key?(light)

    min_row = -Float::INFINITY
    max_row = Float::INFINITY
    min_col = -Float::INFINITY
    max_col = Float::INFINITY
    
    # get light's range of overlapping positions from the anchors
    distances_from_anchors.each do |anchor, distances|
      anchor_row, anchor_col = known_coordinates[anchor]
      distance = distances[light]
      min_row = [min_row, anchor_row - distance].max
      max_row = [max_row, anchor_row + distance].min
      min_col = [min_col, anchor_col - distance].max
      max_col = [max_col, anchor_col + distance].min
    end

    # Check positions in the range to find a one-and-only match from every anchor's "Manhattan" distance.
    # Skip it if there is more than one possible position (need more anchors)
    candidate = nil
    multiple_candidates = false
    (min_row..max_row).each do |row|
      (min_col..max_col).each do |col|
        position = [row, col]
        next if occupied[position]

        # Check if all anchors match the distance to this position
        next unless distances_from_anchors.all? do |anchor, distances|
          anchor_row, anchor_col = known_coordinates[anchor]
          manhattan_distance = (row - anchor_row).abs + (col - anchor_col).abs 
          manhattan_distance == distances[light]
        end

        if candidate
          multiple_candidates = true
          break
        end
        candidate = position
      end
      break if multiple_candidates
    end

    if candidate && !multiple_candidates
      newly_located[light] = candidate
      break if light == target_light # found the target, we can bail early
    end
  end

  # Nothing left to do
  break if newly_located.empty?

  # Add this batch of new anchors, then recheck everything!
  known_coordinates.merge!(newly_located)
  newly_located.each_key do |anchor|
    distances_from_anchors[anchor] = distances_from(light_connections, anchor)
  end

  # actually, we found the target! we can bail early
  break if known_coordinates.key?(target_light)
end

target_pos = known_coordinates[target_light]
puts "Part 2: #{target_pos.join(',')}"
