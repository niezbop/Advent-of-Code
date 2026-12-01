input = ARGV[0]

counter = Hash.new {|h,k| h[k] = 0}

File.readlines(input).map(&:strip).reject(&:empty?).map(&:to_i).each do |value|
  counter[value] += 1
end

puts counter.sort_by(&:last).reverse[0..2].reduce(1) {|acc, (k, _v)| acc = acc * k }
