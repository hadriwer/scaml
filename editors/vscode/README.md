<p align="center">
  <img src="images/icon.png" alt="SCaml logo" width="128">
</p>

# SCaml for VS Code

Syntax highlighting for SCaml (`.scaml` files).

## Install (local)

Link this folder into VS Code's extensions directory, then reload VS Code:

```bash
ln -s "$(pwd)" ~/.vscode/extensions/scaml
```

Or build a `.vsix` package:

```bash
npx @vscode/vsce package
code --install-extension scaml-0.2.0.vsix
```

## File icon

`.scaml` files get the SCaml camel as their icon. VS Code shows it with
file icon themes that fall back to language icons (e.g. the default *Seti*);
themes that ship their own icon set may override it.

## Highlighted

- `//` comments, `#use` and `#package` directives
- keywords: `fn`, `op`, `let`, `type`, `trait`, `impl`, `of`, `match`, `function`, `if`, `then`, `else`, `try`, `with`, `exception`
- lambdas `^x y -> ...` and their parameters
- names declared by `fn`, `op`, `type`, `trait`, `impl`, `let`
- function calls, told from variables by their position: the head of an
  application (`println x`, `len l`, `f (x)`) is a function, its arguments
  aren't; the standard library's functions also when passed as values
  (`map to_char l`)
- types after `of` (`Node of a btree, a`, `fn print of a -> unit`)
- constructors (`Some`, `Node`), modules (`Array.make`), record fields (`p.name`)
- strings with escapes (`\n`, `\t`, `\"`, `\\`), chars (`'a'`), ints, floats
- builtin types (`int`, `float`, `string`, `list`, `array`, ...)
- operators (`|>`, `::`, `..`, `..=`, `->`, ...) and operator sections (`(+)`)
