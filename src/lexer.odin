#+ private file
package raven

@(private)
Lexer :: proc(source: []byte) -> Lexer {
	stack := make([dynamic]uint, 0, 16)
	append(&stack, 0)

	return {
		source = source,

		start_col  = 1,
		start_line = 1,

		col  = 1,
		line = 1,

		indent_stack = stack,
		at_line_start = true,
	}
}

Lexer :: struct {
	source: []byte,

	start,      idx:  uint,
	start_col,  col:  uint,
	start_line, line: uint,

	indent_stack: [dynamic]uint,
	pending_dedents: uint,
	paren_depth: uint,
	at_line_start: bool,
}

lex :: proc(self: ^Lexer) -> [dynamic]Token {
	tokens: [dynamic]Token

	for {
		token := next(self)
		if token.kind == .Skip do continue
		append(&tokens, token)
		if token.kind == .EOF do break
	}

	return tokens
}

span_from :: proc(self: ^Lexer) -> Span {
	return {
		start_idx  = self.start,
		start_col  = self.start_col,
		start_line = self.start_line,

		end_idx  = self.idx,
		end_col  = self.col,
		end_line = self.line,
	}
}

next :: proc(self: ^Lexer) -> Token {
	return Token{}
}
