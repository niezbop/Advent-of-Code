input = ARGV[0]

map = File.readlines(input).map(&:strip).map(&:chars)


# Origin (i,j)
# Top-right (i+u, j+v)
# => side vectors are (u, v), (v, -u)
# Bottom-left (i+v, j-u)
# Bottom-right (i+u+v, j+v-u)
def is_square?(map, i, j, u, v)
  return false if j-u < 0
  return false if i+u+v >= map.length

  return map[i+v][j-u] == '#' && map[i+u+v][j+v-u] == '#'
end


square_count = 0
map.each_with_index do |row, i0|
  row.each_with_index do |spot, j0|
    next if spot != '#'
    next if j0 >= row.length - 1 # Skip check for last column, can't be start
    
    map[i0..-1].each_with_index do |other_row, i|
      # i1 = i0+i
      other_row[j0+1..-1].each_with_index do |other_spot, j|
        next if other_spot != '#'
        # j1 = j0+1+j
        
        if is_square?(map, i0,j0, i,j+1)
          square_count += 1    
          # puts "SQUARE #{i0},#{j0} side vectors (#{i},#{j+1}) and (#{j+1},#{-i})"
        end
      end
    end
  end
end

puts square_count
