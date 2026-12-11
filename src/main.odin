#+ private package
package raven

main :: proc() {
	echo("Hello, World!")

	source := read_file("examples/main.rav")
}
