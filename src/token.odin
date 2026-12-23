#+ private file
package raven


@(private)
Token :: struct {
	kind: Token_Kind,
	span: Span,
	text: string,
}


@(private)
Token_Kind :: enum u32 {
	VOID = 0, // Not void keyword, represents absence of token

	IDENT,

	FUN,
	DEFER,
	WHILE,
	NOT,

	INDENT,
	DEDENT,
	LPAREN,
	RPAREN,
	COLON,
	EQUAL,
	COMMA,
	SEMI,

	LIT_STRING,
	LIT_INT,

	EOF,
}
