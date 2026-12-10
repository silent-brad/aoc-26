package day_7

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/7.txt", string)

Directive_Kind :: enum {
	Absolute,
	Offset,
	Midpoint,
}

Directive :: struct {
	kind:        Directive_Kind,
	coordinates: [2]int,
	first_ref:   string,
	second_ref:  string,
}

parse_coordinate_pair :: proc(text, line: string) -> [2]int {
	parts := strings.split(text, ",")
	defer delete(parts)
	fmt.assertf(len(parts) == 2, "Invalid coordinate pair in line: %s", line)

	x, x_ok := strconv.parse_int(parts[0])
	y, y_ok := strconv.parse_int(parts[1])
	fmt.assertf(x_ok && y_ok, "Invalid coordinate pair in line: %s", line)
	return [2]int{x, y}
}

parse_directives :: proc(
	input: string,
) -> (
	directives: map[string]Directive,
	ambiguous: map[string]bool,
) {
	lines := strings.split(input, "\n")
	defer delete(lines)
	directives = make(map[string]Directive)
	ambiguous = make(map[string]bool)

	for line in lines {
		trimmed_line := strings.trim(line, " \t\r\n")
		if trimmed_line == "" do continue

		parts := strings.split(trimmed_line, " ")
		defer delete(parts)
		fmt.assertf(
			len(parts) >= 3 && parts[1] == "is",
			"Invalid location instruction: %s",
			trimmed_line,
		)

		name := parts[0]
		directive: Directive
		if len(parts) == 4 && parts[2] == "at" {
			directive.kind = .Absolute
			directive.coordinates = parse_coordinate_pair(
				parts[3],
				trimmed_line,
			)
		} else if len(parts) == 5 && parts[3] == "from" {
			directive.kind = .Offset
			directive.coordinates = parse_coordinate_pair(
				parts[2],
				trimmed_line,
			)
			directive.first_ref = parts[4]
		} else if len(parts) == 6 &&
		   parts[2] == "between" &&
		   parts[4] == "and" {
			directive.kind = .Midpoint
			directive.first_ref = parts[3]
			directive.second_ref = parts[5]
		} else do fmt.assertf(
			false,
			"Invalid location instruction: %s",
			trimmed_line,
		)

		if _, duplicate := directives[name]; duplicate {
			ambiguous[name] = true
			continue
		}
		directives[name] = directive
	}
	return
}

resolve_location :: proc(
	name: string,
	directives: map[string]Directive,
	ambiguous: map[string]bool,
	positions: ^map[string][2]int,
	active: ^map[string]bool,
) -> (
	position: [2]int,
	ok: bool,
) {
	if cached, exists := positions^[name]; exists do return cached, true
	fmt.assertf(
		!ambiguous[name],
		"Ambiguous location instruction for %s",
		name,
	)
	directive, exists := directives[name]
	if !exists || active^[name] do return

	active^[name] = true
	defer { active^[name] = false }

	switch directive.kind {
	case .Absolute: position = directive.coordinates
	case .Offset:
		reference, found := resolve_location(
			directive.first_ref,
			directives,
			ambiguous,
			positions,
			active,
		)
		if !found do return
		position = [2]int {
			reference[0] + directive.coordinates[0],
			reference[1] + directive.coordinates[1],
		}
	case .Midpoint:
		first, first_found := resolve_location(
			directive.first_ref,
			directives,
			ambiguous,
			positions,
			active,
		)
		if !first_found do return
		second, second_found := resolve_location(
			directive.second_ref,
			directives,
			ambiguous,
			positions,
			active,
		)
		if !second_found do return

		x_sum := first[0] + second[0]
		y_sum := first[1] + second[1]
		fmt.assertf(
			x_sum % 2 == 0 && y_sum % 2 == 0,
			"Midpoint for %s is not on integer coordinates",
			name,
		)
		position = [2]int{x_sum / 2, y_sum / 2}
	}

	positions^[name] = position
	return position, true
}

part_one :: proc(input: string) -> [2]int {
	directives, ambiguous := parse_directives(input)
	positions := make(map[string][2]int)
	active := make(map[string]bool)
	defer {
		delete(directives)
		delete(ambiguous)
		delete(positions)
		delete(active)
	}

	shovel, ok := resolve_location(
		"SHOVEL",
		directives,
		ambiguous,
		&positions,
		&active,
	)
	fmt.assertf(ok, "Could not resolve the SHOVEL location")
	return shovel
}

main :: proc() {
	start_time := time.now()

	shovel := part_one(INPUT)
	fmt.printfln("Part 1: %d,%d", shovel[0], shovel[1])

	//fmt.printfln("Part 2: %d", part_two(INPUT))

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
