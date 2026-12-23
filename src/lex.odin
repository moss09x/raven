#+ private file
package raven

import "core:unicode/utf8"

Lexer :: struct {
	input: string,

	start_pos:  u32,
	start_col:  u32,
	start_line: u32,
	pos:  u32,
	col:  u32,
	line: u32,
}


@(private)
lex :: proc(input: string) -> [dynamic]Token {
	lexer := Lexer{
		input = input
	}

	tokens := make([dynamic]Token, 0, len(input) / 3)

	for true {
		token := next(&lexer)
		append(&tokens, token)
		if token.kind == .EOF do break
	}

	return tokens
}


next :: proc(lexer: ^Lexer) -> Token {
	return Token{ kind = .EOF, text = "aaa" }
}


peek :: proc(lexer: ^Lexer) -> rune {
	char, _ := peek_with_width(lexer)
	return char
}


peek_with_width :: proc(lexer: ^Lexer) -> (rune, int) {
	assert(uint(lexer.pos) <= len(lexer.input))

	if uint(lexer.pos) == len(lexer.input) do return utf8.RUNE_EOF, 0

	char := lexer.input[lexer.pos]

	if char == '\r' {

	}

	if is_ascii(char) do return rune(char), 1

	return utf8.decode_rune_in_string(lexer.input[lexer.pos:])
}


span_from :: proc(lexer: ^Lexer) -> Span {
	return Span{
		start_pos  = lexer.start_pos,
		start_col  = lexer.start_col,
		start_line = lexer.start_line,
		end_pos  = lexer.pos,
		end_col  = lexer.col,
		end_line = lexer.line,
	}
}


is_ascii :: proc(char: byte) -> bool {
	return char < 128
}
