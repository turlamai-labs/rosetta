# Security policy

**English** · [简体中文](SECURITY.zh-CN.md)

Rosetta is a teaching implementation of two languages. Its Scheme
interpreter evaluates whatever it is given and its C front end parses
whatever it is given. Neither is meant to run untrusted input, and
neither provides a sandbox.

## Reporting a vulnerability

Open a private security advisory at
<https://github.com/turlamai-labs/rosetta/security/advisories/new>. Include
the input, the pass and the Racket version.

## Scope

Reports are welcome for: crashes on malformed input in any pass (a pass
must raise a positioned error, never escape with a host exception), and
resource exhaustion on small inputs. Out of scope: anything that requires
running untrusted programs, which Rosetta is not designed for.
