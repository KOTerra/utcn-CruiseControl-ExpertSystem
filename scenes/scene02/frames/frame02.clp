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
    (percept_pval 70)
)

(ag_percept
    (percept_pobj sign1)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj sign1)
    (percept_pname isa)
    (percept_pval traffic_sign)
)

(ag_percept
    (percept_pobj sign1)
    (percept_pname has_type)
    (percept_pval roundabout_ahead)
)

(ag_percept
    (percept_pobj sign1)
    (percept_pname rel_pos)
    (percept_pval front)
)

(ag_percept
    (percept_pobj sign1)
    (percept_pname rel_dist)
    (percept_pval 150)
)

; between this frame and the next, only the distance to the roundabout_ahead sign decreases for 1 frame.
