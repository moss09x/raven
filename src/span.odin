#+ private file
package raven


@(private)
Span :: struct {
	start_pos:  u32,
	start_col:  u32,
	start_line: u32,

	end_pos:  u32,
	end_col:  u32,
	end_line: u32,
}
