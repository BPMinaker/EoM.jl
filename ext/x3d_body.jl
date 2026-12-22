function x3d_body!(syst::mbd_system)

    ## GPL here
    # This function builds an x3d model

    f1(_) = x3d_pnt([0, 0, 0], rad=0.03, col=[0.5, 0, 0])
    f2(_) = x3d_pnt([0, 0, 0], rad=0.02, col=[0.5, 0, 0])
    f3(_) = x3d_pnt([0, 0, 0], rad=0.015, col=[0.5, 0, 0])
    f4(_) = x3d_pnt([0, 0, 0], cubes=true, rad=[0.8, 0.3, 0.4], col=[0, 0, 0.5], tran=0.3)
    f5(_) = x3d_cyl([[0, -0.1, 0] [0, 0.1, 0]], rad=0.05, col=rand(3, 1))

    function ground(i::EoM.body)
        if i.x3d == ""
            s = x3d_cyl([[0, 0, 0] [0, 0, -0.01]], rad=3, col=[0, 0.4, 0], tran=0.5) * 
                x3d_pnt([0, 0, 0], cubes=true, rad=[3, 1.5, 0.01], col=[0.25, 0.25, 0.25], tran=0.5)
        else
            s = i.x3d
        end
        s
    end

    function wheel(i::EoM.body)
        lcn = i.location
        rr = abs(lcn[3])
        rr == 0 && (rr = 0.3)
        x3d_cyl([[0, rr / 4, 0] [0, -rr / 4, 0]], rad=rr, col=[0.05, 0.05, 0.05], tran=0.4, shin=1.0) *
        x3d_cyl([[0, rr / 3.9, 0] [0, -rr / 3.9, 0]], rad=0.8 * rr, col=[0.25, 0.25, 0.25], tran=0.8)
    end


    # Helper to build a tubular path with smooth spherical joints at every bend
    function make_tube(pts; rad=0.025, col=[0.15, 0.15, 0.15])
        tubes = x3d_cyl(pts, rad=rad, col=col)
        joints = x3d_pnt(pts, rad=[rad, rad, rad], col=col)
        tubes * joints
    end


    function chassis(_)
        s = ""

        # 1. Lower Body Tub & Hood
        body_verts = [
            -1.50 -0.45 -0.15;  1.50 -0.35 -0.15;  1.50  0.35 -0.15; -1.50  0.45 -0.15; # Skid plate / floor
            -1.55 -0.62  0.40;  0.65 -0.62  0.38;  0.65  0.62  0.38; -1.55  0.62  0.40; # Cabin & rear bed beltline
            1.55 -0.42  0.28;  1.55  0.42  0.28                                       # Front hood nose
        ]'

        # 1D vector of 0-based vertex indices (each face terminated by -1)
        body_faces = [
            0, 1, 2, 3, -1, # Bottom skid plate (quad)
            0, 1, 5, 4, -1, # Right cabin & rear side panel (quad)
            1, 8, 5,    -1, # Right front fender panel (triangle)
            3, 2, 6, 7, -1, # Left cabin & rear side panel (quad)
            2, 9, 6,    -1, # Left front fender panel (triangle)
            5, 8, 9, 6, -1, # Hood top (quad)
            4, 5, 6, 7, -1, # Cabin floor / cargo bed top (quad)
            3, 0, 4, 7, -1, # Rear tailgate (quad)
            1, 2, 9, 8, -1  # Front grill (quad)
        ]

        # Added tran=0.35 for semi-transparent body panels
        s *= x3d_ifs(vert=body_verts, faces=body_faces, col=[0.85, 0.25, 0.05], tran=0.35)

        # 2. Tubular Roll Cage 
        cage_col = [0.18, 0.18, 0.20]
        
        for side in (-1.0, 1.0)
            y_belt = side * 0.58
            y_roof = side * 0.48
            y_rear = side * 0.52

            main_rail = [
                0.62  y_belt  0.38; # Base of A-pillar (cowl)
                0.18  y_roof  1.22; # Top of A-pillar
                -0.78  y_roof  1.22; # Top of B-pillar
                -0.88  y_belt  0.40; # Base of B-pillar
                -0.78  y_roof  1.22; # Back to top of B-pillar
                -1.48  y_rear  0.40  # Rear bed down-tube
            ]'
            s *= make_tube(main_rail, rad=0.024, col=cage_col)

            # Door intrusion bar
            door_bar = [
                0.55  y_belt  0.38;
                0.35  y_belt  0.58;
                -0.75  y_belt  0.58;
                -0.88  y_belt  0.40
            ]'
            s *= make_tube(door_bar, rad=0.018, col=cage_col)
        end

        # Transverse Cross-Bars & Roof V-Brace 
        front_header = [ 0.18 -0.48  1.22;  0.18  0.48  1.22]'
        rear_header  = [-0.78 -0.48  1.22; -0.78  0.48  1.22]'
        harness_bar  = [-0.84 -0.54  0.82; -0.84  0.54  0.82]'
        roof_v_brace = [ 0.18 -0.48  1.22; -0.78  0.48  1.22]'
        roof_x_brace = [ -0.78  -0.48  1.22; 0.18 0.48  1.22]'
        front_bumper = [ 1.55 -0.38  0.05;  1.68 -0.25  0.12;  1.68  0.25  0.12;  1.55  0.38  0.05]'

        for bar in (front_header, rear_header, harness_bar, roof_v_brace, roof_x_brace, front_bumper)
            s *= make_tube(bar, rad=0.020, col=cage_col)
        end

        s
    end

    function extern(i::EoM.body)
        name_lc = lowercase(i.name)
        result = replace(name_lc, "external_" => "")
        s = read(result*".xml", String)
        s
    end

    tag_actions = Dict(
        "ground"  => ground,
        "wheel"   => wheel,
        "upright" => f1,
        "strut"   => f1,
        "arm"     => f1,
        "crank"   => f2,
        "rod"     => f3,
        "bar"     => f3,
        "chassis" => chassis,
        "rack"    => f5,
        "external"=> extern
    )

    for i in syst.bodys
        name_lc = lowercase(i.name)
        x3d = x3d_pnt([0, 0, 0], cubes=true, rad=[0.045, 0.045, 0.045], col=[0.5, 0, 0], tran=0.3)
        for tag in eachindex(tag_actions)
            if occursin(tag, name_lc)
                x3d = tag_actions[tag](i)
                break
            end
        end
        i.x3d *= x3d
    end
end  ## Leave
