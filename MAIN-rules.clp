(defrule MAIN::sequence "change current module in sequence"
    ?list <- (sequence ?next $?rest)
=>
    (retract ?list)
    (assert (sequence $?rest ?next))
    (if (eq ?next PERCEPT-MANAGER)
    then (assert (tic))
         (if (eq ?*ag-tic-in-debug* TRUE) then (printout t "    <D> MAIN: add tic" crlf)))
    (if (eq ?*main-in-debug* TRUE) then (printout t "    <D> MAIN: switch to " ?next crlf))
    (focus ?next)
)
