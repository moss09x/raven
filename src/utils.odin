#+ private package
package raven

import "core:os"
import "core:fmt"

echo :: fmt.printfln

read_file :: proc(path: string) -> []byte {
	data, err := os.read_entire_file(path, context.allocator)
	assert(err == nil)
	return data
}
