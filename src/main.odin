#+ private package
package raven


main :: proc() {
	arena := init_arena()
	defer deinit_arena(&arena)

	context.allocator = allocator(&arena)

	source := string(read_file("examples/main.rav"))

	tokens := lex(source)
}
