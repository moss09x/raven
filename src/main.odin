#+ private package
package raven


main :: proc() {
	arena := init_arena()
	defer deinit_arena(&arena)

	context.allocator = allocator(&arena)

	source := read_file("examples/main.rav")

	lexer := Lexer(source)
	tokens := lex(&lexer)

	for token in tokens {
		echo("%v", token.kind)
	}
}
