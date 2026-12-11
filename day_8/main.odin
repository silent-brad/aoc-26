package day_8

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"
import "core:time"
import "core:unicode/utf8"

INPUT :: #load("../inputs/8.txt", string)

ADDED_START_NUM :: 100000000000000

get_input :: proc(input: string) -> (string, int, int) {
	lines := strings.split(input, "\n")
	seed_string := strings.split(lines[0], ": ")
	password_start_string := strings.split(lines[1], ": ")
	password_length_string := strings.split(lines[2], ": ")

	seed := seed_string[1]
	password_start, ok1 := strconv.parse_int(password_start_string[1])
	password_length, ok2 := strconv.parse_int(password_length_string[1])
	fmt.assertf(ok1 && ok2, "Invalid numeric value in input: %s", input)

	defer {
		delete(lines)
		delete(seed_string)
		delete(password_start_string)
		delete(password_length_string)
	}
	return seed, password_start, password_length
}

char_at :: proc(seed: string, position: int) -> rune {
	p := position
	seed_length := len(seed)
	for p > seed_length {
		step := int(
			math.ceil(
				(math.sqrt(1.0 + 8.0 * f64(p - seed_length)) - 1.0) / 2.0,
			),
		)
		previous_length := seed_length + (step - 1) * step / 2
		p = 2 * step - p + previous_length
	}
	return rune(seed[p - 1])
}

solve :: proc(input: string, added_start_num: int = 0) -> string {
	seed, password_start, password_length := get_input(input)
	password_start += added_start_num
	password := make([]rune, password_length)

	for i in 0 ..< password_length {
		password[i] = char_at(seed, password_start + i)
	}

	password_string := utf8.runes_to_string(password)
	defer delete(password)
	return password_string
}

main :: proc() {
	start_time := time.now()

	password := solve(INPUT)
	defer delete(password)
	fmt.printfln("Part 1: %s", password)

	password_2 := solve(INPUT, ADDED_START_NUM)
	defer delete(password_2)
	fmt.printfln("Part 2: %s", password_2)

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
