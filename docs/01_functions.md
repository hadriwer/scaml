# Functions and operators

## Defining functions and operators

Functions and operators share the same definition syntax:

```text
fn <name> <args>* { <body> }
op <symbols> <arg1> <arg2> { <body> }                 // a <symbols> b
op [] <arg1> <arg2> { <body> }                        // a[i]
op []? <arg1> <arg2> { <body> }                       // a[i]?
op []<symbols> <arg1> <arg2> <arg3> { <body> }        // a[i] <symbols> v
```

The only difference is how they are called. A function is **prefix** (its
name comes first), while an operator, made of symbols, is **infix** (it goes
between its two arguments). An indexing operator, starting with `[]`, takes
the container and the index, plus the value for one with symbols after the
`[]`: three arguments (see [Indexing operators](#indexing-operators)).
Wrapping an operator in parentheses turns it back into a prefix function:

```rust
fn foo a b { print a; print " << "; println b; }

op << a b { print a; print " << "; println b; }

fn main () {
    foo "a" 1;      // a << 1

    1 << "a";       // 1 << a
    (<<) 1 "a";     // 1 << a
}
```

A few rules:

- The entry point of a program is the `main` function, which takes `()`:
  `fn main () { .. }`.
- A function that takes nothing takes `()`, and says so: `fn hello () {
  .. }`, called as `hello ()`. Without any parameter, a `fn` must be a
  function itself (see [η-reduction](#η-reduction)).
- The last expression of a block is its return value. No `return` keyword
  is needed.
- An operator takes exactly two arguments, except an indexing one with
  symbols after its `[]` (`[]=`, `[]+=`...), which takes exactly three
  (`[]?` takes two).

### Destructuring parameters

A parameter can be a pattern, as in `let` or `match`: a tuple is taken
apart right in the parameter list. This works for functions, operators,
impl methods and anonymous functions:

```rust
type point { x of int; y of int }

fn add (x, y) { x + y }
fn area ((x1, y1), (x2, y2)) { (x2 - x1) * (y2 - y1) }
fn second _ y { y }                     // `_`: a parameter not used
fn norm1 ({ x; y }) { abs x + abs y }   // a record, in parentheses

op <+> (a, b) (c, d) { (a + c, b + d) }

fn main () {
    println (add (1, 2));                       // 3
    println (area ((0, 0), (2, 3)));            // 6
    println (second "ignored" 5);               // 5
    println (norm1 { x = 3; y = 0 - 4 });       // 7
    println ((1, 2) <+> (10, 20));              // (11, 22)
    println (map (^(k, v) -> k * v) [(1, 2); (3, 4)]);  // [ 2; 12 ]
}
```

`fn add (x, y)` takes **one** parameter, a pair, called as `add (1, 2)`.
For two parameters, write `fn add x y`, called as `add 1 2`.

A record needs parentheses around it, `({ x; y })`: a bare `{` after the
parameters starts the function's body.

## Imperative style

The whole language can also be written in a C-like style, with parentheses
around a function's parameters and a call's arguments:

```rust
fn foo(x, y) {
    println("x = " + to_string(x));
    println("y = " + to_string(y));
    println("x + y = " + to_string(x + y));
}

fn hello() { println("hello"); }

fn main() {
    foo(2, 3);                  // x = 2, y = 3, x + y = 5
    hello();                    // hello
}
```

There is no special syntax behind it: `fn foo(x, y)` takes a single
parameter, a pair, destructured (see
[Destructuring parameters](#destructuring-parameters)), and `foo(2, 3)`
passes it the pair `(2, 3)`. Likewise `fn hello()` takes `unit`, and
`hello()` passes it `()`. A single parameter in parentheses, `fn
square(x)`, is just `x`.

So both styles can be mixed, as long as a function is called the way it
is defined. The standard library is written in the functional style, its
functions take their arguments one by one: `map(square, l)` would pass
`map` a pair, write `map square l` or `map(square)(l)` instead.

```rust
fn square(x) { x * x }

fn main() {
    println(square(5));                 // 25
    println(map square [1; 2; 3]);      // [ 1; 4; 9 ]
    println(map(square)([1; 2; 3]));    // [ 1; 4; 9 ]
}
```

## Your first program

```rust
fn main () {
    println "Hello, World!"
}
```

`main` can also take the command line, as in C: `argv`, an array of
strings starting with the program's name, and `argc`, its length.

```rust
fn main argc argv {
    if argc > 1 then println ("Hello, " + argv[1] + "!")
    else println "usage: hello <name>"
}
```

`./hello Ada` prints `Hello, Ada!`. `fn main argv { ... }` takes only the
array, and `fn main(argc, argv) { ... }` works too, in the
[imperative style](#imperative-style).

And your first operator, the sum of absolute values:

```rust
op |+| x y {
    (abs x) + (abs y)
}

fn main () {
    println (-1 |+| -2)     // 3
}
```

An operator's precedence comes from its first character, as in OCaml. `|+|`
starts with `|`, so it binds like a comparison, while an operator starting
with `*` binds like a multiplication.

### Boolean operators

`&&` and `||` are the methods of the trait `boolean`, and the function `not`
that of the trait `negation` (there is no prefix `!`). On bools, the right
side is only evaluated if needed (`i < len t && t[i] > 0`). A type of yours
can give them another meaning, and then both sides are evaluated:

```rust
type formula {
    | V of string
    | And of formula, formula
    | Or of formula, formula
    | Not of formula
}

impl boolean of formula, formula {
    op && a b { And (a, b) }
    op || a b { Or (a, b) }
}

impl negation of formula {
    fn not a { Not a }
}

fn main () {
    println (V "a" && V "b" || V "c");    // Or (And (V "a", V "b"), V "c")
    println (not (V "a"));                // Not (V "a")
}
```

### Bitwise operators

On ints, the standard library has the bitwise operators, written with three
characters (a lone `|`, `^` or `&` are already taken: a pattern's `|`, a
lambda's `^`, the boolean `&&`):

| Operator | Meaning | Priority, as OCaml's |
|---|---|---|
| `a &! b` | and | `land`, like `*` |
| `a \|\|\| b` | or | `lor`, like `*` |
| `a ^! b` | xor | `lxor`, like `*` |
| `a <! n` | shift left | `lsl`, like `**` |
| `a >! n` | shift right, keeping the sign | `asr`, like `**` |
| `bnot a` | complement (a function) | |

```rust
fn main () {
    println (12 &! 10);            // 8
    println (12 |! 10);            // 14
    println (12 ^! 10);            // 6
    println (1 <! 4);              // 16
    println (256 >! 2);            // 64
    println (bnot 5 &! 7);         // 2: (bnot 5) &! 7
    println (1 + 2 &! 3);          // 3: 1 + (2 &! 3)
}
```

They are in the `bitwise` trait, so they can be defined for another type
(`impl bitwise of mytype, mytype { op &! a b { .. } .. }`). A set of small
indices is often best kept as one int, `1 <! i` being the bit `i`, and
`state ^! mask` toggling several at once.

## Conditions

`if c then a else b` is an expression, as in OCaml: both branches have
the same type, and its value is that of the branch taken. The `else` can be
left out when the `then` branch only does something, a `unit`:

```rust
fn show x {
    if x > 0 then println "positive";
    if x == 0 then { print "zero"; println "!" };
    let kind = if x % 2 == 0 then "even" else "odd";
    println kind
}

fn main () {
    show 4;     // positive, even
    show 0;     // zero!, even
}
```

Several statements in a branch take braces. Without them, the branch ends
at the `;`: `if c then println 1; println 2` always prints `2`. In
`if a then if b then x else y`, the `else` goes with the nearest `if`.

## Recursion

A function that calls itself is automatically recursive: there is no `rec`
keyword. Functions can also be nested inside other functions.

The OCaml compiler optimizes **tail-recursive** functions (where the
recursive call is the very last thing done), so they never overflow the
stack:

```rust
// Not tail-recursive: `n * ..` still has to run after the recursive call
fn fact n {
    if n <= 0 then 1 else n * (fact (n - 1))
}

// Tail-recursive, with a nested helper and an accumulator
fn fact n {
    fn aux acc n' {
        if n' <= 0 then acc else aux (n' * acc) (n' - 1)
    }
    aux 1 n
}

// Shortest: a fold over a range (see the next chapter)
fn fact n {
    fold_left (*) 1 (1..=n)
}
```

> [!NOTE]
> These three definitions are alternatives. Keep only one in a program.

## Anonymous functions

An anonymous function (a lambda) is written with `^`, its parameters, then
`->` and its body:

```rust
fn main () {
    let double = ^x -> x * 2;
    println (double 2);                             // 4

    let l = map (^x -> (x * 3 + 1) % 4) [1; 2; 3];
    println l;                                      // [ 0; 3; 2 ]
}
```

Multiple instructions in the lambda expression ? Not a problem add `{` `}` :

```rust
let print_double = ^x -> {
    println x;
    x * 2
};
```

## Functions kept in a value

A function, named or a lambda bound by `let`, is **copied for each type it
is called with**: `+` in it is picked per copy.

```rust
fn inc x { x + 1 }

fn main () {
    let double = ^x -> x * 2;
    println (inc 2, inc 2.5);          // (3, 3.5)
    println (double 2, double 2.5);    // (4, 5.)
}
```

A **value holding functions** (a list, an array, a ref, a tuple...) isn't
copied: it exists once, so it has a single type, which **its first use
fixes**. The lambdas in it learn their parameters' types from there, through
a `fold_left` or an `iter` on it too:

```rust
fn main () {
    let l = [ (^x -> x + 1); (^x -> x * 2) ];
    println (fold_left (^acc f -> f acc) 2 l);    // 6: `x` is an int
    // fold_left (^acc f -> f acc) 2.5 l          // error: `l` holds int functions
}
```

To use such functions with several types, build the value **inside a
function**: each copy of the function (one per type it's called with) builds
its own value, of its own type.

```rust
fn apply_myoperations x {
    let l = [ (^x -> x + 1); (^x -> 2 * x) ];
    fold_left (^acc f -> f acc) x l
}

fn main () {
    println (apply_myoperations 2);           // 6
    println (apply_myoperations 2.54);        // 7.08
    println (apply_myoperations [2; 3; 4]);   // [ 6; 8; 10 ]
}
```

The same for a named function put in a value: `[ inc ]` takes one type,
two lists `[ inc ]` can take two. Another name for it, `let g = inc`, is a
function of its own, copied per type like `inc`: `g 2` and `g 2.5` both
work.

A lambda that is never called has no type to learn: its `+` can't be
picked, and the error says so (`Can't tell which impl of + ...`).

## Formats: `f"{}"`

A format is a function too: `f"{} == {}"` takes one argument per `{}`
and gives the string with each one shown by `showable` (the way `print`
shows it), whatever its type. Like any function, it can be applied in
part, passed to `map`, or kept in a value:

```rust
type color { | Red | Green }

fn main () {
    println (f"{} == {}" 1 2);               // 1 == 2
    1 |> f"x = {}" |> println;                // x = 1
    println (f"{} {} {}" "a" [ 1; 2 ] Red);   // a [ 1; 2 ] Red
    iter println (map (f"[{}]") [ 1; 2 ]);    // [1]  [2]
    let pair = f"({}, {})" 3;                 // waits for the second
    println (pair 4);                         // (3, 4)
    println f"{{braces}}";                    // {braces}: no `{}`, a string
}
```

`println f"{}" 1` would give `println` two arguments: put the format and
its arguments in parentheses, or pipe them. A missing or an extra
argument is a type error, as for any function. `{{` and `}}` write a brace.
For a type of yours, `f"{}"` uses its `print` (`showable`'s `sprint`, by
default what `print` prints, as a string).

## η-reduction

A function that only passes its last arguments on can drop them, as in
OCaml (η-reduction): a `fn` without any parameter is its body, which must
then be a function itself.

```rust
fn mul a b { a * b }

fn triple x { mul 3 x }     // can be written
fn triple { mul 3 }         // the same function

fn main () {
    println (triple 5);     // 15
}
```

So a function is either η-reduced or takes `()`: `fn hello { println
"hello" }` is an error (its body is no function), write `fn hello () {
println "hello" }`. A value is a [constant](#constants), `let answer = 6
* 7;`, not a `fn`.

## `function`

`function` is a function that matches its one argument right away, without
naming it: `function | p1 -> e1 | p2 -> e2` is `^x -> match x { | p1 ->
e1 | p2 -> e2 }`. With η-reduction, it gives a function defined by its
cases:

```rust
type a tree { Leaf | Node of a tree, a, a tree }

fn size {
    function
    | Leaf -> 0
    | Node (l, _, r) -> size l + 1 + size r
}

fn main () {
    println (size (Node (Node (Leaf, 1, Leaf), 2, Leaf)));              // 2
    println (map (function | Some x -> x | None -> 0) [Some 1; None]);  // [ 1; 0 ]
}
```

Unlike `match`, its cases have no braces around them: they go on as far as
they can. So, as in OCaml, a `function` inside one of the cases of another
takes all the cases after it; put it in parentheses to end it:

```rust
fn classify {
    function
    | Some x -> (function | 0 -> "zero" | _ -> "other") x
    | None -> "none"
}

fn main () {
    println (map classify [Some 0; Some 5; None]);  // [ "zero"; "other"; "none" ]
}
```

## Optional arguments

As in OCaml, a parameter of a `fn` can be optional:

- `?(x=0)` gives it a default value: in the body, `x` is the value given,
  or `0`.
- `?x` alone makes it an option: in the body, `x` is `Some v` when a value
  `v` is given, `None` when not.

At the call site, an optional argument is passed by its name, `x=<value>`,
anywhere among the other arguments, or left out:

```rust
fn foo ?(x=0) y { x + y }

fn bar ?x y {
    match x {
        | Some v -> v
        | None -> y
    }
}

fn main () {
    println (foo x=1 2);        // 3
    println (foo 2 x=1);        // 3
    println (foo 2);            // 2
    println (foo x=(1 + 2) 2);  // 5

    println (bar x=1 2);        // 1
    println (bar 2);            // 2
    println (bar ?x=None 2);    // 2
}
```

A few rules:

- The value after `x=` is a single term: a name, a literal, `t[i]`...
  Wrap anything else in parentheses: `x=(1 + 2)`, `x=(f 1)`.
- `?x=` (with the `?`) passes the option itself, `Some ..` or `None`,
  instead of the value: `bar ?x=(Some 1) 2` is `bar x=1 2`.
- An optional argument can only be left out when a positional one follows
  it. In `fn only ?(x=0) { x }`, `x` must always be given, and OCaml warns
  that it "cannot be erased".

When an optional argument is left out, the `Some` branch never runs, so
it doesn't matter that nothing fixes the type of its value:

```rust
fn show_sum ?u v {
    match u {
        | Some x -> println (x + v)
        | None -> println ("Alone : " + (to_string v))
    }
}

fn main () {
    show_sum 2;         // Alone : 2
    show_sum u=1 2;     // 3
}
```

## Labelled arguments

`~x` makes a parameter labelled, OCaml's `~x`: it must be given, by its
name, `~x=<value>` (or `x=<value>`, the same), anywhere among the other
arguments. `~x` alone passes the variable `x` under its own name.

```rust
fn sub ~x ~y { x - y }

fn main () {
    println (sub ~x=10 ~y=1);       // 9
    println (sub ~y=1 ~x=10);       // 9, in any order
    let x = 7;
    let y = 2;
    println (sub ~x ~y);            // 5: ~x is ~x=x
}
```

That's also how to call OCaml's functions that take labels, such as
`Random.int_in_range ~min=1 ~max=6` (OCaml's `~min:1 ~max:6`), or
`String.ends_with ~suffix=".txt" name`. The value after `=` is a single
term, as for an optional argument: `~max=(n - 1)`.

## Indexing operators

`a[i]` calls the operator `[]`, and `a[i] = v` the operator `[]=`: the
standard library defines them for arrays, strings and matrices, and you
can define them for your own types. More generally, `[]` followed by any
operator symbol is an indexing operator, used as `a[i] <symbol> v`. The
standard library has `[]+=` for arrays, and you can add your own:

```rust
op []<- a i v { let b = Array.copy a; b[i] = v; b }    // a copy, changed

fn main () {
    let a = [|1; 2; 3|];
    a[0] += 10;
    a[1] += 1 + 2;              // a[1] += (1 + 2)
    println a;                  // [| 11; 5; 3 |]

    let b = a[0] <- 0;
    println b;                  // [| 0; 5; 3 |]
    println a;                  // [| 11; 5; 3 |]: unchanged
}
```

A few rules:

- `[]` takes 2 arguments (the container, the index); `[]=`, `[]+=` and
  every other one with a symbol after `[]` take 3 (the container, the
  index, the value).
- `a[i] += v` is an expression: its value is the operator's (`()` for
  `[]=` and `[]+=`, a new array for `[]<-`), and the value `v`
  extends as far as it can, like `a[1] += 1 + 2`.
- `a[i] + v` stays an addition on `a[i]` as long as no operator `[]+` is
  declared: the indexing form is only used for operators that exist.
- Several indices work like for `[]=`: `m[i, j] += v` changes `m[i][j]`,
  and `m[0..n, j] += v` does it on each of those rows.

### Lookups that may fail: `[]?`

`a[i]?` calls the operator `[]?`. It reads like `[]`, but a type can answer
it differently: in the standard library, with an `option` instead of an
exception when there is nothing at that index. `a[i]` itself is unchanged.

```rust
#use "stdlib/hashmap.scaml"

fn main () {
    let a = [|10; 20; 30|];
    println a[1]?;                      // Some 20
    println a[3]?;                      // None: out of bounds
    println a[-1]?;                     // None

    let h = make_hashmap 4;
    h["a"] = 1;
    println h["a"]?;                    // Some 1
    println h["zz"]?;                   // None, where h["zz"] raises Not_found

    let i = 5;
    match a[i]? {
        | Some v -> println v
        | None -> println "out of range"      // out of range
    }
}
```

It is defined for arrays, strings (with an index or a range) and hash maps, and you can define it for your own
types like `[]`: `op []? a i { .. }`. A few rules:

- `[]?` takes 2 arguments, the container and the index, and returns what you
  choose, usually an `option`.
- The `?` is glued to the `]`: `f a[i]? x` is the lookup, while `f a[i] ?x=1`
  (a space) passes the [optional argument](#optional-arguments) `x`.
- The `?` form is only used once an operator `[]?` is declared, as for the
  other indexing operators.
- With several indices, each one is looked up in turn and the first to fail
  gives `None`: `m[i, j]?` is `m[i]?` then `j` in that row, so `m[-1, -1]?`
  and `m[7, 0]?` are `None`. (After a range, `m[0..n, j]?`, the earlier
  indices read normally.)

## Constants

A constant is a `let` outside any function, written like a `let` inside
one, `;` included:

```rust
let pi = 3.14159;
let max_size = 100;
let (width, height) = (800, 600);       // any pattern, as in a block
let label = "size: " + to_string max_size;

fn area r { pi * r * r }

fn main () {
    println (area 2.);                  // 12.56636
    println (width * height);           // 480000
    println label;                      // size: 100
}
```

A few rules:

- A constant's name starts with a lowercase letter, like a variable's:
  `PI` would be a constructor (as in OCaml), write `pi`.
- It is defined before what uses it, like a function.
- It is computed once, when the program starts, before `main`.

## References

A variable can't change, but a reference can: `ref e` makes one, holding
`e`. `*r` is the value it holds, and `r = e` changes it.

```rust
fn counter () {
    let n = ref 0;
    ^() -> { n = *n + 1; *n }
}

fn main () {
    let total = ref 0;
    iter (^i -> total += i) (1..=4);    // total = *total + i
    println (*total);                   // 10

    let next = counter ();
    next ();
    println (next ());                  // 2
}
```

`*` is the value of a reference where an expression starts, or after an
operator: `*r + 1`, `2 * *r`, `x = *r`. Anywhere else it's a product, as
for `-`: an argument takes parentheses, `println (*r)` (`println *r` would
multiply `println` by `r`). It applies to what's right after it: `*t[i]`
is the value of the reference `t[i]`, `*node.next` that of the field
`next`, which `node.next = e` changes.

`r += v` is `r = *r + v`, with any type's `+` (`s += "!"` on a string
reference), and so are `-=`, `*=`, `/=`, `%=`, `**=` and `@=` (`l @= [x]`
on a list reference). They come last among the operators: `r += a * 2 + 1`
adds `a * 2 + 1`. Defined in the standard library like any operator (`op
+= r v { r = *r + v }`), they're not to be confused with an indexing
operator, `t[i] += v` (see [Indexing operators](#indexing-operators)).

Between braces, `{ x = 1; y = 2 }` is a record when `x` and `y` are fields
of a record type declared above, and sets the references `x` and `y`
otherwise.

## Timing

> [!WARNING]
> `#time` is for debugging only: to find what's slow, or compare two
> versions of a computation. Remove it once done. It cleans the whole
> memory before each measure (see below), which costs time on its own, up
> to a second with hundreds of MB still in use, and slows the program down
> as a whole.

`#time` before a `let` or an expression prints how long computing it took
(wall clock), on the error output, the program running as usual:

```rust
#time let table = fold_left (+) 0 (0..10000000);

fn main () {
    #time let r = fold_left (^acc e -> e :: acc) [] (0..100000);
    #time println (len r);
    println table;
}
```

```
time for computing table : 25.852 ms
time for computing r : 3.863 ms
100000
time for computing println (len r) : 3.815 µs
49999995000000
```

The time is shown in s, ms, µs or ns, and what was computed as written in
the source (cut after 60 characters).

Before starting the clock, `#time` compacts the memory (`Gc.compact ()`):
what came before is collected, and the memory it held given back, so it
doesn't weigh on what's timed and two `#time` in a row compare fairly.
That compaction isn't counted in the time shown, but the program still
pays it, hence the warning above.

## Tracing calls

`#trace` before a `fn` (top-level or local) prints, on each call, the
arguments it was called with, on the standard output:

```rust
#trace fn fact n { if n <= 1 then 1 else n * fact (n - 1) }

fn main () {
    println (fact 3);
}
```

```
fact called with n = 3
fact called with n = 2
fact called with n = 1
6
```

Every variable the parameters bind is shown, with its `print`: a tuple
parameter `(name, age)` shows `name` and `age`, an optional or labelled one
its value; `_` and `()` show nothing. A string is quoted, as in a list
(`name = "Ada"`, `c = 'a'`). Each argument's type must be printable. Like `#time`, it's a tool to debug: remove it once done.

---

[← Introduction](00_introduction.md) · [Index](README.md) · [Next: Loops →](02_loops.md)

<sub>© 2026 wer · SCaml is released under the [MIT License](../LICENSE).</sub>
