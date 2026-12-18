#+ private package
package raven


main :: proc() {
	arena := init_arena()
	defer deinit_arena(&arena)

	context.allocator = allocator(&arena)

	source := read_file("examples/main.rav")

	lexer := Lexer(source)
	tokens := lex(&lexer)

	parser := Parser(tokens[:], source)
	ast := parse(&parser)

	ast_printer := Ast_Printer(source)
	print(&ast_printer, &ast)
}
