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

	prev_token: Token_Kind,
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
	token := handle_indentation(self)
	if token != .No_Token {
		self.prev_token = token
		return Token{ token, span_from(self) }
	}

	kind: Token_Kind

	for is_space(peek(self)) do eat(self)

	flush_start(self)

	char := eat(self)

	switch char {
		case ':': kind = .Colon
		case ';': kind = .Semi

		case '#':
			skip_comment(self)
			kind = .Skip

		case '(':
			self.delimiter_depth += 1
			kind = .L_Paren

		case ')':
			if self.delimiter_depth < 1 do panic("Unmatched delimiter.")
			self.delimiter_depth -= 1
			kind = .R_Paren

		case '\n':
			if !in_delimiter(self) && ends_statement(self.prev_token) {
				kind = .Semi
			}
			else {
				kind = .Skip
			}

		case '"':
			for peek(self) != '"' {
				if peek(self) == '\n' do panic("Multi-line string literals not permitted.")
				if at_end(self) do panic("Unterminated string literal.")
				eat(self)
			}

			eat(self)

			kind = .Lit_String

		case 'a'..='z', 'A'..='Z', '_':
			for is_alnum(peek(self)) do eat(self)

			value := string(self.source[self.start:self.idx])

			switch value {
				case "fun": kind = .Fun
				case: kind = .Ident
			}

		case '0'..='9':
			for is_num(peek(self)) do eat(self)

			kind = .Lit_Int

		case:
			panic("Unrecognized character.")
	}

	if kind != .Skip do self.prev_token = kind
	return Token{ kind, span_from(self) }
}


skip_comment :: proc(self: ^Lexer) {
	for !at_end(self) && peek(self) != '\n' do eat(self)
}


handle_indentation :: proc(self: ^Lexer) -> Token_Kind {
	kind: Token_Kind

	kind = handle_pending_dedents(self)
	if kind != .No_Token do return kind

	kind = handle_scope(self)
	if kind != .No_Token do return kind

	kind = handle_end(self)
	if kind != .No_Token do return kind

	return .No_Token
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

	if peek(self) == '#' {
		skip_comment(self)
	}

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

	if ends_statement(self.prev_token) {
		return .Semi
	}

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


is_alnum :: proc(char: byte) -> bool {
	return is_alpha(char) || is_num(char)
}


is_num :: proc(char: byte) -> bool {
	return char >= '0' && char <= '9'
}


is_alpha :: proc(char: byte) -> bool {
	return (char >= 'a' && char <= 'z') || (char >= 'A' && char <= 'Z') ||
			char == '_'
}


is_space :: proc(char: byte) -> bool {
	return char == ' ' || char == '\t'
}


ends_statement :: proc(kind: Token_Kind) -> bool {
	#partial switch kind {
		case .Ident, .Lit_Int, .Lit_String, .R_Paren:
			return true
		case:
			return false
	}
}
