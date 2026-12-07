input = ARGV[0]

if RubyVM::DEFAULT_PARAMS[:thread_vm_stack_size] < 50000000
  puts "If the script fails because of Stack Level too deep, run the following command first:"
  puts "\t export RUBY_THREAD_VM_STACK_SIZE=50000000"
end

class Append
  attr_reader :value

  def initialize(value)
    @value = value
  end

  def run(number)
    return number*10 + @value
  end
end


class Multiply
  attr_reader :value

  def initialize(value)
    @value = value
  end

  def run(number)
    return number * @value
  end
end

class Divide
  attr_reader :value

  def initialize(value)
    @value = value
  end

  def run(number)
    return number / value
  end
end

class Replace
  attr_reader :a, :b

  def initialize(a,b)
    @a = a.to_s
    @b = b.to_s
  end

  def run(number)
    return number.to_s.gsub(a,b).to_i 
  end
end

class Octal
  def run(number)
    return number.to_s(8).to_i
  end
end

class Backspace
  def run(number)
    return number / 10
  end
end

buttons = File.read(input).split(/\s/).map do |button|
  button = button.delete_prefix('[').delete_suffix(']')
  if button.start_with?('*')
    next Multiply.new(button.delete('*').to_i)
  elsif button.start_with?('/')
    next Divide.new(button.delete('/').to_i)
  elsif button == 'oct'
    next Octal.new
  elsif button == 'bksp'
    next Backspace.new
  elsif button.include?('->')
    a,b = button.split('->').map(&:to_i)
    next Replace.new(a,b)
  else
    next Append.new(button.to_i)
  end
end

def rexplore(value, buttons, visited = [])
  return [] if visited.include?(value)
  visited.append(value)

  buttons.each do |button|
    pushed = button.run(value)
    next if pushed > 9999

    rexplore(pushed, buttons, visited)
  end

  return visited
end

puts rexplore(0,buttons).uniq.sum
