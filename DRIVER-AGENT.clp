;
; Default assumption rule
;
(defrule AGENT::initCycle-cruise-speed
    (declare (salience 89))
    (time (value ?))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>initCycle-cruise-speed true by default" crlf))
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true)))
)

;
; Scene 01 rules: National road speed limit & highway transition
;
(defrule AGENT::national_road_speed_limit_block
    (time (value ?t))
    (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?gps) (bel_pname isa) (bel_pval gps))
    (ag_bel (bel_type moment) (bel_pobj ?gps) (bel_pname road_type) (bel_pval national_road))
    (ag_bel (bel_type moment) (bel_pobj ?gps) (bel_pname speed_limit) (bel_pval ?lim))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname requested_speed) (bel_pval ?req))
    (test (> ?req ?lim))
=>
    (printout t "         [RULE] National road speed limit (" ?lim " km/h) would be exceeded by " ?req " km/h; keeping current cruise speed." crlf)
)

(defrule AGENT::highway_speed_limit_increase_allowed
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?gps) (bel_pname isa) (bel_pval gps))
    (ag_bel (bel_type moment) (bel_pobj ?gps) (bel_pname road_type) (bel_pval highway))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname isa) (bel_pval traffic_sign))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname has_type) (bel_pval speed_limit))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname value) (bel_pval ?lim))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname requested_speed) (bel_pval ?req))
    (test (> ?req ?spd))
    (test (<= ?req ?lim))
=>
    (printout t "         [RULE] Highway detected via GPS with speed limit sign (" ?lim " km/h) ahead; changing speed from " ?spd " to " ?req " km/h." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

;
; Scene 02 rules: Roundabouts
;
(defrule AGENT::roundabout_approach
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname has_type) (bel_pval roundabout))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (test (<= ?dist 100))
    (test (> ?spd 30))
=>
    (printout t "         [RULE] Roundabout ahead at " ?dist " m (speed " ?spd " km/h); reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::roundabout_yield_vehicle
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname has_type) (bel_pval roundabout))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname rel_dist) (bel_pval ?rb_dist))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval roundabout_left))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?v_dist))
    (test (<= ?rb_dist 30))
    (test (<= ?v_dist 40))
=>
    (printout t "         [RULE] Vehicle inside roundabout at " ?v_dist " m; yielding." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::inside_roundabout
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname has_type) (bel_pval roundabout))
    (ag_bel (bel_type moment) (bel_pobj ?rb) (bel_pname rel_pos) (bel_pval current))
=>
    (printout t "         [RULE] Inside roundabout; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

;
; Scene 03 rules: Rain, slippery roads, and inclined roads
;
(defrule AGENT::heavy_rain
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?w) (bel_pname isa) (bel_pval weather))
    (ag_bel (bel_type moment) (bel_pobj ?w) (bel_pname has_type) (bel_pval rain))
    (ag_bel (bel_type moment) (bel_pobj ?w) (bel_pname intensity) (bel_pval heavy))
=>
    (printout t "         [RULE] Heavy rain detected; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::slippery_road
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname isa) (bel_pval road))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname surface) (bel_pval slippery))
=>
    (printout t "         [RULE] Slippery road surface detected; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::wet_inclined_road
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname isa) (bel_pval road))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname surface) (bel_pval wet))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname slope_type) (bel_pval uphill|downhill))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname slope_percent) (bel_pval ?grade))
    (test (>= ?grade 4))
=>
    (printout t "         [RULE] Wet inclined road (" ?grade "% grade); disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::steep_inclined_road
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname isa) (bel_pval road))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname slope_type) (bel_pval uphill|downhill))
    (ag_bel (bel_type moment) (bel_pobj ?r) (bel_pname slope_percent) (bel_pval ?grade))
    (test (>= ?grade 6))
=>
    (printout t "         [RULE] Steep inclined road (" ?grade "% grade); disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)
