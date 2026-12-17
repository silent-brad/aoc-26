package day_11

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/11.txt", string)

HARD_COPY_OF_PI :: 2026

parse_int :: proc(s: string) -> int {
	num, ok := strconv.parse_int(s)
	fmt.assertf(ok, "Failed to parse integer: %s", num)
	return num
}

execute :: proc(line: string, acc: int) -> int {
	if line == "" do return acc
	tokens := strings.split(line, " ")
	defer delete(tokens)

	if len(tokens) > 5 {
		sign := tokens[7]
		num := parse_int(tokens[8])
		if sign == ">" && acc <= num do return acc
		if sign == "<" && acc >= num do return acc
	}

	return(
		acc + parse_int(tokens[4]) if tokens[3] == "+" else parse_int(tokens[2]) - acc \
	)
}

solve :: proc(input: string) -> int {
	lines := strings.split(input, "\n")
	defer delete(lines)
	acc := HARD_COPY_OF_PI
	for line in lines do acc = execute(line, acc)
	return acc
}

main :: proc() {
	start_time := time.now()

	result := solve(INPUT)
	fmt.printfln("Part 1: %d", result)

	elapsed := time.since(start_time)
	fmt.printfln("Elapsed time: %.3f ms", time.duration_milliseconds(elapsed))
}
