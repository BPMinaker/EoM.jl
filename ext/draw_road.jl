function EoM.draw_road!(system::mbd_system, road_l::Function=zero, road_r::Function=zero, l::Number=100)

    dist = 0:l/1000:l
    n = length(dist)-1

    vert = stack(v for i in dist for v in ([i, 1.0, road_l(i)], [i, -1.0, road_r(i)]))

    nn = 2 * collect(1:1:n)
    faces = [nn .- 2 nn .- 1 nn .+ 1 nn -ones(Int, n)]'

    colors = [isodd(floor(i/10)) ? 0.25 : 0.75 for _ in 1:3, i in 1:n]
 
    system.bodys_name["ground"].x3d = x3d_ifs(;vert, faces, col=colors)
end
