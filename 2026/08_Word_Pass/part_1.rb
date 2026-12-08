input = ARGV[0]

lines = File.readlines(input).map(&:strip)

seed = lines[0].split('Seed: ').last
start = lines[1].split('Password start: ').last.to_i
length = lines[2].split('Password length: ').last.to_i

construct = seed
n = 0

loop do
  construct += construct[n..2*n].reverse
  n += 1
  break if construct.length >= start + length
end

puts construct[start-1..start-1+length-1]
