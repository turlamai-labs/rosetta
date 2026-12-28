#lang scribble/manual
@(require scribble/manual (for-label racket/base
                                      rosetta/c/lexer
                                      rosetta/scheme/interp))

@title{Rosetta}
@author{Ji Ren}

Rosetta implements two languages in Racket: a subset of C and a subset of
Scheme. Each front end is small enough to read in one sitting and explicit
enough to teach how a real language front end is built. Nothing is generated;
every pass is a Racket function you can step through.

@table-of-contents[]

@section{C}

@defmodule[rosetta/c/lexer]

The C subset is tokenized with @racket[tokenize]. There is no preprocessor:
the input is the translation unit after preprocessing, so no directives and
no macros.

@defproc[(tokenize [src string?]) (listof token?)]{
Produces the token list for @racket[src], ending with an @racket['eof]
token. Comments are dropped. Lexical errors raise
@racket[exn:fail:rosetta] with the 1-based line and column.

@racketblock[
(tokenize "int main(void) { return 0; }")
]}

@defstruct*[token ([kind symbol?] [text string?] [line exact-positive-integer?] [column exact-positive-integer?])]{
@racket[kind] is one of @racket['ident], @racket['keyword], @racket['int],
@racket['float], @racket['string], @racket['char], @racket['punct] or
@racket['eof]. @racket[text] keeps the original spelling.

@history[#:changed "1.0" "Initial release"]}

@section{Scheme}

@defmodule[rosetta/scheme/interp]

The Scheme evaluator is a direct interpreter over immutable environments.
It reads s-expressions with Racket's @racket[read] and evaluates
@racket[quote], @racket[if], @racket[lambda], @racket[begin], @racket[let]
(including named @racket[let]), @racket[and] and @racket[or]. Tail calls run
in constant stack.

@defproc[(scheme-eval [expr any/c] [env env?]) any/c]{
Evaluates @racket[expr] in @racket[env].

@racketblock[
(scheme-eval '(+ 1 2) (make-env))
]}

@defproc[(scheme-run [src string?]) (listof any/c)]{
Reads every top-level form from @racket[src] and returns their values in
order.

@racketblock[
(scheme-run "(let loop ((i 0) (acc 0))
                 (if (= i 10) acc (loop (+ i 1) (+ acc i))))")
]}

@defproc[(make-env) env?]{
An empty environment. Primitives (@racket[+], @racket[-], @racket[*],
@racket[=], @racket[<], @racket[car], @racket[cdr], @racket[cons],
@racket[null?], ...) are looked up before @racket[env] and cannot be
shadowed at the top level of a program run by @racket[scheme-run].
}

@defstruct*[closure ([params (listof symbol?)] [body pair?] [env env?])]{
A lambda value. @racket[body] is the list of body forms.
}
