# Rattle, an unofficial build

This is an unofficial build of the Rattle compiler and its standard library, made from
https://github.com/anthropics/rattle at commit 3237c1496bb7566637d2bacf51c67d8c984d4e56
with no change to the source. Anthropic did not make, check or endorse it.

Upstream calls Rattle a research preview that is not maintained, and warns: "Rattle is
not security audited, so it should not be used for deployment or verification of
untrusted or malicious code." The compiler itself is not verified, and the library here
was compiled without checking its proofs.

- `bin/rattle` is the result of upstream's `bootstrap.sh`.
- `lib/` has the compiled crates of the standard library: core, os, access, heap, global,
  alloc and std.
- `notices/` has the licenses and notices of everything that the executable links, as
  upstream's `bootstrap/notices.sh` collects them. They go wherever the executable goes.
- `LICENSE` is the Apache License 2.0, under which Rattle is released.

The recipe and the checksums are at https://github.com/oh-meh/rattle-unofficial-build
