(0...10).each do |i|
  x1 = 10 - i
  y1 = 0
  x2 = 0
  y2 = 10-i

  #sp = make_point(x1, y1, 0)
  #ep = make_point(x2, y2, 0)
  #model_space.AddLine(sp, ep)
  puts "Línea #{i + 1}: (#{x1}, #{y1}, 0) → (#{x2}, #{y2}, 0)"
end