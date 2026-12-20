#+ private package
package raven


Reporter :: struct {
	items: [dynamic]Diagnostic,
	source: string,
	path: string,
}


new_reporter :: proc(source: string, path: string) -> Reporter {
	return Reporter{
		source = source,
		path = path,
	}
}


report :: proc(reporter: ^Reporter, diag: Diagnostic) {
	append(&reporter.items, diag)
}


display :: proc(reporter: ^Reporter) {
	for item in reporter.items {
		echo(
			reporter.path, ":", item.span.start_line, ":", item.span.start_col,
			" ", item.severity, ":\n    ", item.message, "\n"
		)

		for note in item.notes {
			echo("    Note: ", note.message, "\n")
		}
	}
}
