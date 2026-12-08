package day_5

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/5.txt", string)

parse_command_number :: proc(text, command: string) -> int {
	value, ok := strconv.parse_int(text)
	fmt.assertf(
		ok && value >= 0,
		"Invalid numeric value in command: %s",
		command,
	)
	return value
}

append_number :: proc(display, value: int) -> int {
	place := 10
	for remaining := value; remaining >= 10; remaining /= 10 {
		place *= 10
	}
	return display * place + value
}

replace_digit :: proc(display, from, to: int) -> int {
	if display == 0 do return to if from == 0 else display

	result := 0
	place := 1
	for remaining := display; remaining > 0; remaining /= 10 {
		digit := remaining % 10
		if digit == from do digit = to
		result += digit * place
		place *= 10
	}
	return result
}

parse_command :: proc(display: int, command: string) -> int {
	// Applies one button to the display. Bare numbers append digits; * and /
	// multiply or divide; A->B replaces matching digits; oct displays the
	// base-8 digits as a decimal integer; bksp removes the last digit.

	if strings.starts_with(command, "*") {
		num := parse_command_number(command[1:], command)
		return display * num
	} else if strings.starts_with(command, "/") {
		num := parse_command_number(command[1:], command)
		fmt.assertf(num != 0, "Cannot divide by zero in command: %s", command)
		return display / num
	} else if command == "oct" {
		octal := 0
		place := 1
		for remaining := display; remaining > 0; remaining /= 8 {
			octal += (remaining % 8) * place
			place *= 10
		}
		return octal
	} else if command == "bksp" {
		return display / 10
	}

	arrow_index := strings.index(command, "->")
	if arrow_index >= 0 {
		from := parse_command_number(command[:arrow_index], command)
		to := parse_command_number(command[arrow_index + 2:], command)
		fmt.assertf(
			from <= 9 && to <= 9,
			"Replacement values must be digits: %s",
			command,
		)
		return replace_digit(display, from, to)
	} else {
		return append_number(display, parse_command_number(command, command))
	}
}

trim_command :: proc(token: string) -> string {
	return strings.trim(token, "[] \t\r\n")
}

part_one :: proc(input: string) -> (sum: int) {
	tokens := strings.split(input, " ")
	reachable := make(map[int]bool)
	defer delete(tokens)
	defer delete(reachable)
	reachable[0] = true

	for token1 in tokens {
		display1 := parse_command(0, trim_command(token1))
		reachable[display1] = true

		for token2 in tokens {
			display2 := parse_command(display1, trim_command(token2))
			reachable[display2] = true

			for token3 in tokens {
				display3 := parse_command(display2, trim_command(token3))
				reachable[display3] = true
			}
		}
	}

	for value in reachable do sum += value
	return sum
}

part_two :: proc(input: string) -> (sum: int) {
	tokens := strings.split(input, " ")
	reachable := make(map[int]bool)
	queue: [dynamic]int
	defer {
		delete(tokens)
		delete(reachable)
		delete(queue)
	}

	reachable[0] = true
	append(&queue, 0)

	for head := 0; head < len(queue); head += 1 {
		display := queue[head]
		for token in tokens {
			next := parse_command(display, trim_command(token))
			if next > 9999 do next = display
			if !reachable[next] {
				reachable[next] = true
				append(&queue, next)
			}
		}
	}

	for value in reachable do sum += value
	return sum
}

main :: proc() {
	start_time := time.now()

	fmt.printfln("Part 1: %d", part_one(INPUT))

	fmt.printfln("Part 2: %d", part_two(INPUT))

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
