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
    (percept_pval highway)
)

(ag_percept
    (percept_pobj gps1)
    (percept_pname speed_limit)
    (percept_pval 130)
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
    (percept_pval 130)
)

(ag_percept
    (percept_pobj sign4)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj sign4)
    (percept_pname isa)
    (percept_pval traffic_sign)
)

(ag_percept
    (percept_pobj sign4)
    (percept_pname has_type)
    (percept_pval roadworks_ahead)
)

(ag_percept
    (percept_pobj sign4)
    (percept_pname rel_pos)
    (percept_pval front)
)

(ag_percept
    (percept_pobj sign4)
    (percept_pname rel_dist)
    (percept_pval 200)
)

(ag_percept
    (percept_pobj sign5)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj sign5)
    (percept_pname isa)
    (percept_pval traffic_sign)
)

(ag_percept
    (percept_pobj sign5)
    (percept_pname has_type)
    (percept_pval speed_limit)
)

(ag_percept
    (percept_pobj sign5)
    (percept_pname value)
    (percept_pval 100)
)

(ag_percept
    (percept_pobj sign5)
    (percept_pname rel_pos)
    (percept_pval front)
)

(ag_percept
    (percept_pobj sign5)
    (percept_pname rel_dist)
    (percept_pval 140)
)

; between this frame and the next, only the distance to the roadworks_ahead and 100 km/h signs decreases for 2 frames.
