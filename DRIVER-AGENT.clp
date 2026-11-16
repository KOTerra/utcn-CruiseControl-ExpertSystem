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
