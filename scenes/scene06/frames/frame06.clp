(ag_percept
    (percept_pobj ev)
    (percept_pname isa)
    (percept_pval event)
)

(ag_percept
    (percept_pobj gps1)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj gps1)
    (percept_pname isa)
    (percept_pval gps)
)

(ag_percept
    (percept_pobj gps1)
    (percept_pname road_type)
    (percept_pval national_road)
)

(ag_percept
    (percept_pobj gps1)
    (percept_pname speed_limit)
    (percept_pval 90)
)

(ag_percept
    (percept_pobj ego)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj ego)
    (percept_pname isa)
    (percept_pval ego_vehicle)
)

(ag_percept
    (percept_pobj ego)
    (percept_pname speed)
    (percept_pval 85)
)

(ag_percept
    (percept_pobj weather1)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj weather1)
    (percept_pname isa)
    (percept_pval weather)
)

(ag_percept
    (percept_pobj weather1)
    (percept_pname has_type)
    (percept_pval clear)
)

(ag_percept
    (percept_pobj weather1)
    (percept_pname visibility)
    (percept_pval 450)
)

(ag_percept
    (percept_pobj curve1)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj curve1)
    (percept_pname isa)
    (percept_pval road_elem)
)

(ag_percept
    (percept_pobj curve1)
    (percept_pname has_type)
    (percept_pval sharp_curve)
)

(ag_percept
    (percept_pobj curve1)
    (percept_pname rel_pos)
    (percept_pval front)
)

(ag_percept
    (percept_pobj curve1)
    (percept_pname rel_dist)
    (percept_pval 180)
)

; between this frame and the next, only the distance to the sharp curve decreases for 1 frame.
