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
    (percept_pval 110)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname isa)
    (percept_pval vehicle)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname has_type)
    (percept_pval truck)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname rel_pos)
    (percept_pval front)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname rel_dist)
    (percept_pval 130)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname speed)
    (percept_pval 90)
)

(ag_percept
    (percept_pobj veh1)
    (percept_pname brake_lights)
    (percept_pval off)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname partof)
    (percept_pval ev)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname isa)
    (percept_pval vehicle)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname has_type)
    (percept_pval car)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname rel_pos)
    (percept_pval front_left)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname rel_dist)
    (percept_pval 35)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname speed)
    (percept_pval 125)
)

(ag_percept
    (percept_pobj veh2)
    (percept_pname lane_change)
    (percept_pval none)
)

; between this frame and the next, only the distance to the slower truck decreases for 1 frame.
