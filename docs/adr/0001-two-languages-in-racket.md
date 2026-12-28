# ADR 0001: Two languages, implemented in Racket, taught side by side

- Status: accepted
- Date: 2026-12-28

## Context

The goal is a repository where a reader learns how C and Scheme work by
reading one implementation of each. Both could be written in C, in
Scheme, or in Racket. A real compiler is a poor first reading: it carries
decades of compatibility, targets and optimisations that hide the core.

## Decision

Both languages are implemented in Racket. Scheme is a direct interpreter
over immutable environments; C is a pipeline of lexer, parser, type
checker and a small code generator. Each pass is a function over plain
data, with a contract and a test that checks its invariant.

The implementations share a discipline, not code: immutable data, one
function per pass, errors that carry source positions, a manual that
walks one program through every pass.

## Consequences

- A reader can run every pass in the REPL and print its input and output.
- Nothing in Rosetta is a prerequisite for anything else. Anvil is a
  companion: it is written in C and explains the kernels Rosetta's C
  front end could parse.
- Rosetta's C does not have to compile a real operating system. The
  subset stops where the lesson would be drowned by compatibility.
- Performance is not a goal. If a pass is too slow to be pleasant, the
  fix is a simpler algorithm, not a different language.

## Alternatives considered

- Writing Scheme in C and C in Scheme. This teaches two styles instead of
  one and doubles the reading load.
- Reusing an existing teaching interpreter. The licence and the
  structure would both constrain the manual.
