#+ private package
package raven

import "core:mem"
import vmem "core:mem/virtual"
import "core:os"
import "core:fmt"


allocator :: vmem.arena_allocator


echo :: proc(args: ..any) {
	fmt.print(..args, sep = "")
}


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
