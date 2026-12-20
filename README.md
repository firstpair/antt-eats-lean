# AnTT Eats Lean

*Formal Verification with AnTT and Lean* by [Alexy Khrabrov](https://chiefscientist.org/). Written with assistance from Codex Astra 6.3.

A café courier gets a return strip and winds up in the park. Build a route printer in Lean 4 and AnTT, prove the wrong specification, find a counterexample and show how to get the rider home. The Dudley Edition adds twenty-two scenes and the original café portrait to the same twelve chapters. [Sources and acknowledgments](book/12.md) are included in both reading copies.

[First Pair](https://firstpair.org/books/antt-eats-lean/) · [Original](https://firstpair.org/read/antt-eats-lean/) · [Dudley](https://firstpair.org/read/antt-eats-lean/dudley/)

## Check the examples

Use [Rattle revision 3237c149](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56) in the sibling directory `../rattle`. Install Lean with Elan and use the repository toolchain pin. With both executables available, run these commands from this directory.

```sh
lean examples/Courier.lean
(cd examples && antt check --no-cache src)
```

The local Colima option assumes the running `rattle-build` container, a Rattle checkout at `/workspace`, its existing checker at `/workspace/rattle/build/cargo/release/antt` and an `antt-core` executable in a release directory beneath `/tmp`. Each run creates its own working directory in the container. The first script checks without cache, builds a separate cache and replays it in both kernels. The second runs the intentionally incomplete and rejected drafts on temporary copies.

```sh
scripts/antt.sh
scripts/lab.sh
```

## Regenerate both editions

Install Python 3, Pandoc, Typst, Poppler and the Avenir Next, Menlo, STIX Two Text and STIX Two Math fonts. The tested build used macOS, Pandoc 3.12.1 and Typst 0.15.1.

```sh
python3 scripts/build.py
python3 scripts/validate.py
```

Edit the chapter files under `book/`. The paired examples come from matching named sections in [Lean](examples/Courier.lean) and [AnTT](examples/src/Lib.antt). Keep their marker comments intact. The builder requires every section to appear in the text. The supplied cover and headboard are in `cover/`. See [FIRSTPAIR.md](FIRSTPAIR.md) for the production builds. The chapter files are templates. For sequential reading use the assembled Markdown or one of the typeset editions.

The portrait is the existing [First Pair café illustration](https://github.com/firstpair/fpilfp/blob/734f0db7/docs/Dudley.md). The PDF template and reading styles adapt the local Rattle Eats Rust edition. No publishing step is included in the build.
