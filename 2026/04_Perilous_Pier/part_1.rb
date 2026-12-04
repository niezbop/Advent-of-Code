input = ARGV[0]

CHARACTERS = 'roygbv'.chars.freeze

class Pattern
  attr_accessor :elements

  def initialize(string)
    @elements = string.chars
  end

  def length
    @elements.size
  end

  def [](index)
    return @elements[index%length]
  end

  def []=(index, value)
    @elements[index%length] = value
  end

  def applies?(string)
    string.chars.each_with_index do |c,i|
      next if c == '?'
      e = self[i]
      e = self[i] = c if e == '?'
      return false if e != c
    end

    return true
  end

  def to_s
    @elements.join('')
  end
end


def find_minimal_pattern(line)
  (0..line.size-1).each do |i|
    head = line[0..i]
    tail = line[i+1..-1]

    pattern = Pattern.new(head)

    return pattern if pattern.applies?(tail)
  end

  return nil
end

total = 0

File.readlines(input).map(&:strip).each do |line|
  total += find_minimal_pattern(line).length
rescue => e
  puts e.message
  puts line
  exit(-1)
end

puts total
