;
;-------Delete prior percepts------------
;
(defrule PERCEPT-MANAGER::hk-ag_percepts
    (tic)
    ?fp <- (ag_percept (percept_pname ?pn) (percept_pval ?pv))
=>
    (if (eq ?*sim-in-debug* TRUE) then (printout t "    <D>hk-ag_percepts retract " ?pn " " ?pv crlf))
    (retract ?fp)
)

;
;-------Advance to next time cycle and load current frame percepts------------
;
(defrule PERCEPT-MANAGER::advance-time-percepts
    (declare (salience -95))
    ?tc <- (tic)
    ?tp <- (time (value ?t))
=>
    (if (eq ?*sim-in-debug* TRUE) then (printout t "<D>PERCEPT-MANAGER: advance-time-percepts (+ retract tic)" crlf))
    (bind ?nt (+ 1 ?t))
    (printout t "   PERCEPT-MANAGER: time = " ?nt crlf)
    (retract ?tp)
    (assert (time (value ?nt)))
    (retract ?tc)
    (bind ?frameIdx (if (< ?nt 10) then (str-cat "0" ?nt) else ?nt))
    (load-facts (str-cat ?*framesDir* "frame" ?frameIdx ".clp"))
)
