#+ private package
package raven


Token :: struct {
	kind:   Token_Kind,
	span:   Span,
	lexeme: string,
}


Token_Kind :: enum {
	Ident,

	// Keywords
	Fun,

	// Punctuators
	L_Paren,
	R_Paren,
	Colon,
	Indent,
	Dedent,
	Semi,

	// Literals
	Lit_String,
	Lit_Int,

	EOF
}
