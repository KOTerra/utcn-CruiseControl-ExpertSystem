(ag_percept
    (percept_pobj ev)
    (percept_pname isa)
    (percept_pval event)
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
    (percept_pval 65)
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
    (percept_pval rain)
)

(ag_percept
    (percept_pobj weather1)
    (percept_pname intensity)
    (percept_pval light)
)

(ag_percept
    (percept_pobj weather1)
    (percept_pname visibility)
    (percept_pval 180)
)

(ag_percept
    (percept_pobj road1)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj road1)
    (percept_pname isa)
    (percept_pval road)
)

(ag_percept
    (percept_pobj road1)
    (percept_pname surface)
    (percept_pval wet)
)

(ag_percept
    (percept_pobj road1)
    (percept_pname slope_type)
    (percept_pval downhill)
)

(ag_percept
    (percept_pobj road1)
    (percept_pname slope_percent)
    (percept_pval 6)
)

(ag_percept
    (percept_pobj sign2)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj sign2)
    (percept_pname isa)
    (percept_pval traffic_sign)
)

(ag_percept
    (percept_pobj sign2)
    (percept_pname has_type)
    (percept_pval steep_descent)
)

(ag_percept
    (percept_pobj sign2)
    (percept_pname rel_pos)
    (percept_pval front)
)

(ag_percept
    (percept_pobj sign2)
    (percept_pname rel_dist)
    (percept_pval 50)
)

; between this frame and the next, only the distance to the steep descent sign decreases for 1 frame.
