# Roadmap

Milestones are ordered; each one ships code, tests, manual text and a
CHANGELOG entry.

## Scheme

| Milestone | Content |
|---|---|
| S0 (done) | Lexer-free reader (`read`), immutable environments, closures, `quote`, `if`, `lambda`, `begin`, `let`, named `let`, `and`, `or`, primitives, constant-stack tail calls |
| S1 | `define` and `letrec`, `cond`, strings, vectors, `set!` with a clearly marked mutable pair of environment |
| S2 | A separate expander: macros as first-class, `syntax-rules` subset, hygiene explained in the manual |
| S3 | Continuations by reification (CPS interpreter) and a comparison chapter with the direct interpreter |
| S4 | A bytecode compiler and VM for the Scheme subset, with a chapter on how the direct interpreter and the VM relate |

## C

| Milestone | Content |
|---|---|
| C0 (done) | Lexer: identifiers, keywords, integer and float literals, strings and character literals with escapes, comments, longest-match punctuation, positions |
| C1 | Recursive-descent parser to a typed AST for declarations, functions, statements and expressions |
| C2 | Type checker: integer promotions, usual arithmetic conversions, pointer arithmetic, arrays and function types |
| C3 | Code generation to a small IR and then to Racket, so Rosetta C programs run on the Racket VM |
| C4 | A comparison chapter: how the same program is lowered by a real compiler, with the rosetta IR as the reference point |

## Cross-cutting

- Every pass carries an invariant stated in the manual and checked by tests.
- Error messages carry positions from lexer through type checker.
- The manual teaches by walking one program through every pass.
