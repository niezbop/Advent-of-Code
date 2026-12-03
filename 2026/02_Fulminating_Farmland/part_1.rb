input = ARGV[0]

characters = File.read(input).strip.chars

ORDER = 'roygbv'.chars.freeze

current_index = 0
total = 0

characters.each do |c|
  index = ORDER.index(c)
  distance = (index - current_index) % 6
  distance = 6 if distance == 0
  total += distance
  current_index = index
end

puts total
