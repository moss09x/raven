#+ private file
package raven


@(private)
Lexer :: proc(source: []byte) -> Lexer {
	indents := make([dynamic]uint, 0, 16)
	append(&indents, 0)

	return {
		source = source,

		col  = 1,
		line = 1,

		indents = indents,
		at_line_start = true,
	}
}


Lexer :: struct {
	source: []byte,

	start,      idx:  uint,
	start_col,  col:  uint,
	start_line, line: uint,

	indents: [dynamic]uint,

	pending_dedents: uint,
	delimiter_depth: uint,

	at_line_start: bool,
}

@(private)
lex :: proc(self: ^Lexer) -> [dynamic]Token {
	tokens: [dynamic]Token

	for true {
		token := next(self)
		if token.kind == .Skip do continue
		append(&tokens, token)
		if token.kind == .EOF do break
	}

	return tokens
}


next :: proc(self: ^Lexer) -> Token {
	kind: Token_Kind

	kind = handle_pending_dedents(self)
	if kind != .No_Token do return Token{ kind, span_from(self) }

	kind = handle_scope(self)
	if kind != .No_Token do return Token{ kind, span_from(self) }

	kind = handle_end(self)
	if kind != .No_Token do return Token{ kind, span_from(self) }

	flush_start(self)

	eat(self)
	kind = .Skip

	return Token{ kind, span_from(self) }
}


handle_pending_dedents :: proc(self: ^Lexer) -> Token_Kind {
	if self.pending_dedents > 0 {
		flush_start(self)
		self.pending_dedents -= 1
		return .Dedent
	}

	return .No_Token
}


handle_scope :: proc(self: ^Lexer) -> Token_Kind {
	if !self.at_line_start || self.delimiter_depth != 0 do return .No_Token

	flush_start(self)

	indent: uint
	has_tab: bool

	for !at_end(self) {
		if peek(self) == ' ' {
			eat(self)
			indent += 1
		}
		else if peek(self) == '\t' {
			eat(self)
			has_tab = true
		}
		else {
			break
		}
	}

	// Not doing comments for now

	if peek(self) == '\n' {
		eat(self)
		return handle_scope(self)
	}

	if at_end(self) do return .No_Token

	if has_tab do panic("Tabs are not allowed for indentation. Use 4 spaces.")

	self.at_line_start = false

	top := top_indent(self)

	if indent > top {
		if indent != top + 4 do panic("Indentation must be exactly 4 spaces.")
		append(&self.indents, indent)
		return .Indent
	}
	else if indent < top {
		for indent < top_indent(self) {
			pop(&self.indents)
			self.pending_dedents += 1
		}

		if indent != top_indent(self) do panic("Dedent error.")

		self.pending_dedents -= 1
		return .Dedent
	}

	return .No_Token
}


handle_end :: proc(self: ^Lexer) -> Token_Kind {
	if !at_end(self) do return .No_Token

	flush_start(self)

	if len(self.indents) > 1 {
		self.pending_dedents = len(self.indents) - 2
		clear(&self.indents)
		append(&self.indents, 0)
		return .Dedent
	}

	return .EOF
}


eat :: proc(self: ^Lexer) -> byte {
	char := peek(self)
	self.idx += 1

	if char == '\n' {
		if !in_delimiter(self) do self.at_line_start = true
		self.line += 1
		self.col = 0
	}

	self.col += 1
	return char
}


peek :: proc(self: ^Lexer) -> byte {
	if at_end(self) do return 0
	return self.source[self.idx]
}


at_end :: proc(self: ^Lexer) -> bool {
	return self.idx >= len(self.source)
}


in_delimiter :: proc(self: ^Lexer) -> bool {
	return self.delimiter_depth > 0
}


flush_start :: proc(self: ^Lexer) {
	self.start = self.idx
	self.start_col = self.col
	self.start_line = self.line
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


top_indent :: proc(self: ^Lexer) -> uint {
	return self.indents[len(self.indents) - 1]
}
