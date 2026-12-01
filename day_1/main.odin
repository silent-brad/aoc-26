package day_1

import "../aoc"
import "core:fmt"
//import "core:testing"

greet :: proc(name: string) {
	fmt.printf("Hello, %s!\n", name)
}

main :: proc() {
	aoc.read_file("1.txt", greet)
}

//@(test)
// ...
