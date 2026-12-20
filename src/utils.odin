#+ private package
package raven

import "core:unicode/utf8"
import "core:mem"
import vmem "core:mem/virtual"
import "core:os"
import "core:fmt"


Option :: union($T: typeid) {
	T
}


RUNE_EOF :: utf8.RUNE_EOF


allocator :: vmem.arena_allocator
decode_rune :: utf8.decode_rune


echo :: proc(args: ..any) {
	fmt.print(..args, sep = "")
}

aprintf :: fmt.aprintf

read_file :: proc(path: string) -> []byte {
	data, err := os.read_entire_file(path, context.allocator)
	assert(err == nil)
	return data
}


init_arena :: proc() -> vmem.Arena {
	arena: vmem.Arena

	err := vmem.arena_init_growing(&arena, mem.Megabyte)
	assert(err == nil)

	return arena
}


deinit_arena :: proc(arena: ^vmem.Arena) {
	vmem.arena_destroy(arena)
}
