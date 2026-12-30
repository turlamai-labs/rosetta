# Rosetta maintainer agent contract

## Positioning

Rosetta implements C and Scheme in Racket so a reader learns how each
language works from one small, explicit implementation. Every pass is a
function over plain data with a contract and a test for its invariant.
Nothing is generated and nothing exists for compatibility alone
(`docs/HISTORY.md`).

It depends only on `base` and `rackunit`. It is a companion to Anvil,
not a dependency of it.

## Source map

- `rosetta/scheme/interp.rkt`: direct interpreter, immutable environments, named let, constant-stack tail calls
- `rosetta/c/lexer.rkt`: C23-subset lexer with positions and errors
- `rosetta-doc/scribblings/rosetta.scrbl`: the manual; every public function has rationale, invariant and an executed example
- `rosetta-test/`: rackunit tests; one file per pass
- `scripts/fmt-check.rkt`: formatting gate used by CI
- `docs/`: roadmap, ADRs, HISTORY (what was left out and why)

## Required validation

```
raco test -p rosetta
raco setup --doc-index --check-pkg-deps --pkgs rosetta
racket scripts/fmt-check.rkt
```

CI runs these on Linux and Windows with Racket 9.0 and 9.3 and renders the
manual to a real HTML file.

## Rules every pass follows

- Immutable data in, immutable data out. The only mutation allowed is the
  knot for named `let`, and it is commented where it happens.
- Every error carries the source position; the manual shows the message.
- A change to a public function updates its contract, manual section and
  tests in the same change.
- Code comments are in English and restate the invariant next to the loop
  or branch that maintains it.

## Handoff standard

Leave the repository understandable without chat history: a completed
change ships code, tests, manual text and a CHANGELOG entry under
`Unreleased`. Record the Racket versions and platforms actually exercised.

## Documentation languages

Public entry points are English by default. Maintain a complete Chinese
README with reciprocal links; preserve commands, API names and semantics.
The manual is the single normative reference.
