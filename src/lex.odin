#+ private file
package raven


Lexer :: struct {
	source: string,

	start_pos,  pos:  uint,
	start_col,  col:  uint,
	start_line, line: uint,

	indents: [dynamic]uint,

	dedent_queue:  uint,
	delimiter_depth: uint,

	at_line_start: bool,

	prev_token: Option(Token_Kind),
}


@(private)
lex :: proc(source: string) -> [dynamic]Token {
	lexer := Lexer{
		source = source,

		start_line = 1,
		start_col  = 1,

		line = 1,
		col  = 1,

		indents = make([dynamic]uint, 0, 16),

		at_line_start = true,
	}

	append(&lexer.indents, 0)

	tokens := make([dynamic]Token, 0, len(source) / 3)

	for true {
		token, ok := next(&lexer).?
		if !ok do continue
		append(&tokens, token)
		if token.kind == .EOF do break
	}

	return tokens
}


next :: proc(lexer: ^Lexer) -> Option(Token) {
	if lexer.dedent_queue > 0 {
		lexer.dedent_queue -= 1
		return new_token_from(lexer, .Dedent)
	}

	if lexer.at_line_start && lexer.delimiter_depth == 0 {
		for true {
			flush_start(lexer)

			indent: uint
			has_tab: bool


		}
	}

	return nil
}


flush_start :: proc(lexer: ^Lexer) {
	lexer.start_pos  = lexer.pos
	lexer.start_col  = lexer.col
	lexer.start_line = lexer.line
}


new_token_from :: proc(lexer: ^Lexer, kind: Token_Kind) -> Token {
	return Token{
		kind   = kind,
		span   = new_span_from(lexer),
		lexeme = get_lexeme(lexer),
	}
}


eat :: proc(lexer: ^Lexer) -> rune {
	char, width := peek_width(lexer)

	lexer.pos += uint(width)

	if width == 0 do return RUNE_EOF

	if char == '\n' {
		lexer.line += 1
		lexer.col = 1
	} else {
		lexer.col += 1
	}

	return char
}


peek :: proc(lexer: ^Lexer) -> rune {
	char, _ := peek_width(lexer)
	return char
}


peek_width :: proc(lexer: ^Lexer) -> (char: rune, width: int) {
	assert(lexer.pos <= len(lexer.source))
	if lexer.pos == len(lexer.source) do return RUNE_EOF, 0

	current_byte := lexer.source[lexer.pos]

	if current_byte == '\r' {
		before_end := lexer.pos + 1 < len(lexer.source)

		if before_end && lexer.source[lexer.pos + 1] == '\n' do return '\n', 2

		return '\n', 1
	}

	if is_ascii(current_byte) do return rune(current_byte), 1

	return decode_rune(lexer.source[lexer.pos:])
}


new_span_from :: proc(lexer: ^Lexer) -> Span {
	return Span{
		start_pos  = lexer.start_pos,
		start_col  = lexer.start_col,
		start_line = lexer.start_line,

		end_pos  = lexer.pos,
		end_col  = lexer.col,
		end_line = lexer.line,
	}
}


get_lexeme :: proc(lexer: ^Lexer) -> string {
	return lexer.source[lexer.start_pos:lexer.pos]
}


is_ascii :: proc(char: u8) -> bool {
	return char < 128
}
