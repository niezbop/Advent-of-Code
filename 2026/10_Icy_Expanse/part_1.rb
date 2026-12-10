input = ARGV[0]

regions = []

current_region = []

File.readlines(input).map(&:strip).each do |line|
  if line.empty?
    regions << current_region
    current_region = []
  else
    current_region << line.chars
  end
end
regions << current_region

# A*
def find_path(region, start = [1,1], finish = [-2,-2])
  finish[0] = region.length + finish[0] if finish[0] < 0
  finish[1] = region[0].length + finish[1] if finish[1] < 0

  def distance(pointA,pointB)
    xa,ya = pointA
    xb,yb = pointB

    return Math.sqrt((xa-xb)**2 + (ya-yb)**2)
  end

  def reconstruct_path(came_from, current)
    path = [current]
    while came_from.has_key?(current)
      current = came_from[current]
      path.unshift(current)
    end
    return path
  end

  heuristic = Proc.new do |(x,y)|
    next Float::INFINITY if region[x][y] == '#'
    distance(start, [x,y])
  end

  open_set = Set.new([start])

  came_from = Hash.new

  g_score = Hash.new {|h,k| h[k] = Float::INFINITY }
  g_score[start] = 0

  f_score = Hash.new {|h,k| h[k] = Float::INFINITY }
  f_score[start] = heuristic.call(start)

  until open_set.empty?
    current = open_set.sort_by {|c| f_score[c]}.first

    return reconstruct_path(came_from, current) if current == finish
     
    open_set.delete(current)
    x,y = current

    neighbouring_g_score = g_score[current] + 1
    [
      [x-1,y],
      [x,y+1],
      [x+1,y],
      [x,y-1]
    ].each do |neighbour|
      xn,yn = neighbour
      # Ignore out-of-bounds
      next if xn <= 0 or xn >= region.length - 1
      next if yn <= 0 or yn >= region[0].length - 1

      if neighbouring_g_score < g_score[neighbour]
        came_from[neighbour] = current
        g_score[neighbour] = neighbouring_g_score
        f_score[neighbour] = neighbouring_g_score + heuristic.call(neighbour)

        open_set.add(neighbour) unless open_set.include?(neighbour)
      end
    end
  end
  raise StandardError
end

result = 1
regions.each do |region|
  robot_count = region[1].select {|c| c == '@'}.count

  raise 'Region is not cleanly divisable' unless (region[0].length % robot_count) == 1

  sub_region_length = (region[0].length - 1) / robot_count
  region_steps = 0
  robot_count.times do |i|
    a = i*sub_region_length
    b = a + sub_region_length
    sub_region = region.map {|l| l[a..b] }

    path = find_path(sub_region)
    region_steps += path.count - 1 # Path start is not a step
  end
  result *= region_steps
end

puts result
