let string_of_token : Parser.token -> string = function
  | Parser.OP_OR s | Parser.OP_AND s | Parser.OP_CMP s | Parser.OP_AT s
  | Parser.OP_ASSIGN s | Parser.OP_CONS s | Parser.OP_ADD s | Parser.OP_MUL s | Parser.OP_POW s -> Printf.sprintf "OP %s" s
  | Parser.INT n -> Printf.sprintf "INT %d" n
  | Parser.IDENT s -> Printf.sprintf "IDENT %S" s
  | Parser.FSTRING s -> Printf.sprintf "FSTRING %S" s
  | Parser.STRING s -> Printf.sprintf "STRING %S" s
  | Parser.EQ -> "EQ"
  | Parser.LPAREN -> "LPAREN"
  | Parser.RPAREN -> "RPAREN"
  | Parser.LBRACE -> "LBRACE"
  | Parser.RBRACE -> "RBRACE"
  | Parser.COMMA -> "COMMA"
  | Parser.SEMICOLON -> "SEMICOLON"
  | Parser.LET -> "LET"
  | Parser.IF -> "IF"
  | Parser.THEN -> "THEN"
  | Parser.MATCH -> "MATCH"
  | Parser.FUNCTION -> "FUNCTION"
  | Parser.TRY -> "TRY"
  | Parser.WITH -> "WITH"
  | Parser.EXCEPTION -> "EXCEPTION"
  | Parser.ELSE -> "ELSE"
  | Parser.FUN -> "FUN"
  | Parser.ARROW -> "ARROW"
  | Parser.TRUE -> "TRUE"
  | Parser.FALSE -> "FALSE"
  | Parser.FN -> "FN"
  | Parser.OP -> "OP"
  | Parser.USE -> "USE"
  | Parser.PACKAGE -> "PACKAGE"
  | Parser.TIME -> "TIME"
  | Parser.TRACE -> "TRACE"
  | Parser.TRAIT -> "TRAIT"
  | Parser.IMPL -> "IMPL"
  | Parser.TYPE -> "TYPE"
  | Parser.OF -> "OF"
  | Parser.EOF -> "EOF"
  | Parser.FLOAT f -> Printf.sprintf "FLOAT %s" f
  | Parser.CHAR c -> Printf.sprintf "CHAR %c" c
  | Parser.QIDENT q -> Printf.sprintf "QIDENT %S" q
  | Parser.RBRACK -> Printf.sprintf "RBRACK"
  | Parser.LBRACK -> Printf.sprintf "LBRACK"
  | Parser.INDEX_LBRACK -> Printf.sprintf "INDEX_LBRACK"
  | Parser.LBRACKBAR -> Printf.sprintf "LBRACKBAR"
  | Parser.BARRBRACK -> Printf.sprintf "BARRBRACK"
  | Parser.DOT -> Printf.sprintf "DOT"
  | Parser.BAR -> Printf.sprintf "BAR"
  | Parser.QUESTION -> Printf.sprintf "QUESTION"
  | Parser.TILDE -> Printf.sprintf "TILDE"
  | Parser.INDEX_OP s -> Printf.sprintf "INDEX_OP %s" s
  | Parser.INDEX_QUERY -> Printf.sprintf "INDEX_QUERY"

(* Repeatedly calls the lexer and prints each token with its source
   position, until EOF (inclusive). Used by the `--tokens` debug mode. *)
let print_tokens (lexbuf : Lexing.lexbuf) =
  let rec loop () =
    let tok = Lexer.token lexbuf in
    let pos = lexbuf.Lexing.lex_start_p in
    Printf.printf "%4d:%-3d  %s\n%!"
      pos.Lexing.pos_lnum
      (pos.Lexing.pos_cnum - pos.Lexing.pos_bol + 1)
      (string_of_token tok);
    match tok with
    | Parser.EOF -> ()
    | _ -> loop ()
  in
  loop ()

(* Re-lexes [filename] from scratch and prints every token successfully
   produced, stopping silently if the lexer crashes (Lex_error). Used to
   show the tokens seen right before a lexing failure. *)
let dump_until_crash filename contents =
  let lexbuf = Lexing.from_string contents in
  Lexing.set_filename lexbuf filename;
  (try print_tokens lexbuf with Lexer.Lex_error _ -> ())
