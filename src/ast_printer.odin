#+ private file
package raven


@(private)
Ast_Printer :: proc(source: []byte) -> Ast_Printer {
	return {
		source = source,
	}
}


Ast_Printer :: struct {
	source: []byte,
	depth:  int,
}


@(private)
print :: proc(self: ^Ast_Printer, program: ^Program) {
	echo("(Program")

	self.depth += 1
	for &func in program.functions {
		print_func(self, &func)
	}
	self.depth -= 1

	echo(")\n")
}


print_func :: proc(self: ^Ast_Printer, func: ^Func) {
	print_newline(self)
	echo("(Func")

	self.depth += 1
	print_token(self, &func.name)
	for &stmt in func.stmts {
		print_stmt(self, &stmt)
	}
	self.depth -= 1

	echo(")")
}


print_stmt :: proc(self: ^Ast_Printer, stmt: ^Stmt) {
	switch &v in stmt {
	case Func_Call: print_func_call(self, &v)
	}
}


print_func_call :: proc(self: ^Ast_Printer, func_call: ^Func_Call) {
	print_newline(self)
	echo("(Func_Call")

	self.depth += 1
	print_token(self, &func_call.name)
	print_token(self, &func_call.arg)
	self.depth -= 1

	echo(")")
}


print_token :: proc(self: ^Ast_Printer, token: ^Token) {
	print_newline(self)
	echo("(", token.kind, " '", string(self.source[token.span.start_idx:token.span.end_idx]), "')")
}


print_newline :: proc(self: ^Ast_Printer) {
	echo("\n")
	for _ in 0 ..< self.depth {
		echo("    ")
	}
}
