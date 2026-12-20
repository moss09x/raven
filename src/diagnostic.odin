#+ private package
package raven


Diagnostic :: struct {
	severity: Severity,
	span:     Span,
	message:  string,
	notes:    [dynamic]Note,
}


Severity :: enum {
	Error,
	Warning,
	Info,
}


Note :: struct {
	span:    Span,
	message: string,
}


new_diagnostic :: proc(
	severity: Severity, span: Span, format: string, args: ..any
) -> Diagnostic {
	return Diagnostic {
		severity = severity,
		span     = span,
		message  = aprintf(format, ..args)
	}
}


new_error :: proc(span: Span, format: string, args: ..any) -> Diagnostic {
	return new_diagnostic(.Error, span, format, ..args)
}


new_warning :: proc(span: Span, format: string, args: ..any) -> Diagnostic {
	return new_diagnostic(.Warning, span, format, ..args)
}


new_info :: proc(span: Span, format: string, args: ..any) -> Diagnostic {
	return new_diagnostic(.Info, span, format, ..args)
}


add_note :: proc(diag: ^Diagnostic, span: Span, format: string, args: ..any) {
	append(&diag.notes, Note{ span = span, message = aprintf(format, ..args) })
}
