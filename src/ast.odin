#+ private package
package raven


Program :: struct {
	span: Span,
	functions: [dynamic]Func,
}


Func :: struct {
	span: Span,
	name: Token,
	stmts: [dynamic]Stmt,
}


Stmt :: union {
	Func_Call
}


Func_Call :: struct {
	span: Span,
	name: Token,
	arg: Token,
}
