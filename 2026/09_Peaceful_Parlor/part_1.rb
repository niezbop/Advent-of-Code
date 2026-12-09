input = ARGV[0]

POSSIBILITIES = %w(- | J L 7 F).freeze

OK_TOP = %w(7 F |).freeze
NO_TOP = %w(J L -).freeze
OK_RIGHT = %w(J 7 -).freeze
NO_RIGHT = %w(L F |).freeze
OK_BOTTOM = %w(J L |).freeze
NO_BOTTOM = %w(7 F -).freeze
OK_LEFT = %w(L F -).freeze
NO_LEFT = %w(J 7 |).freeze

CONSTRAINTS = {
  # char => [top, right, bottom, left]
  '#' => [NO_TOP, NO_RIGHT, NO_BOTTOM, NO_LEFT],
  '-' => [NO_TOP, OK_RIGHT, NO_BOTTOM, OK_LEFT],
  '|' => [OK_TOP, NO_RIGHT, OK_BOTTOM, NO_LEFT],
  'J' => [OK_TOP, NO_RIGHT, NO_BOTTOM, OK_LEFT],
  'L' => [OK_TOP, OK_RIGHT, NO_BOTTOM, NO_LEFT],
  '7' => [NO_TOP, NO_RIGHT, OK_BOTTOM, OK_LEFT],
  'F' => [NO_TOP, OK_RIGHT, OK_BOTTOM, NO_LEFT]
}.freeze

class Tile
  attr_accessor :x, :y
  attr_accessor :candidates

  def self.set(x, y, character)
    return self.new(x, y, [character])
  end

  def initialize(x, y, candidates)
    @x = x
    @y = y
    @candidates = candidates.dup
  end

  def entropy
    candidates.count
  end

  def collapsed?
    entropy <= 1
  end

  def character
    raise StandardError, "Character is not yet fixed" unless collapsed?
    return candidates.first
  end

  def collapse(constraints)
    return if collapsed?
    @candidates = @candidates.intersection(constraints)
    raise StandardError, "Tile no longer has any candidates" if entropy == 0
  end
end

# NOTE: lines are reversed after initial read to start from the bottom
#       in order to conserve semantic meaning of top/bottom
#       and keep 0,0 as bottom-left
# NOTE: board and tile coordinates are switched
#       to preserve traditional coordinate system for tiles
#       x: left/right
#       y: bottom/top
#       while board coordinates are assumed from file reading
#       which iterates on lines (rows -> y) first
board = File.readlines(input).map(&:strip).reverse.each_with_index.map do |line, i|
  line.chars.each_with_index.map do |c,j|
    if c == '.'
      Tile.new(j,i,POSSIBILITIES)
    else
      Tile.set(j,i,c)
    end
  end
end

BOARD_HEIGHT = board.length
BOARD_WIDTH = board[0].length

# Flatten board for easier iteration
board.flatten!

# Flat index
def fi(x,y)
  y * BOARD_WIDTH + x
end

# Collapse borders first
BOARD_HEIGHT.times do |y|
  board[fi(0,y)].collapse(NO_RIGHT)
  board[fi(BOARD_WIDTH-1,y)].collapse(NO_LEFT)
end

BOARD_WIDTH.times do |x|
  board[fi(x,0)].collapse(NO_TOP)
  board[fi(x,BOARD_HEIGHT-1)].collapse(NO_BOTTOM)
end

propagated = Array.new

loop do
  propagation_candidates = board.select(&:collapsed?) - propagated

  if propagation_candidates.none?
    puts "Propagation finished, no candidates remaining"
    break
  end

  propagation_candidates.each do |tile|
    char = tile.character
    x,y = [tile.x, tile.y]

    unless y >= BOARD_HEIGHT-1 # Propagate top
      board[fi(x,y+1)].collapse(CONSTRAINTS[char][0])
    end
    unless x >= BOARD_WIDTH-1 # Propagate right
      board[fi(x+1,y)].collapse(CONSTRAINTS[char][1])
    end
    unless y <= 0 # Propagate bottom
      board[fi(x,y-1)].collapse(CONSTRAINTS[char][2])
    end
    unless x <= 0 # Propagate left
      board[fi(x-1,y)].collapse(CONSTRAINTS[char][3])
    end

    propagated << tile
  end
end

unless (ARGV & ['-p', '--preview']).none?
  puts '=' * BOARD_WIDTH
  BOARD_HEIGHT.times.reverse_each do |y|
    row = BOARD_WIDTH.times.map do |x|
      tile = board[fi(x,y)]

      if tile.collapsed?
        tile.character
      else
        '.'
      end
    end

    puts row.join('')
  end
  puts '=' * BOARD_WIDTH
end

COSTS = {
  '|' => 2,
  '-' => 3,
  'F' => 5,
  '7' => 7,
  'L' => 11,
  'J' => 13
}.freeze

def cost(tile)
  return 0 unless tile.collapsed?

  c = tile.character
  return 0 if c == '#'

  x,y = [tile.x, tile.y]
  base = COSTS[c]

  position_factor = 1
  position_factor += (BOARD_HEIGHT-1)-y
  position_factor += x*1000

  return base * position_factor
end

# board.each do |tile|
#   puts "#{tile.x},#{tile.y} [#{tile.candidates.join(',')}]: #{cost(tile)}"
# end

total = board.map {|tile| cost(tile)}.sum
puts total
