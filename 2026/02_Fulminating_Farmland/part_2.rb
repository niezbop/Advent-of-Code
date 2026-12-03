input = ARGV[0]

characters = File.read(input).strip.chars

ORDER = 'roygbv'.chars.freeze

current_index = 0
total = 0

def distance(a,b)
  ia = ORDER.index(a)
  ib = ORDER.index(b)

  d = (ib - ia) % 6
  d = 6 if d == 0
  return d
end

char_count = characters.group_by(&:itself).transform_values(&:count)

new_characters = ORDER.drop(1).reverse.prepend('r').reduce([]) do |acc, c|
  next acc unless char_count.has_key?(c)
  acc += [c] * char_count[c]
end

new_characters.each do |c|
  index = ORDER.index(c)
  distance = (index - current_index) % 6
  distance = 6 if distance == 0
  total += distance
  current_index = index
end

puts total

