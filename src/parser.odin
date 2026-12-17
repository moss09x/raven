#+ private file
package raven


@(private)
Parser :: proc(tokens: []Token, source: []byte) -> Parser {
	return {
		tokens = tokens,
		source = source,
	}
}


Parser :: struct {
	tokens: []Token,
	source: []byte,
	idx:    uint,
}


@(private)
parse :: proc(self: ^Parser) -> Program {
	program: Program

	for peek(self).kind != .EOF {
		append(&program.functions, parse_func(self))
	}

	start: Span

	if len(program.functions) > 0 {
		start = program.functions[0].span
	}

	end := eat(self).span

	program.span = span_over(start, end)

	return program
}


parse_func :: proc(self: ^Parser) -> Func {
	func: Func

	start := expect(self, .Fun).span

	func.name = expect(self, .Ident)

	expect(self, .L_Paren)
	expect(self, .R_Paren)
	expect(self, .Colon)

	expect(self, .Indent)

	for peek(self).kind != .EOF && peek(self).kind != .Dedent {
		append(&func.stmts, parse_stmt(self))
	}

	end := expect(self, .Dedent).span

	func.span = span_over(start, end)

	return func
}


parse_stmt :: proc(self: ^Parser) -> Stmt {
	stmt: Stmt

	stmt = parse_func_call(self)

	expect(self, .Semi)

	return stmt
}

parse_func_call :: proc(self: ^Parser) -> Func_Call {
	func_call: Func_Call

	func_call.name = expect(self, .Ident)

	start := func_call.name.span

	expect(self, .L_Paren)

	func_call.arg = expect(self, .Lit_Int, .Lit_String)

	end := expect(self, .R_Paren).span

	func_call.span = span_over(start, end)

	return func_call
}


expect :: proc(self: ^Parser, kinds: ..Token_Kind) -> Token {
	for kind in kinds {
		if peek(self).kind == kind do return eat(self)
	}
	panic("Expected different kind")
}


eat :: proc(self: ^Parser) -> Token {
	token := peek(self)
	self.idx += 1
	return token
}


peek :: proc(self: ^Parser) -> Token {
	return self.tokens[self.idx]
}


span_over :: proc(start: Span, end: Span) -> Span {
	return Span {
		start_idx  = start.start_idx,
		start_col  = start.start_col,
		start_line = start.start_line,

		end_idx  = end.end_idx,
		end_col  = end.end_col,
		end_line = end.end_line,
	}
}
