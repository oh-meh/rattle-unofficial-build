# Rattle, an unofficial build

Prebuilt x86-64 Linux binaries of the [Rattle](https://github.com/anthropics/rattle)
compiler and its standard library, for machines too small to build them.

**This is not an Anthropic release.** Anthropic did not make, check or endorse these
files. Upstream publishes source only, and describes Rattle as a research preview that is
not maintained. Its warning applies here in full:

> Rattle is not security audited, so it should not be used for deployment or verification
> of untrusted or malicious code.

Use a build of your own if you can. Upstream's bootstrap takes four to six hours on 12
cores with 32 GiB of memory, which is the only reason this repository exists.

## What is in a release

| Path | Contents |
|---|---|
| `bin/rattle` | The compiler, as upstream's `bootstrap.sh` leaves it in `build/rattle`. Statically linked. |
| `lib/` | The compiled crates of the standard library: core, os, access, heap, global, alloc and std. |
| `notices/` | The licenses and notices of everything the executable links, collected by upstream's `bootstrap/notices.sh`. |
| `LICENSE` | The Apache License 2.0, under which Rattle is released. |

The source is upstream's, unchanged, at the commit in the release's name. It needs an
x86-64 processor with AVX2.

## Release 3237c14-1

| | |
|---|---|
| Source | `anthropics/rattle` at `3237c1496bb7566637d2bacf51c67d8c984d4e56` |
| Archive | `rattle-3237c14-x86_64-linux.tar.gz` |
| SHA-256 of the archive | `4d1c2af7b9edb14b70ed5a2db8db6e2b75b8c9723425e0686201b0b14277f7ad` |
| SHA-256 of `bin/rattle` | `f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0` |
| Built on | Ubuntu 24.04.5, GCC 13.3.0, Rust nightly-2026-08-15, Bazel 9.3.1 |

## What is and is not checked

- The bootstrap rebuilds the compiler with itself four times and requires the last two
  builds to match byte for byte. This build passed that check.
- No proof was checked. Upstream builds the compiler without checking proofs, and the
  library here was built from the `code` output group alone. No theorem covers the
  compiler or anything it produces from these files.
- Whether a second run of the recipe on another machine gives the same bytes has not been
  tested. The checksum of `bin/rattle` above is there so that anyone who runs the recipe
  can compare.

## The recipe

The scripts in `recipe/` are the commands that made the release, in order:

1. `1-bootstrap.sh` clones upstream at the commit and runs its `bootstrap.sh`.
2. `2-library.sh` compiles the standard library with the new compiler through upstream's
   Bazel rules.
3. `3-package.sh` collects the notices and writes the archive and its checksum.

One step departs from upstream. `bootstrap/notices.sh` looks up each crate on crates.io by
exact version, and `serde_core` 1.0.229, which upstream's lock file pins, has been yanked
since. `3-package.sh` runs a copy of that script with a fallback to the manifest Cargo
already unpacked, and deletes the copy. The compiler and the library are built from an
unmodified checkout.

## Using it

```sh
curl -fsSLO https://github.com/oh-meh/rattle-unofficial-build/releases/download/3237c14-1/rattle-3237c14-x86_64-linux.tar.gz
echo "4d1c2af7b9edb14b70ed5a2db8db6e2b75b8c9723425e0686201b0b14277f7ad  rattle-3237c14-x86_64-linux.tar.gz" | sha256sum -c -
tar -xzf rattle-3237c14-x86_64-linux.tar.gz    # makes ./rattle
```

A program that uses the standard library names each prebuilt crate by its interface:

```sh
L=$PWD/rattle/lib
rattle/bin/rattle build --unproved --crate-name hello --output hello \
  --library-crates core,os,access,heap,global,alloc,std \
  core=$L/core.rti os=$L/os.rti access=$L/access.rti heap=$L/heap.rti \
  global=$L/global.rti alloc=$L/alloc.rti std=$L/std.rti \
  hello=hello.rt,core,std
```

`--unproved` skips every proof, and Rattle makes no guarantees for such a build. Checking
proofs needs upstream's Bazel setup and the logic libraries, which are not in the archive.
`-O3` reserves about 9 GiB of address space, in blocks of up to 1.9 GiB, though it
touches little of it; a machine with less memory than the largest block refuses it
unless the kernel is set to overcommit.

## License

Rattle is under the Apache License 2.0; see `LICENSE` and, in each release, `notices/`.
The scripts in `recipe/` are under the same license.
