input = ARGV[0]

class Coordinates
  attr_accessor :x, :y
  attr_accessor :points

  def initialize(x,y)
    @x = x
    @y = y
  end

  def resolved?
    !(x.nil? or y.nil?)
  end

  def resolve
    raise NotImplementedError
  end

  def coordinates
    resolve unless resolved?
    return [x,y]
  end
end

class FromCoordinates < Coordinates
  attr_accessor :origin, :vector

  def initialize(origin, vector)
    @origin = origin
    @vector = vector
  end

  def resolve
    x0,y0 = self.points[origin].coordinates

    self.x = x0 + vector[0]
    self.y = y0 + vector[1]
  end
end

class BetweenCoordinates < Coordinates
  attr_accessor :a, :b

  def initialize(a,b)
    @a = a
    @b = b
  end

  def resolve
    xa, ya = self.points[a].coordinates
    xb, yb = self.points[b].coordinates

    self.x = (xa+xb)/2
    self.y = (ya+yb)/2
  end
end

POINTS = Hash.new

File.readlines(input).map(&:strip).each do |line|
  point = coordinates = nil
  if line.include?('is at')
    point, instruction = line.split(' is at ')
    x,y = instruction.split(',').map(&:to_i)
    coordinates = Coordinates.new(x,y)
  elsif line.include?('from')
    point, instruction = line.split(' is ')
    vector, origin = instruction.split(' from ')
    u,v = vector.split(',').map(&:to_i)
    coordinates = FromCoordinates.new(origin, [u,v])
  elsif line.include?('between')
    point, instruction = line.split(' is between ')
    a,b = instruction.split(' and ')
    coordinates = BetweenCoordinates.new(a,b)
  else
    raise ArgumentError, "#{line} is not a valid instruction"
  end

  coordinates.points = POINTS
  POINTS[point] = coordinates
end

puts POINTS['SHOVEL'].coordinates.join(',')
