#lang info

(define name "rosetta")
(define collection 'multi)
(define version "0.1")
(define pkg-desc "The C and Scheme languages, implemented in Racket: a reference interpreter for Scheme and a reference compiler for a C subset, written to teach how languages work")
(define pkg-authors '(turlamai))
(define license 'MIT)

;; Tests ship inside this package (rosetta-test/), so rackunit is a runtime
;; dep: `raco setup --check-pkg-deps` classifies rosetta-test requires as
;; run-mode (same discipline as lemma and jose).
(define deps '(["base" #:version "9.0"] "rackunit-lib"))
(define build-deps '("racket-doc" "scribble-lib"))
