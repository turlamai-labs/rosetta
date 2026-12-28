#lang racket/base

;; A small Scheme evaluator. It is deliberately explicit: environments are
;; immutable hashes, closures are structs, and every special form is a case
;; in one function. The reader is Racket's `read`, because s-expression
;; syntax is not what this module teaches.

(require racket/contract)

(provide
 (contract-out
  [env? (-> any/c boolean?)]
  [closure? (-> any/c boolean?)]
  [make-env (-> env?)]
  [env-lookup (-> env? symbol? any)]
  [scheme-eval (-> any/c env? any)]
  [scheme-run (-> string? (listof any/c))]
  [exn:fail:rosetta-scheme? (-> any/c boolean?)]))

(struct exn:fail:rosetta-scheme exn:fail () #:transparent)

;; The env field is mutable only to tie the knot for named let.
(struct closure (params body [env #:mutable]) #:transparent)
(struct env (bindings) #:transparent)

(define (make-env) (env (hash)))

;; -- primitives -------------------------------------------------------------

(define primitives
  (hasheq '+ + '- - '* *
          '= = '< < '> > '<= <= '>= >=
          'car car 'cdr cdr 'cons cons
          'null? null? 'pair? pair? 'list? list? 'not not
          'eq? eq? 'equal? equal? 'list list))

(define (env-lookup e sym)
  (cond
    [(hash-has-key? (env-bindings e) sym) (hash-ref (env-bindings e) sym)]
    [(hash-has-key? primitives sym) (hash-ref primitives sym)]
    [else (raise (exn:fail:rosetta-scheme
                  (format "unbound variable: ~a" sym)
                  (current-continuation-marks)))]))

(define (env-extend e syms vals)
  (env (for/fold ([b (env-bindings e)]) ([s (in-list syms)] [v (in-list vals)])
         (hash-set b s v))))

;; -- evaluator ---------------------------------------------------------------

;; Iterative in the tail position so loops written with tail calls do not
;; consume stack.
(define (scheme-eval expr e)
  (let loop ([expr expr] [e e])
    (cond
      [(symbol? expr) (env-lookup e expr)]
      [(pair? expr)
       (define head (car expr))
       (case head
         [(quote) (check-arity 'quote expr 1) (cadr expr)]
         [(if)
          (check-arity-range 'if expr 2 3)
          (if (truthy? (loop (cadr expr) e))
              (loop (caddr expr) e)
              (if (>= (length expr) 4) (loop (cadddr expr) e) (void)))]
         [(lambda)
          (check-arity-min 'lambda expr 2)
          (closure (check-formals (cadr expr)) (cddr expr) e)]
         [(begin)
          (if (null? (cdr expr))
              (void)
              (let inner ([forms (cdr expr)])
                (if (null? (cdr forms))
                    (loop (car forms) e)
                    (begin (loop (car forms) e) (inner (cdr forms))))))]
         [(let)
          (cond
            [(and (pair? (cdr expr)) (symbol? (cadr expr)))
             ;; named let: bind the name to a closure that can see itself
             (define name (cadr expr))
             (define bindings (caddr expr))
             (define vars (map check-binding-symbol bindings))
             (define inits (map (lambda (b) (loop (cadr b) e)) bindings))
             (define f (closure vars (cdddr expr) #f))
             (define rec-env (env (hash-set (env-bindings e) name f)))
             (set-closure-env! f rec-env)
             (apply-proc f inits loop rec-env)]
            [else
             (check-arity-min 'let expr 2)
             (define bindings (cadr expr))
             (loop (cons 'begin (cddr expr))
                   (env-extend e (map check-binding-symbol bindings)
                               (map (lambda (b) (loop (cadr b) e)) bindings)))])]
         [(and)
          (let inner ([forms (cdr expr)])
            (cond [(null? forms) #t]
                  [(null? (cdr forms)) (loop (car forms) e)]
                  [else (if (truthy? (loop (car forms) e)) (inner (cdr forms)) #f)]))]
         [(or)
          (let inner ([forms (cdr expr)])
            (cond [(null? forms) #f]
                  [(null? (cdr forms)) (loop (car forms) e)]
                  [else (let ([v (loop (car forms) e)]) (if (truthy? v) v (inner (cdr forms))))]))]
         [else (apply-proc (loop head e) (map (lambda (a) (loop a e)) (cdr expr)) loop e)])]
      [else expr])))

(define (truthy? v) (not (eq? v #f)))

(define (apply-proc f args loop e)
  (cond
    [(procedure? f) (apply f args)]
    [(closure? f)
     (loop (cons 'begin (closure-body f))
           (env-extend (closure-env f) (closure-params f) args))]
    [else (raise (exn:fail:rosetta-scheme
                  (format "not a procedure: ~a" f)
                  (current-continuation-marks)))]))

;; -- helpers ------------------------------------------------------------------

(define (check-arity who expr n)
  (unless (= (length expr) (add1 n))
    (raise (exn:fail:rosetta-scheme
            (format "~a expects ~a argument(s)" who n) (current-continuation-marks)))))

(define (check-arity-range who expr lo hi)
  (unless (<= (add1 lo) (length expr) (add1 hi))
    (raise (exn:fail:rosetta-scheme
            (format "~a expects ~a to ~a argument(s)" who lo hi) (current-continuation-marks)))))

(define (check-arity-min who expr n)
  (unless (>= (length expr) (add1 n))
    (raise (exn:fail:rosetta-scheme
            (format "~a expects at least ~a argument(s)" who n) (current-continuation-marks)))))

(define (check-formals formals)
  (unless (and (list? formals) (andmap symbol? formals))
    (raise (exn:fail:rosetta-scheme
            "lambda formals must be a list of symbols" (current-continuation-marks))))
  formals)

;; A let binding is (symbol expression); return the symbol after checking it.
(define (check-binding-symbol b)
  (unless (and (pair? b) (symbol? (car b)) (pair? (cdr b)) (null? (cddr b)))
    (raise (exn:fail:rosetta-scheme
            "let bindings must be (symbol expression) forms" (current-continuation-marks))))
  (car b))

;; -- top level -----------------------------------------------------------------

;; Each top-level form is evaluated for effect; `define` is not a special form
;; here, so programs return values and the driver collects them.
(define (scheme-run src)
  (define e (make-env))
  (define in (open-input-string src))
  (for/list ([form (in-port read in)]) (scheme-eval form e)))
