;
;----------Module: MAIN-------------
;
(defmodule MAIN
    (export deftemplate tic)
)

(deftemplate MAIN::tic)

(defglobal ?*main-in-debug* = FALSE)
; (defglobal ?*main-in-debug* = TRUE)
(defglobal ?*ag-tic-in-debug* = FALSE)
; (defglobal ?*ag-tic-in-debug* = TRUE)

; (defglobal ?*totalNrRules* = 1462) ; scene01
; (defglobal ?*totalNrRules* = 1501) ; scene02
; (defglobal ?*totalNrRules* = 1369) ; scene03
(defglobal ?*totalNrRules* = 1207) ; scene04
; (defglobal ?*totalNrRules* = 1123) ; scene05
; (defglobal ?*totalNrRules* = 1314) ; scene06

;
;----------Module: PERCEPT-MANAGER-----------
;
(defmodule PERCEPT-MANAGER
    (import MAIN deftemplate tic)
    (export deftemplate time)
    (export deftemplate ag_percept)
)

(defglobal ?*sim-in-debug* = FALSE)
; (defglobal ?*sim-in-debug* = TRUE)
(defglobal ?*percepts-in-debug* = FALSE)
; (defglobal ?*percepts-in-debug* = TRUE)

; (defglobal ?*framesDir* = "./scenes/scene01/frames/")
; (defglobal ?*framesDir* = "./scenes/scene02/frames/")
; (defglobal ?*framesDir* = "./scenes/scene03/frames/")
(defglobal ?*framesDir* = "./scenes/scene04/frames/")
; (defglobal ?*framesDir* = "./scenes/scene05/frames/")
; (defglobal ?*framesDir* = "./scenes/scene06/frames/")

(deftemplate PERCEPT-MANAGER::time (slot value))

(deftemplate PERCEPT-MANAGER::ag_percept
    (slot percept_pname)
    (slot percept_pval)
    (slot percept_pobj))

;
;-------------Module: AGENT-------------
;
(defmodule AGENT
    (import PERCEPT-MANAGER deftemplate time)
    (import PERCEPT-MANAGER deftemplate ag_percept)
)

(defglobal ?*ag-in-debug* = FALSE)
; (defglobal ?*ag-in-debug* = TRUE)
(defglobal ?*ag-percepts-in-debug* = FALSE)
; (defglobal ?*ag-percepts-in-debug* = TRUE)

; (defglobal ?*ag-measure-time* = FALSE)
(defglobal ?*ag-measure-time* = TRUE)

(deftemplate AGENT::ag_bel
    (slot bel_type)
    (slot bel_pname)
    (slot bel_pval)
    (slot bel_pobj)
)
