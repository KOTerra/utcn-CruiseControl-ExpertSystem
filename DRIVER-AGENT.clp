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

;
; Scene 04 rules: Lead traffic, braking, cut-in, and emergency vehicles
;
(defrule AGENT::slower_lead_vehicle
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?ego_spd))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname speed) (bel_pval ?v_spd))
    (test (<= ?dist 80))
    (test (< ?v_spd ?ego_spd))
=>
    (printout t "         [RULE] Slower lead vehicle ahead at " ?dist " m (" ?v_spd " km/h vs " ?ego_spd " km/h); reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::unsafe_following_distance
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?ego_spd))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname speed) (bel_pval ?v_spd))
    (test (< ?dist (* ?ego_spd 0.5)))
=>
    (printout t "         [RULE] Unsafe following distance (" ?dist " m at " ?ego_spd " km/h) to lead vehicle; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::lead_vehicle_braking
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname brake_lights) (bel_pval on))
    (test (<= ?dist 100))
=>
    (printout t "         [RULE] Lead vehicle braking at " ?dist " m ahead; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::vehicle_cut_in
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_pos) (bel_pval front_left|front_right))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname lane_change) (bel_pval into_ego_lane))
    (test (<= ?dist 50))
=>
    (printout t "         [RULE] Adjacent vehicle cutting into ego lane at " ?dist " m; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::emergency_vehicle_approaching
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname isa) (bel_pval vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname has_type) (bel_pval ambulance|police))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname emergency_signals) (bel_pval on))
    (ag_bel (bel_type moment) (bel_pobj ?veh) (bel_pname rel_dist) (bel_pval ?dist))
    (test (<= ?dist 150))
=>
    (printout t "         [RULE] Emergency vehicle with active signals at " ?dist " m; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

;
; Scene 05 rules: Urban traffic, traffic lights, pedestrians, intersections, and school/residential zone (fluent)
;
(defrule AGENT::enter_reduced_speed_zone
    (declare (salience 50))
    (time (value ?t))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname isa) (bel_pval traffic_sign))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname has_type) (bel_pval school_zone_start|residential_zone_start))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_dist) (bel_pval ?dist))
    (test (<= ?dist 30))
    (not (ag_bel (bel_type fluent) (bel_pname reduced-speed-zone) (bel_pval 30)))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>enter_reduced_speed_zone fluent activated (30 km/h)" crlf))
    (assert (ag_bel (bel_type fluent) (bel_pname reduced-speed-zone) (bel_pval 30)))
)

(defrule AGENT::exit_reduced_speed_zone
    (declare (salience 50))
    (time (value ?t))
    ?zf <- (ag_bel (bel_type fluent) (bel_pname reduced-speed-zone) (bel_pval ?zlim))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname isa) (bel_pval traffic_sign))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname has_type) (bel_pval school_zone_end|residential_zone_end))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_pos) (bel_pval back|current))
=>
    (if (eq ?*ag-in-debug* TRUE) then (printout t "    <D>exit_reduced_speed_zone fluent retracted" crlf))
    (retract ?zf)
)

(defrule AGENT::reduced_speed_zone_exceeded
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type fluent) (bel_pname reduced-speed-zone) (bel_pval ?zlim))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (test (> ?spd ?zlim))
=>
    (printout t "         [RULE] Inside reduced-speed zone (" ?zlim " km/h limit) at " ?spd " km/h; reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::traffic_light_stop
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?tl) (bel_pname isa) (bel_pval traffic_light))
    (ag_bel (bel_type moment) (bel_pobj ?tl) (bel_pname state) (bel_pval ?st&red|yellow))
    (ag_bel (bel_type moment) (bel_pobj ?tl) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?tl) (bel_pname rel_dist) (bel_pval ?dist))
    (test (<= ?dist 80))
=>
    (printout t "         [RULE] Traffic light is " ?st " at " ?dist " m ahead; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::pedestrian_at_crosswalk
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?cw) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?cw) (bel_pname has_type) (bel_pval crosswalk))
    (ag_bel (bel_type moment) (bel_pobj ?cw) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?cw) (bel_pname rel_dist) (bel_pval ?cw_dist))
    (ag_bel (bel_type moment) (bel_pobj ?ped) (bel_pname isa) (bel_pval pedestrian))
    (ag_bel (bel_type moment) (bel_pobj ?ped) (bel_pname state) (bel_pval crossing|waiting))
    (ag_bel (bel_type moment) (bel_pobj ?ped) (bel_pname rel_pos) (bel_pval front|front_left|front_right))
    (ag_bel (bel_type moment) (bel_pobj ?ped) (bel_pname rel_dist) (bel_pval ?p_dist))
    (test (<= ?cw_dist 60))
    (test (<= ?p_dist 65))
=>
    (printout t "         [RULE] Pedestrian detected at crosswalk (" ?cw_dist " m ahead); disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::stop_or_yield_sign_approach
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname isa) (bel_pval traffic_sign))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname has_type) (bel_pval ?st&stop|yield))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_dist) (bel_pval ?dist))
    (test (<= ?dist 50))
=>
    (printout t "         [RULE] Traffic sign (" ?st ") ahead at " ?dist " m; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::uncontrolled_intersection_approach
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?inter) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?inter) (bel_pname has_type) (bel_pval intersection))
    (ag_bel (bel_type moment) (bel_pobj ?inter) (bel_pname controlled) (bel_pval false))
    (ag_bel (bel_type moment) (bel_pobj ?inter) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?inter) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (test (<= ?dist 60))
    (test (> ?spd 30))
=>
    (printout t "         [RULE] Uncontrolled intersection ahead at " ?dist " m (speed " ?spd " km/h); reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

;
; Scene 06 rules: Dense fog, sharp curves, railway level crossing, and descending speed limits
;
(defrule AGENT::dense_fog_low_visibility
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?w) (bel_pname isa) (bel_pval weather))
    (ag_bel (bel_type moment) (bel_pobj ?w) (bel_pname has_type) (bel_pval fog))
    (ag_bel (bel_type moment) (bel_pobj ?w) (bel_pname visibility) (bel_pval ?vis))
    (test (<= ?vis 100))
=>
    (printout t "         [RULE] Dense fog detected (visibility " ?vis " m); disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::sharp_curve_ahead
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?c) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?c) (bel_pname has_type) (bel_pval sharp_curve))
    (ag_bel (bel_type moment) (bel_pobj ?c) (bel_pname rel_pos) (bel_pval front|current))
    (ag_bel (bel_type moment) (bel_pobj ?c) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (test (<= ?dist 120))
    (test (> ?spd 50))
=>
    (printout t "         [RULE] Sharp curve at " ?dist " m (speed " ?spd " km/h); reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::railway_crossing_barrier
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname has_type) (bel_pval railway_crossing))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname barrier) (bel_pval ?b&closing|closed))
    (test (<= ?dist 150))
=>
    (printout t "         [RULE] Railway level crossing barrier is " ?b " at " ?dist " m ahead; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::railway_crossing_red_signal
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname has_type) (bel_pval railway_crossing))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname signal) (bel_pval red))
    (test (<= ?dist 150))
=>
    (printout t "         [RULE] Railway level crossing red warning signal at " ?dist " m ahead; disabling constant cruise speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::railway_crossing_approach_speed
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname isa) (bel_pval road_elem))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname has_type) (bel_pval railway_crossing))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?rc) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (test (<= ?dist 80))
    (test (> ?spd 40))
=>
    (printout t "         [RULE] Approaching railway level crossing at " ?dist " m (speed " ?spd " km/h); reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)

(defrule AGENT::descending_speed_limit_sign
    (time (value ?t))
    ?f <- (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval true))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname isa) (bel_pval traffic_sign))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname has_type) (bel_pval speed_limit))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_pos) (bel_pval front))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname rel_dist) (bel_pval ?dist))
    (ag_bel (bel_type moment) (bel_pobj ?sign) (bel_pname value) (bel_pval ?lim))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname isa) (bel_pval ego_vehicle))
    (ag_bel (bel_type moment) (bel_pobj ?ego) (bel_pname speed) (bel_pval ?spd))
    (test (<= ?dist 100))
    (test (> ?spd ?lim))
=>
    (printout t "         [RULE] Descending speed limit sign (" ?lim " km/h) ahead at " ?dist " m (ego " ?spd " km/h); reducing speed." crlf)
    (retract ?f)
    (assert (ag_bel (bel_type moment) (bel_pname maintain-cruise-speed) (bel_pval false)))
)
