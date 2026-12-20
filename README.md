<p align="center">
  <img src="scaml_logo.jpeg" alt="SCaml logo" width="400">
</p>

# SCaml

**SCaml** (Simple Caml) is a functional language with a lightweight,
Rust-inspired syntax that compiles to OCaml.

```
fn length l {
    fold_left (^acc e -> 1 + acc) 0 l
}

fn main () {
    let l = [1; 2; 3];
    println l;
    println (length l);
}
```

SCaml is parsed directly into OCaml's own AST, then type-checked and compiled
with the OCaml toolchain: `SCaml → OCaml → native binary`.

## Versions

`main` is the development branch: it may contain changes not yet released,
listed under *Unreleased* in the [changelog](CHANGELOG.md). For the latest
stable version, check out its tag before installing:

```bash
git checkout v0.2.0
```

## Requirements

- OCaml 5.5
- dune, Menhir, ocamlfind
- stb_image and stb_image_write, only for `stdlib/image.scaml` (and its
  test)

## Usage

Install the `scamlc` compiler once, from the repository root:

```bash
dune build
dune install
```

This copies `scamlc` into your opam switch's `bin/` directory, so you can then
compile and run a program from any directory on your machine:

```bash
scamlc hello.scaml
./hello.exe
```

The standard library is embedded in the binary, so `scamlc` does not need the
repository to be present. It does need your opam switch to be active in the
shell (`eval $(opam env)`, usually added to your shell config by `opam init`):
that is what puts `scamlc` on your `PATH`, and `scamlc` calls
`ocamlfind ocamlopt` from the same switch to build the executable.

The installed `scamlc` is a copy: after changing the compiler, re-run
`dune build && dune install` from the repository root. During
development you can also skip the install with
`dune exec scamlc -- examples/hello.scaml`.

The executable is named after the source (`hello.exe`); `-o` names it
otherwise: `scamlc hello.scaml -o hello`. Use `--keep` (`-k`) to keep the
generated OCaml source and intermediate files.
Only the parts of the stdlib the program uses are type-checked; use
`--check-stdlib` to type-check all of it (e.g. after editing the stdlib).

### OCaml libraries

A program can use any OCaml library installed with opam: name its findlib
package with `-package` (repeatable, or `a,b`), as for `ocamlfind`, and call
its modules by their full name.

```bash
opam install yojson
scamlc data.scaml -package yojson
```

```rust
fn main () {
  let j = Yojson.Safe.from_string "{\"n\": 3}";
  println (Yojson.Safe.to_string j)
}
```

A file can also name its packages itself, with `#package "yojson"`: a
`#use` of it is then enough, without `-package`. That's how
[`stdlib/image.scaml`](stdlib/image.scaml) reads and writes images
(`read_image path`, `to_image path img`, an `(int, int, int) array array`
of RGB pixels) with stb_image, after `opam install stb_image
stb_image_write`.

`ocamlfind list` lists the packages installed. Only what SCaml can write is
usable: functions (labelled and optional arguments included), their types,
records, variants and exceptions. Polymorphic variants (`` `Foo ``),
objects, functor application (`Map.Make`), `let*` and PPX are not.

## Tests

```bash
dune test
```

compiles and runs every program in [`tests/run/`](tests/run/), compiles
every program in [`tests/errors/`](tests/errors/) (each must fail), and
compares the result with [`tests/tests.expected`](tests/tests.expected).
When a change of output is intended, accept it with `dune promote`.

## Editor support

A VS Code extension (syntax highlighting, file icon) is available in
[`editors/vscode`](editors/vscode).

## License

[MIT](LICENSE) © 2026 wer. SCaml uses OCaml's `compiler-libs` (LGPL 2.1 with
linking exception); `reference/ast_helper.ml` remains under OCaml's license.
