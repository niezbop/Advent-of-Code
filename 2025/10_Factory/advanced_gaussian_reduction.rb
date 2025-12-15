input_file = ARGV[0]
verify = ARGV.include?('--verify')
visualize = ARGV.include?('--visualize')
run_machine = if ARGV.include?('--run')
  ARGV[ARGV.index('--run') +1].to_i
else
  false
end

class Machine
  attr_accessor :expected_lights, :buttons, :joltage_requirements

  def initialize(line)
    self.buttons = Array.new
    line.strip.split(/\s+/).each do |element|
      if element[0] == '['
        self.expected_lights = element[1..-2].chars.map {|c| c == '#'}
      elsif element[0] == '('
        self.buttons << element[1..-2].split(',').map(&:to_i)
      elsif element[0] == '{'
        self.joltage_requirements = element[1..-2].split(',').map(&:to_i) 
      else
        raise ArgumentError, "Character not valid at the beginning of #{element}"
      end
    end
  end

  # A hash which indicates which voltages are activated by which buttons
  def joltage_buttons
    return self.joltage_requirements.each_with_index.map do |_, i|
      j_buttons = []
      buttons.each_with_index {|b,j| j_buttons << j if b.include?(i) }
      [i, j_buttons]
    end.to_h
  end

  def to_s
    return [
      "[#{expected_lights.map {|l| l ? '#' : '.'}.join('')}]",
      buttons.map {|b| "(#{b.join(',')})"},
      "{#{joltage_requirements.join(',')}}"
    ].flatten.join(' ')
  end
end

machines = File.readlines(input_file).map {|l| Machine.new(l) }

def gaussian_triangle(matrix, result)
  a = matrix.map(&:dup)
  b = result.dup
  h,k = [0,0]
  m,n = [a.size, a[0].size]

  while (h < m and k < n) do
    i_max = (h..m-1).max {|i0,i1| a[i0][k].abs <=> a[i1][k].abs }
    if a[i_max][k] == 0
      k += 1
    else
      a[h], a[i_max] = [a[i_max], a[h]]
      b[h], b[i_max] = [b[i_max], b[h]]
      (h+1..m-1).each do |i|
        # f = a[i][k] / a[h][k]
        # With a[i][k] = X0 and a[h][k] = X1,
        #   we want only integers (but as small as possible)
        #   but we don't know if X1 divides X0
        #   so we multiply the whole line by LCM(X0,X1)/X0
        #   and end up with X0 * LCM(X0,X1) / (X0 * X1) = LCM(X0,X1)/X1
        #   which is an integer by definition
        lcm = a[i][k].lcm(a[h][k])
        scaler = a[i][k].zero? ? 1 : lcm / a[i][k]
        f = lcm / a[h][k] # = scaler * a[i][k] / a[h][k] but more reliable
        a[i][k] = 0
        b[i] = b[i] * scaler - b[h] * f
        (k+1..n-1).each do |j|
          a[i][j] = a[i][j] * scaler - a[h][j] * f
        end
      end
      h += 1
      k += 1
    end
  end
  return [a,b]
end

class ResolutionError < StandardError; end

def recursive_resolve_row(index, matrix, result, current_solution)
  puts "Solving row #{index}: #{current_solution}"
  row = matrix[index]
  first_non_zero = row.find_index {|i| !i.zero? }
  if first_non_zero.nil?
    # Could be resolved
    return nil unless result[index].zero?
    return recursive_resolve_row(index + 1, matrix, result, current_solution)
  end

  degrees_of_freedom = (first_non_zero..row.size-1).select do |k|
    next false if row[k].zero?
    matrix.first(index).all? {|preceding_row| preceding_row[k].zero? }
  end

  remaining_value = result[index] - current_solution.each_with_index.map { |s,i| s*row[i] }.sum
  new_solution = nil
  sub_solutions = degrees_of_freedom.map do |k|
    q, r = remaining_value.divmod(row[k])
    next nil unless r.zero?
    next nil if q < 0 

    solution = current_solution.dup
    solution[k] = q

    if index < matrix.size - 1
      solution = recursive_resolve_row(index + 1, matrix, result, solution)
    end
    solution
  end.compact
  new_solution = sub_solutions.sort_by {|solution| solution.sum}.first

  return new_solution
end

def resolve_matrix(triangle_matrix, result)
  solution = triangle_matrix[0].size.times.map { 0 }
  return recursive_resolve_row(0, triangle_matrix.reverse, result.reverse, solution)
end

def puts_matrix_and_result(matrix, result)
  puts matrix.each_with_index.map {|row, i| "#{row.join(' ')} | #{result[i]}" }
end

def verify_solution(solution, machine)
  result = machine.joltage_requirements.map {0}
  solution.each_with_index do |value, i|
    machine.buttons[i].each {|j| result[j] += value}
  end
  return result == machine.joltage_requirements
end

total = 0
raise ArgumentError, "No machine #{run_machine}" if run_machine and run_machine > machines.count
machines_to_run = run_machine ? machines.each_with_index.drop(run_machine).take(1) : machines.each_with_index
machines_to_run.each do |machine, index|
  matrix = machine.joltage_requirements.each_with_index.map do |_, i|
    machine.buttons.map { |button| button.include?(i) ? 1 : 0 }
  end
  puts_matrix_and_result(matrix, machine.joltage_requirements) if visualize
  reduced_matrix, reduced_result = gaussian_triangle(matrix, machine.joltage_requirements)
  puts '-' * (matrix[0].size * 2 + 3) if visualize
  puts_matrix_and_result(reduced_matrix, reduced_result) if visualize
  solution = resolve_matrix(reduced_matrix, reduced_result)
  raise ResolutionError, "[#{index}] No solution found" if solution.nil?
  raise ResolutionError, "[#{index}] Incorrect solution" if verify and !verify_solution(solution, machine)
  puts solution.inspect if visualize
  puts '=' * (matrix[0].size * 2 + 3) if visualize
  total += solution.sum
end

puts total

