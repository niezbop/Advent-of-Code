input = ARGV[0]

nodes = Hash.new() {|h,k| h[k] = Set.new}

File.readlines(input).map(&:strip).each do |line|
  node, connections = line.split('-')
  node = node.to_i
  connections.split(',').map(&:to_i).each do |other|
    nodes[other].add(node)
    nodes[node].add(other)
  end
end

# Remove least connected nodes until there is only one left
center,_ = loop do
  raise StandardError, "Oh oh... No more nodes!" if nodes.empty?
  groups = nodes.group_by {|_n,c| c.count}
  
  if groups.size == 1
    _, candidates = groups.first
    raise StandardError, "Hmmm... Not sure what to do there" if candidates.size > 1

    break candidates.first
  end

  leafiest_group = groups.keys.sort.first
  # puts "Removing all nodes with only #{leafiest_group} connections"
  groups[leafiest_group].each do |node, connected|
    # puts "Deleting node##{node}"
    connected.each {|other| nodes[other].delete(node)}
    nodes.delete(node)
  end
end

puts center
