#+ private package
package raven


Span :: struct {
	start_pos:  uint,
	start_col:  uint,
	start_line: uint,
	end_pos:    uint,
	end_col:    uint,
	end_line:   uint
}
