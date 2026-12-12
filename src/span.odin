#+ private package
package raven


Span :: struct {
	start_idx:  uint,
	start_col:  uint,
	start_line: uint,
	end_idx:    uint,
	end_col:    uint,
	end_line:   uint
}
