#+ private package
package raven


Token :: struct {
	kind: Token_Kind,
	span: Span,
}


Token_Kind :: enum {
	Skip = 0,

	Ident,

	// Keywords
	Fun,

	// Punctuators
	L_Paren,
	R_Paren,
	Colon,
	Indent,
	Dedent,
	Newline,

	// Literals
	Lit_String,
	Lit_Int,

	No_Token,

	EOF
}
