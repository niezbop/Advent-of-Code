input = ARGV[0]

map = File.readlines(input).map(&:strip).map(&:chars)

def is_square?(map, i, j, side)
  return false if i + side >= map.length
  return false if j + side >= map[0].length

  return map[i+side][j] == '#' && map[i+side][j+side] == '#'
end


square_count = 0
map.each_with_index do |row, i|
  row.each_with_index do |spot, j|
    next if spot != '#'
    
    row.each_with_index do |other, k|
      next if k <= j
      next if other != '#'
      if is_square?(map, i, j, k-j)
        # puts "SQUARE #{i},#{j} side #{k-j}"
        square_count += 1
      end
    end
  end
end

puts square_count
