# Changelog

SCaml follows [semantic versioning](https://semver.org/). Until 1.0, the
syntax and the standard library may still change between minor versions.

## Unreleased

### Language

- `Linear.var`, `Math.var`: the definition of a given `#use`d file, when
  two define the same name (the unqualified one is still the last).

- A hint on a `fold_left` or `fold_right` starting from an int whose
  function returns something else (`0` for `0.`).

- A clearer error for one element where a list or an array is expected
  (`l @ x`), with a hint; the compiler's own type variable names
  (`'x___elem0__...`) are shown as `'a`.

- `&&` and `||` are the methods of a trait, `boolean`, and can be
  overloaded like any operator (`impl boolean of formula, formula`). On
  bools they are still OCaml's, which only evaluate their right side if
  needed; an overload evaluates both.
- `not` is the method of a trait, `negation`, so a type of the program can
  define it (`impl negation of formula`).
- Formats: `f"{} == {}"` is a function of one argument per `{}`, giving
  the string with each shown by `showable` whatever its type: `println
  (f"{} == {}" 1 2)`, `1 |> f"x = {}" |> println`, `map (f"[{}]") l`,
  applied in part like any function. `{{`, `}}` for a brace. `showable`
  gets `sprint` (what `print` prints, as a string: a default, from the
  output captured).
- Default methods in a trait: a method given a body there (`fn println x {
  print x; scaml_print_newline () }`, after its `fn println of a -> unit`)
  is put in each impl that doesn't define its own, and overridden by one
  that does. `showable`'s `println` is one: an impl now only needs
  `print`. Operators too (`op != a b { not (a == b) }`).
- A default `showable` for a type declared without one, written by the
  compiler (as Rust's `#[derive(Debug)]`): `println (Node (Leaf, "a",
  Leaf))` prints `Node (Leaf, "a", Leaf)`, a record `{ x = 1; y = 2 }`,
  strings and chars quoted, a function `<fun>`. An `impl showable` of the
  program's own takes precedence. A type may contain itself directly, or
  within a list, an array, an option, a ref or a tuple (`Rose of int, rose
  list`); one with a field that can't be printed, or containing itself
  through another type (a `Hashtbl.t`, a type of the program), gets none.
- `if c then e` without `else`, as in OCaml, when `e` is a `unit`: `if x >
  0 then println "positive";`. In `if a then if b then x else y`, the
  `else` goes with the nearest `if`.
- Labelled parameters, OCaml's `~x`: `fn sub ~x ~y { x - y }`, called
  `sub ~x=10 ~y=1` (or `sub y=1 x=10`), in any order; `sub ~x ~y` passes
  the variables `x` and `y` under their names. `~x=..` also calls OCaml's
  functions with labels: `Random.int_in_range ~min=2 ~max=10`.
- References: `let r = ref 0;`, `r = 1` changes it, `*r` is its value
  (OCaml's `r := 1` and `!r`). `*` is the value where an expression starts
  or after an operator (`*r + 1`, `2 * *r`), a product anywhere else, as
  for `-`: an argument takes parentheses, `println (*r)`. Also `*t[i]`,
  `*n.next` and `n.next = e` on a field holding a reference. Between
  braces, `{ x = 1 }` is a record when `x` is a field of a declared record,
  else it sets the reference `x`. A reference prints as `ref 3` (`print`,
  `println`, `to_string`), and converts as what it holds (`to_int`,
  `to_float`, `to_char`). Impls can be written for `ref` like for
  `option`.
- `r += v`, `-=`, `*=`, `/=`, `%=`, `**=`, `@=` on a reference: `r = *r +
  v`, with any type's `+` (`s += "!"`, `l @= [x]`). Operators of the core
  library, with the lowest priority of all (`r += a + b`).
- `#time` before a `let` (in a function or at the top level) or an
  expression statement prints how long computing it took, on stderr:
  `#time let r = fold_left .. (0..100000);` prints `time for computing r :
  3.863 ms`. Wall clock, through `unix`, now linked into the executables.
  The memory is compacted before the clock starts (not counted), so that
  successive `#time` compare fairly.
- `#trace` before a `fn` (top-level or local): each call prints its
  arguments on stdout, `fact called with n = 3`, recursive calls included.
  Every variable the parameters bind is shown (a tuple's components, an
  optional or labelled argument's value), a string quoted
  (`name = "Ada"`).
- `main` can take the command line: `fn main argc argv { .. }`, as in C
  (`argv` a `string array` starting with the program's name, `argc` its
  length), `fn main argv { .. }`, or `fn main(argc, argv) { .. }` in the
  imperative style. `fn main () { .. }` is still the usual form.

### Standard library

- `a[i] += v` on an array works with any `arithm` of its elements (`float
  += float`, `float += int`): its `+` was OCaml's, ints only.
- `a[i] -= v`, `*=`, `/=`, `%=`, `**=`, `@=` on an array.
- `to_matrix` also takes a list (a column) or a list of lists.
- `copy`, the method of a trait, `copiable`: on an array (one level), a
  list, and a matrix (its rows too).
- `map_inplace` and `mapi_inplace` on a matrix.
- Names for the rows and columns of a matrix, printed with it:
  `name_rows f m`, `name_cols f m`. A matrix record has two more fields,
  `row_names` and `col_names`.
- `m[r]` on a matrix with a range: the matrix of those rows, as `a[r]` for
  an array (`m[1..3]`, `m[(4..=0) - 2]`); `m[r]?` gives `None` out of it.
- Blocks of a matrix: `m[0..2, 1..3]` (rows 0, 1, columns 1, 2) is a
  matrix, `m[0..n, j]` column `j` as an n x 1 one, and `m[0..2, j] = v`
  sets those cells, as for an `a array array`. (`m[0..2][1..3]` slices the
  rows twice, as for arrays.)
- `println m` for a matrix of any element `print` can show (tuples,
  records...), not only those with a `to_string`.
- Images in `stdlib/image.scaml` (with stb_image: `opam install stb_image
  stb_image_write`): `read_image path` reads a JPEG, PNG, BMP, GIF, TGA...
  as an `(int, int, int) array array` (`img[y][x]` is `(r, g, b)`, each
  in 0..255), `to_image path img` writes one as PNG, BMP or TGA, by the
  extension. A path may start with `~/`, as in the shell.
- Priority queue in `stdlib/qs.scaml`: `make_pqueue cmp` (a binary heap,
  `cmp` like `compare`: negative comes out first; `(^a b -> compare b a)`
  for the largest first), `pqueue_of_list cmp l`, `x :< pq`, `pop`, `top`,
  `is_empty`, `len`, `pqueue_to_list` (in the order they come out),
  printed as `PQueue [ 1; 2; 4 ]`.
- `fold_right` on a `Queue` or a `Stack` builds one list instead of two
  (no more `List.rev`): twice as fast (0.55 s → 0.25 s over 10⁷ elements).
- `stdlib/graph.scaml` (`#use "stdlib/graph.scaml"`): graphs with
  vertices of any type, built by `graph`, `graph_of_edges`,
  `graph_of_adjacency`, `graph_of_matrix` or `graph_of_grid`. `bfs`, `dfs`,
  `shortest_path`, `distances`, `bellman_ford`, `all_distances`,
  `topological_sort`, `has_cycle`, `connected_components`,
  `strongly_connected_components`, `bipartition`, `spanning_tree`,
  `max_flow`, `matching`; `bfs_from`, `dfs_from`, `dijkstra_from` and
  `astar_from` search a graph given only by its neighbours function.
- `stdlib/union_find.scaml`: `make_union_find`, `join`, `find_root`,
  `same_set`, `set_size`, `set_count`, `sets`.
- `stdlib/sat.scaml` (`#use "stdlib/sat.scaml"`): boolean
  satisfiability, formulas written with `atom "a"`, `&&`, `||`, `not`
  (and `implies`, `iff`, `xor`, `conj`, `disj`, `at_most_one`,
  `exactly_one`). `sat f` gives `Sat [ ("a", true); .. ]` or `Unsat`,
  `tautology`, `equivalent`; `to_cnf` (Tseitin) and `sat_cnf` (CDCL) work
  on DIMACS-style clauses, with `count_unsatisfied` and `holds` to judge an
  assignment.
- `stdlib/linear.scaml` (`#use "stdlib/linear.scaml"`): linear
  expressions and equations, written as in maths with `var "x"`, `+`, `-`,
  `*` and `/` by a number, and the comparisons for relations (an impl of
  `comparable`): `2 * x + y == 4`, `x + 1 > 0`, `x - 10 < 2`, `<=`, `>=`,
  `!=`, a `relation` printed as written. An inductive type (`linexpr`)
  with its normal form, printed as `3 * x + y - 3`; `eval`, `variables`,
  `coeff`, `satisfies` (for any relation); and `solve` (equations only, Gauss-Jordan,
  partial pivoting): `Unique [ ("x", 1.); ("y", 2.) ]`, `NoSolution`, or
  `Infinite [ ("x", -y + 1); ("y", y) ]`, every variable as an expression
  of the free ones, `pick [("y", 3.)]` giving one of its solutions. `solve_for ["x"] eqs`
  gives some variables only, as values or in terms of the variables the
  equations leave free: `Solved [ ("x", -y + 1) ]`, or `Unsolvable`.
  Linear programming: `minimize`, `maximize` an expression under
  relations (`==`, `<=`, `>=`), `feasible` for values satisfying them;
  `~integers=["b"]` for integer variables (branch and bound), which also
  allow `<` and `>` (and so the big-M encoding of an `if`). The simplex in
  two phases, Bland's rule; every variable free unless constrained:
  `Optimal (12., [ ("x", 4.); ("y", 0.) ])`, `Infeasible`, `Unbounded`.
- `stdlib/qs.scaml` (`#use "stdlib/qs.scaml"`): queues (`Queue.t`) and
  stacks (`Stack.t`), `make_queue ()`, `make_stack ()`, `init_queue n f`,
  `init_stack n f`. `x :< q` pushes at the back of a queue, `x :> s` on a
  stack (its front, the top): traits `pushable_back` and
  `pushable_front` of the core library. `pop`,
  `top` and `is_empty` (trait `qsable`) work on both, `len`, and `iter`,
  `iteri`, `fold_left`, `fold_right`, `map`, `mapi`, `map2` and `println`
  over the elements, in the order they come out: front to back for a
  queue, top to bottom for a stack (`println q` prints `Queue [ 1; 2; 3 ]`,
  `println s` prints `Stack [ 3; 2; 1 ]`). `map` and its variants build a
  new queue or stack of the same orientation.
- `stdlib/dequeue.scaml` (`#use "stdlib/dequeue.scaml"`): double-ended
  queues, a doubly linked list (`a node`, `a dequeue`). `make_dequeue ()`,
  `x :> d` and `x :< d` push at the front and at the back in constant
  time, `update f d` changes every value in place. `len`, and `iter`,
  `iteri`, `fold_left`, `forall`, `exists` and `println` front to back;
  `fold_right` back to front along the `prev` links, without building a
  list (`println d` prints `Dequeue [ 1; 2; 3 ]`).
- `stdlib/hashset.scaml` (`#use "stdlib/hashset.scaml"`): hash sets, a
  type of their own (`a hashset`, over a hash table of `()`).
  `make_hashset n`, `hashset_of_list l`, `x :< s` to add (trait
  `pushable_back`), `contains`, `discard`, `clear_set`, `elements`, `len`,
  `union` (also `s1 @ s2`), `inter`, `diff`, `subset`; `iter`,
  `fold_left`, `forall`, `exists` and `println` over the elements
  (`{ 1; 2; 3 }`).
- `iterable` for `string`, over its chars: `iter (^c -> ..) s`, `iteri`.
- Arithmetic on options, `Some 2 * Some 3` is `Some 6`: an operation with
  a `None` gives the other operand (`Some 1 - None` is `Some 1`), so that
  `None` acts as a missing value.
- `x ** 2` on an int is a single multiplication.
- Bitwise operators on ints, trait `bitwise`: `a &! b` (and), `a |! b`
  (or), `a ^! b` (xor), `a <! n` and `a >! n` (shifts, the second keeps
  the sign), with the priorities of OCaml's `land`/`lor`/`lxor` (like `*`)
  and `lsl`/`asr` (like `**`); and `bnot a`, the complement (trait
  `bitnegatable`). See [Functions and operators](docs/01_functions.md).
- `[]?` in the `indexable` trait, for arrays and strings, with an index or
  a range (`a[3]?` is `None` out of bounds, `a[-1]?` and `a[1..9]?` too,
  instead of raising) and hash maps (`h["zz"]?` is
  `None` for a missing key, via `Hashtbl.find_opt`; `h["zz"]` still raises
  `Not_found`).

### Language

- `op []?`, an indexing operator that reads like `[]` but is written
  `a[i]?`, so a type can answer a lookup differently, with an `option`
  instead of an exception. It takes 2 arguments, and the `?` must be glued
  to the `]` (`f h[k] ?x=1` still passes an optional argument). With
  several indices each one is looked up in turn, the first to fail giving
  `None` (`m[-1, -1]?`). See [Functions and operators](docs/01_functions.md).
- A constructor of an OCaml module can be written qualified, in an
  expression or a pattern: `match x { | Str.Text s -> .. | Str.Delim s -> .. }`
  (a qualified name is a constructor when its last segment is capitalized).
- `Str` is linked into the executables (and found without the OCaml 5
  "auto include" alert), so `Str.regexp`, `Str.full_split`...
  can be used.
- `^` can be part of an operator (`^!`), still starting a lambda on its own
  (`^x -> ..`).

### Compiler

- `-package <pkg>` (repeatable, or `a,b`): an OCaml library installed with
  opam, as for `ocamlfind`; its modules are known to the typechecker and it
  is linked in: `scamlc data.scaml -package yojson`, then
  `Yojson.Safe.from_string s`. An unknown module (`Unbound module Yojson`)
  is reported where it's written, with a hint about `-package`.
  `#package "yojson"` in a file does the same, so that a `#use` of it is
  enough.
- `-o <file>` names the executable (`scamlc hello.scaml -o hello`), instead
  of `<source>.exe`.
- Comparisons (`<`, `<=`, `>`, `>=`, `==`, `!=`) are the trait
  `comparable`: native on `int`, `float`, `char`, `string` and `bool`
  (one instruction, not OCaml's polymorphic comparison, an external call),
  the polymorphic one on any other type (`impl comparable of _, _`: tuples,
  lists...). A generic function is copied per type like for `+`, so it
  compares natively too (a `max` over 5·10⁷ ints: 0.53 s → 0.23 s); a sum
  over a range, 4.3 s → 2.6 s for 10⁸ elements. An impl of the program's
  own can give them another result: `x + y == 4` building an equation.
- Ranges are walked by OCaml `for` loops on ints (`iter`, `iteri`,
  `fold_left`, `fold_right`, `forall`, `exists`, slicing an array or a
  string), their bounds computed once: a sum over 10⁸ elements takes
  0.18 s with `fold_left` (2.1 s before), 0.32 s with `for` (2.6 s).
  `fold_right` on a range no longer recurses.
- A function of several parameters is compiled as one OCaml function of
  that many parameters (`fun a b -> ..`), not nested ones (`fun a -> fun b
  -> ..`): since OCaml 5.2, those take one argument at a time, and every
  call allocated a closure. `r += i` in a loop allocates nothing anymore,
  and the sum with `for` over 10⁸ elements takes 0.16 s (0.32 s).

### Editors

- VS Code and Neovim highlight `ref` as a keyword (`ref 0`), and as a type
  after `of` (`impl showable of ref`), and `#time` and `#trace` like `#use`.

### Fixed

- A definition of the program's own named like a trait method (`fn len x
  { x * 2 }`, `let print = ..`, a parameter `map`) was ignored where an
  impl existed for the argument's type: `len 4` called `sizable`'s `len`.
  It now hides the method where OCaml's scope says so, with a warning
  (`trait-override`) pointing at the trait.
- A trait call on a container whose elements stay a type variable (`len`
  on an `'a array` in a generic function called from an impl polymorphic
  in them, like `op :<`) had no impl: the impl is now applied to a locally
  abstract type, when it needs only types from its parameter. And an error
  on such a type names it `'a`, not `'x___elem0____scaml_r1`.
- In an impl on a type with named parameters (`impl iterable of (k, v)
  Hashtbl.t`), a method calling another of its own methods (`fn iter f x {
  iteri (^_ e -> f e) x }`) made the impl unusable ("No impl of `iter`").
- A container of functions (`(int -> int) list`, `(.. -> ..) array`) had
  no impl of anything: a function type couldn't be read for the dispatch.
  `fold_left`, `iter`, `len`... now work on it, and its callback knows its
  element type (the trait calls in it were cloned with unknown types, read
  as `unit`: `No impl of - for int, unit`, reported in another function).
  `println` of one says there's no `print` for it, at the call.
- A lambda calling a trait method, kept in a value (`let l = [ (^x -> x +
  1); (^x -> x * 2) ]`, a ref, an array...), never learnt its parameter's
  type from the value's uses: OCaml generalized the value, and `+` stayed
  unresolved (`Unbound value +`). The value now stays monomorphic, and a
  `fold_left`, `iter`, `map`... on a list or an array whose elements aren't
  known yet relates them to its callback's: `fold_left (^acc f -> f acc) 2
  l` is `6`. The same for a function calling a trait kept in a value
  (`[ inc ]`, `fn inc x { x + 1 }`), and another name for one (`let g =
  inc`, now a function of its own, cloned per use like `inc`: `g 2` and `g
  2.5` both work). When nothing tells the types (a lambda never called),
  the error says so instead of `Unbound value`.
- OCaml's warnings were printed for every typing round, about a program
  not yet resolved (`Warning 20`, "this argument will not be used", on a
  call to a function from a `fold_left` not yet dispatched): only those of
  the final typing now.
- `let d = a - b;` (any arithmetic operator) was compiled to `(fun d ->
  ..) (a - b)`: the rewrite meant for a trait method picked from its
  result's type (`let l = init 1 2`) also took the operators of `arithm`,
  whose result type is free too. Plain `let` again (an older OCaml
  allocated a closure for each of them).
- A generic function passing `for` (or any generic function) a lambda that
  calls its own function argument, `fn g n h { for (0..n) (^i -> h i) }`,
  failed ("Can't tell which impl of `iter`", or `h`'s argument read as
  `unit`): its clone, still generic in `h`, now clones `for` in turn.
- `len` (or any trait method) on a value created by a function call whose
  type nothing fixes, `let q = make_queue (); len q`, failed with "No impl
  of `len` (trait `sizable`) for 'a Stdlib__Queue.t": the type variable
  of a `let` bound to an application, which isn't polymorphic, is now
  defaulted like any other free one.
- A generic function called on a value whose type constructor is known but
  not its parameters (`copy_name s "abc"` with `s` from `make_stack ()`,
  a `_ Stack.t`) failed with "Unbound value `:>`": the trait call in it
  couldn't pick an impl. The function is now specialized for the known
  type constructor, the rest coming from its other arguments.
- A generic function calling another with an argument only known once it
  is itself specialized (`fn parse_tuple l { split_apply_on_char to_int ','
  l[1..2] }`, called on strings) failed with "Can't tell which impl of
  `len` (trait `sizable`) to use": the inner call was specialized too early,
  from what was still unknown, and stayed stuck. It now waits for the
  outer function's own specialization.

## 0.2.0 (2026-10-25)

### Language

- **Breaking**: `fn` without any parameter is no longer a function taking
  `()`, so that functions can be η-reduced as in OCaml (#11): `fn triple {
  mul 3 }` is `fn triple x { mul 3 x }`. Its body must then be a function
  (`fn answer { 6 * 7 }` is an error: a constant is a `let`). A function
  taking nothing says so: `fn hello () { .. }`, and so does `main`, `fn
  main () { .. }` (`fn main { .. }` is an error saying it).
- Floats with an exponent, as in OCaml: `1e-6`, `2.5E3`, `1.e2`.
- `function | p1 -> e1 | p2 -> e2`, OCaml's `function`: matches its one
  argument, `^x -> match x { .. }` without naming it. With η-reduction:
  `fn size { function | Leaf -> 0 | Node (l, _, r) -> size l + 1 + size r
  }`.
- Or-patterns, several patterns for one arm, in `match`, `function` and
  `try`: `match x, y { | None, _ | _, None -> 0 | Some a, Some b -> a + b
  }`, `| 0 | 1 -> "small"`, and inside parentheses, `Some (1 | 2)`. As in
  OCaml, every alternative binds the same variables.
- Impls on nested types: `impl conversionnable_matrix of e array array`,
  `impl showable of int array`, `impl named of (k, string) Hashtbl.t`. A
  call uses the most specific impl that applies (`e array array` over `e
  array` for an `int array array`); two as specific as each other are an
  error. Also inside generic code, as long as the impl doesn't need a
  precise type where it's still unknown.
- An impl can name its type's parameters, to give the trait's types in
  terms of them: `impl iterable of (k, v) Hashtbl.t { type a = (k, v) ..
  }`. Such an impl can use a trait on each parameter (`showable of (k, v)
  Hashtbl.t` printing keys and values): impls of types with several
  parameters failed with "Unbound type constructor X.__elem1__".
- `_` in an overloaded impl's types stands for any type: `impl indexable
  of Hashtbl.t, _ { .. }`, for every key type (tuples included). An impl
  naming the type (`impl indexable of Hashtbl.t, int`) takes precedence.
- Optional arguments, as in OCaml, for `fn` (top-level and local): with a
  default value, `fn foo ?(x=0) y { .. }`, or as an option, `fn foo ?x y
  { .. }`. Passed by name, anywhere among the other arguments (`foo x=1 2`,
  `foo 2 x=1`), or left out (`foo 2`); `?x=` passes the option itself
  (`foo ?x=None 2`).
- Parameters are patterns, in `fn`, `op`, impl methods and lambdas: a tuple
  is destructured, `fn foo (x, y) { .. }`, `^(k, v) -> ..`, also nested
  (`((a, b), c)`), with `_` for an unused one; a record in parentheses,
  `fn norm ({ x; y }) { .. }` (#14). `fn foo (a, b)` used to declare two
  parameters `a` and `b`: write `fn foo a b`.
- Indexing operators with any suffix after `[]`, not only `[]=`: `op []+=
  a i v { .. }` is used as `a[i] += v` (#10). They take 3 arguments, and
  `a[i] <op> v` is an expression (`a[i] = v` too), whose value `v` extends
  as far as it can. A literal negative number (`-1`) can't be a parameter
  anymore (it still can in `match` and `let`).
- A trait method can have its self type only in its result, `fn init of
  int -> a`: `let l = init 3` uses the impl of the type `l` is used as.
- Constants: a `let` outside any function, `let pi = 3.14;`, with any
  pattern (`let (w, h) = (800, 600);`). The name is lowercase.

### Standard library

- `filterable` trait (`filter`) for `array` and `list`.
- `foldable` for `string`, over its chars: `fold_left (^n c -> ..) 0 s`.
- `conversionnable` impls for `string` and `bool`.
- `to_char` in `conversionnable`: the char of a code (`to_char 97` is
  `'a'`), of a one-char string or bytes, `to_char (Some x)`; fails on the
  types without one (`bool`, `list`...).
- `sizable` impl for `string` (`len "abc"`).
- `maxn` and `minn`: maximum and minimum of two values.
- `compare` and `sortable` trait (`sort`) for `array`, `list` and `matrix`
  (each row sorted); `sort` returns a sorted collection and leaves arrays
  unchanged (use `Array.sort` to sort in place).
- Strings and chars are shown quoted inside a structure (list, array,
  option, tuple...), as OCaml literals: `println ["a"; "b"]` prints
  `[ "a"; "b" ]`, `println (Some 'c')` prints `Some 'c'`. On their own
  (`println "a"`), and in an impl's own `print "..."`, they stay unquoted.
- `[]+=` in the `indexable` trait, for arrays (`a[i] += v`) and matrices
  (`m[i] += row` adds `row` to the row `i`).
- `stdlib/math.scaml` (`#use "stdlib/math.scaml"`): the constant `pi`,
  and `relu`, `leaky_relu` (optional `alpha`, `0.01` by default),
  `sigmoid`, `tanh`, `softmax` (on a float array), and `is_close a b`,
  float equality up to rounding errors like Python's `math.isclose`
  (optional `rel_tol` and `abs_tol`, both `1e-9` by default, so that
  `sin pi |> is_close 0.` holds).
- `softmax` and `layer_norm` take an optional `axis`, for a matrix:
  `softmax axis=Row m` on each row, `axis=Col` on each column, the whole
  matrix without it (an array is always taken whole). Through the new
  `axis_mappable` trait (`along axis f x`), for array and matrix.
- `**` on int as well as float, in the core library (trait `powerable`,
  no `#use` needed): `2 ** 10` is `1024`, by squaring; a negative exponent on
  an int is an error. Mixed, an int with a float is a float, as for `+`:
  `2. ** 3` is `8.`. It was OCaml's `**`, on floats only.
- `stdlib/neural_network.scaml`, a first base for neural networks: the
  trait `layer_ops` (`forward`, `backward`, `step` for a gradient descent
  step), the layers `linear in_f out_f` (Xavier initialization) and
  `relu_layer ()`, and `network [..]`, layers applied in order, itself a
  `layer_ops`. Batches are `float matrix`, one example per row.
- Slicing a string with a range (`s[a..b]`, `s[(a..b) + 2]`) takes linear
  time (`String.sub` for a step of 1), instead of building it char by char.
- Binary trees (`btree`) move out of the core library to
  `stdlib/btree.scaml` (`#use "stdlib/btree.scaml"`), with
  `infix_order`, `prefix_order`, `postfix_order` (in linear time), `iter`,
  `iteri` and `println` (drawn as a tree).
- `foldable` for matrices: `sum 0. m`, `fold_left`, `fold_right` over
  every element, row by row.
- Arithmetic between a matrix and a float, as with an int: `m - 1.`,
  `2. * m`.
- `to_matrix` (`stdlib/matrix.scaml`): a vector as a column, an array of
  rows as a matrix (`conversionnable_matrix`, impls on `e array` and `e
  array array`).
- `stdlib/hashmap.scaml` (`#use "stdlib/hashmap.scaml"`): hash maps
  (`Hashtbl.t`), `hashmap_of_list`, `get`, `insert`, `update`, `keys`,
  `entries`..., `hm[k]`, `hm[k] = v`, `hm[k] += v` for any key type,
  `hm1 @ hm2`, `len`, `println hm`, and `iter`, `fold_left`, `forall`...
  over its `(key, value)` bindings.
- `stdlib/dfa.scaml` (`#use "stdlib/dfa.scaml"`): deterministic finite
  automata, with states of any type: `init_dfa q0 finals transitions`,
  `match_pattern`, `next_state`, `is_final`, `println`, and `determinize`
  (subset construction) from nondeterministic transitions, `""` standing
  for an ε-transition (`init_dfa` refuses them).

### Compiler

- `scamlc --version` prints the compiler version.
- Faster compilation (8 to 25 % on the test programs): each round of
  trait resolution only walks again the code that changed, and chains of
  overloaded calls (`t[i][j]`, `h[k] + 1`...) are resolved in one round
  instead of one per call.

### Editors

- VS Code and Neovim: function calls have their own color, told from
  variables by their position (the head of an application, `println x`,
  is a function, its arguments aren't), and so do the standard library's
  functions passed as values; types after `of` are colored as types.
  Parameters of indexing operators (`op []+= a i v`) are no longer taken
  for something else. `function` is highlighted as a keyword.
- Neovim: completion of the standard library's functions (`omnifunc`,
  usable by blink.cmp or nvim-cmp), with the signature of trait methods
  and the parameters of functions, limited to the files the buffer
  `#use`s (see `editors/nvim/README.md`). OCaml's modules too: `Array.`
  offers `make`, `init`, `map`... with their type and documentation, read
  from the compiler's `.mli` files, and a capitalized word offers the
  module names.

### Fixed

- No more "Warning 56 [unreachable-case]" on a `match` over an option
  called with `None` (`add None (Some 2)`): it was about a type internal to
  the compiler, not the program.
- A generic function ending with `function` (`fn aux acc pos { function
  | .. }`) failed once specialized for its caller ("Unbound value `%`"):
  the argument `function` matches didn't get its type.
- A type declared in the program (`type axis { .. }`) can appear in a
  trait's signature: it was taken for one of the trait's own types.
- In an impl, a parameter the trait gives a concrete type (`fn forward of
  float matrix -> a -> float matrix`) has that type in the body: `x + x`,
  `x *. w` on it failed with "Unbound value `+`".
- A generic function folding over a range (`fn f m { fold_left (^acc i ->
  acc + m[i]) 0. (0..3) }`) failed with "Unbound value iteri__mono3".
- `-` (or any operator) on matrices both in an impl and elsewhere failed
  with "Unbound value `-` for (array, array, mono23)".
- Char literals accept any character and OCaml's escapes (`' '`, `'1'`,
  `'\n'`, `'\''`...), not only a letter: `String.split_on_char ' '` failed
  with "Unbound value '" (#6).
- `!=` is now the negation of `==` (structural), not OCaml's physical
  inequality: `"a" != "a"` was `true`.
- A trait method called on a value whose type nothing fixes, in code that
  can never run, no longer fails with "No impl of ...": e.g. `x + v` in
  `match u { Some x -> x + v | None -> .. }` when `u` is an optional
  argument left out (or `None`).
- Types from OCaml modules can be written where a type is expected:
  `impl sizable of Hashtbl.t`, `impl indexable of Hashtbl.t, string`, and
  in a type, with several parameters as in OCaml: `W of (string, int)
  Hashtbl.t` (#15).
- A string or a char inside a structure is quoted by `println` too, not
  only by `print`: inside a generic impl, `println x` on an element showed
  `a` where `print x` showed `"a"`.
- Inside a generic impl, `println` on an array (or a list...) of its own
  element type failed with "Modules do not match".
- A local function calling another generic local function inside a
  trait's callback (`fn h i { map (^e -> g i) l }`, `g` indexing with
  `p[i]`) failed with "Unbound value `[]`".
- The error for a call that doesn't type-check inside a nested function
  showed mangled types (`string] [get_trans : string -> _`).
- A generic impl whose need for its elements' impl is only found late
  (`println x` in a local function, or deep in callbacks) is no longer
  applied too early: `println t` failed with "Modules do not match", e.g.
  on a `btree`.
- The impls of a trait whose name has a `_` (`conversionnable_matrix`)
  were dropped from the standard library as unused: "No impl of
  `to_matrix`".
- No more "unused variable" warning from OCaml for a local function
  whose specialized copies replaced it.

## 0.1.0 (2026-10-12)

First tagged version.

### Language

- Functions (`fn`), user-defined operators (`op`), anonymous functions
  (`^x -> ...`), local functions, recursion.
- Operator precedence as in OCaml (`*` before `+`).
- Records, variants, pattern matching (`match`), tuples.
- Traits (`trait`) and their implementations (`impl ... of ...`), resolved at
  compile time (modular implicits), including impls over two types
  (`impl arithm of int, float`) and over parametric types (`array`, `list`, ...).
- Ranges `a..b` and `a..=b`, with a step (`(0..=10) + 2`), and range
  destructuring in `let` (`let a, b, c = (0..3)`).
- Indexing and slicing of arrays and strings: `a[i]`, `m[i, j]`, `a[1..3]`,
  `a[(0..5) + 2]`.
- Exceptions: `try ... with { | ... }`.
- `#use "file.scaml"` to include another file.

### Standard library

- Traits: `showable` (`print`, `println`), `arithm` (`+ - * / %`),
  `conversionnable` (`to_int`, `to_float`, `to_string`), `iterable`,
  `foldable`, `mappable`, `quantifiable` (`forall`, `exists`), `sizable`
  (`len`), `concetanable` (`@`), `indexable` (`[]`), `negatable`,
  `extremable` (`max`, `min`, `argmax`, `argmin`).
- Implementations for `int`, `float`, `string`, `char`, `bool`, `unit`,
  `array`, `list`, `option`, tuples, ranges and binary trees.
- `stdlib/matrix.scaml`: matrices, `transpose`, `trace`, product `*.`,
  eigenvalues (`eig`).
- `stdlib/complex.scaml`: complex numbers, `eig_complex`.

### Compiler

- `scamlc file.scaml` compiles to a native executable through OCaml;
  `--keep` keeps the generated OCaml, `--verbose` prints it,
  `--check-stdlib` type-checks the whole standard library.
- Type errors reported on the SCaml source, including missing trait impls
  (`` No impl of `[]` (trait `indexable`) for list, int ``).
- Only the part of the standard library a program uses is type-checked, and
  chains of trait calls are resolved in fewer rounds: 11 to 34% faster
  compilation than without these optimizations.
- Test suite: `dune test`.

### Editors

- Syntax highlighting for VS Code and Neovim (`editors/`).

### Fixed

- `string * int` repeated the string one time too many.
