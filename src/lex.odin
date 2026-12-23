#+ private file
package raven


Lexer :: struct {
	input: string
}


@(private)
lex :: proc(input: string) -> [dynamic]Token {
	lexer := Lexer{
		input = input
	}

	tokens := make([dynamic]Token, 0, len(input) / 3)

	for true {

	}

	return tokens
}


next :: proc(lexer: ^Lexer) {

}
