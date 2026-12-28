#lang racket/base

;; Evaluator tests: special forms, closures, tail calls and errors.

(require rackunit
         "../rosetta/scheme/interp.rkt")

(define (run src) (scheme-run src))

(check-equal? (run "(+ 1 2)") '(3))
(check-equal? (run "(* 2 (+ 3 4))") '(14))
(check-equal? (run "(if (< 1 2) (quote yes) (quote no))") '(yes))
(check-equal? (run "(let ((x 2) (y 3)) (* x y))") '(6))
(check-equal? (run "((lambda (x) (* x x)) 7)") '(49))
(check-equal? (run "(car (cons 1 (quote ())))") '(1))
(check-equal? (run "(and 1 2 3)") '(3))
(check-equal? (run "(or #f 5)") '(5))
(check-equal? (run "(begin 1 2 3)") '(3))
(check-equal? (run "'sym") '(sym))

;; A tail call does not grow the stack: 100000 iterations must finish.
(check-equal?
 (run "(let loop ((i 0) (acc 0))
        (if (= i 100000) acc (loop (+ i 1) (+ acc 1))))")
 '(100000))

;; Lexical scope: the inner x shadows the outer one.
(check-equal? (run "(let ((x 1)) (let ((x 2)) x))") '(2))
;; Closures capture the environment, not the value.
(check-equal? (run "(let ((inc 0))
                     (let ((add (lambda (n) (+ inc n))))
                       (let ((inc 10)) (add 5))))")
              '(5))

;; Errors
(define (scheme-error src)
  (with-handlers ([exn:fail:rosetta-scheme? (lambda (e) (exn-message e))])
    (run src)
    'no-error))
(check-equal? (scheme-error "(nope 1)") "unbound variable: nope")
(check-equal? (scheme-error "(1 2)") "not a procedure: 1")
(check-equal? (scheme-error "(if)") "if expects 2 to 3 argument(s)")
