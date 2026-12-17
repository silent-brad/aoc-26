package day_11

import "core:strings"

execute :: proc(line: string, acc: int) -> int {
	if line == "" do return acc
	tokens := strings.split(line, " ")
	defer delete(tokens)

	if len(tokens) == 9 {
		sign := tokens[7]
		num := parse_int(tokens[8])
		if sign == ">" && acc <= num do return acc
		if sign == "<" && acc >= num do return acc
	}

	return(
		acc + parse_int(tokens[4]) if tokens[3] == "+" else parse_int(tokens[2]) - acc \
	)
}

part_one :: proc(input: string) -> int {
	lines := strings.split(input, "\n")
	defer delete(lines)
	acc := HARD_COPY_OF_PI
	for line in lines do acc = execute(line, acc)
	return acc
}
