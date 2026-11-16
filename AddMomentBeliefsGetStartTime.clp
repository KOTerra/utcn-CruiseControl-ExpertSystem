(defrule AGENT::time_start "measure cycle start time"
    (declare (salience 96))
    (time (value ?t))
=>
    (assert (tstart (time)))
)

(defrule AGENT::percepts_into_beliefs "copy each percept into a moment belief"
    (declare (salience 93))
    (time (value ?t))
    (ag_percept (percept_pobj ?pobj) (percept_pname ?pname) (percept_pval ?pval))
=>
    (if (eq ?*ag-percepts-in-debug* TRUE) then (printout t ?pobj "  " ?pname "  " ?pval crlf))
    (assert (ag_bel (bel_type moment) (bel_pobj ?pobj) (bel_pname ?pname) (bel_pval ?pval)))
)
