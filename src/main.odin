#+ private file
package raven


import "core:fmt"
import "core:os"
import "core:mem/virtual"


@(private)
main :: proc() {
	arena: virtual.Arena

	arena_error := virtual.arena_init_growing(&arena)
	ensure(arena_error == nil, "Failed to initialize arena allocator")

	defer virtual.arena_destroy(&arena)

	context.allocator = virtual.arena_allocator(&arena)

	args := os.args

	if len(args) != 2 {
		fmt.println("Error: Invalid number of arguments")
		print_usage()
	}

	path := args[1]

	if !os.exists(path) {
		fmt.println("Error: Non existent file:", path)
		print_usage()
	}

	data, read_error := os.read_entire_file(path, context.allocator)
	ensure(read_error == nil, "Failed to read passed in file")

	input := string(data)

	tokens := lex(input)

	for token in tokens {
		fmt.printfln(
			"%10v %v",
			token.kind,
			input[token.span.start_pos:token.span.end_pos]
		)
	}
}


print_usage :: proc() {
	fmt.println("Usage: raven <file>")
	os.exit(1)
}
