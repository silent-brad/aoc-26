package day_8

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/8.txt", string)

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

part_one :: proc(input: string) -> string {
	seed, password_start, password_length := get_input(input)
	max_length := password_start + password_length
	max_seed := seed
	owns_max_seed := false

	for i := 0; len(max_seed) < max_length; i += 1 {
		start := max_seed[i:i + i + 1]
		end := strings.reverse(start)
		defer delete(end)
		new_seed := strings.concatenate({max_seed, end})
		if owns_max_seed do delete(max_seed)
		max_seed = new_seed
		owns_max_seed = true
	}

	password := strings.concatenate(
		{max_seed[password_start - 1:password_start + password_length - 1]},
	)
	if owns_max_seed do delete(max_seed)
	return password
}

main :: proc() {
	start_time := time.now()

	password := part_one(INPUT)
	defer delete(password)
	fmt.printfln("Part 1: %s", password)

	//fmt.printfln("Part 2: %s", part_two(INPUT))

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
