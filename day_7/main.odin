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

Directive_Record :: struct {
	name:      string,
	directive: Directive,
}

Linear_System :: struct {
	indices:        map[string]int,
	augmented:      []f64,
	pivot_rows:     []int,
	variable_count: int,
	stride:         int,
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
	directives: [dynamic]Directive_Record,
) {
	lines := strings.split(input, "\n")
	defer delete(lines)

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

		append(&directives, Directive_Record{name, directive})
	}
	return
}

LINEAR_EPSILON :: 1e-8

abs_f64 :: proc(value: f64) -> f64 {
	return value < 0 ? -value : value
}

add_variable :: proc(name: string, indices: ^map[string]int) {
	if _, exists := indices^[name]; !exists do indices^[name] = len(indices^)
}

write_equation :: proc(
	row: []f64,
	record: Directive_Record,
	indices: map[string]int,
) {
	variable_count := len(row) - 2
	name_column := indices[record.name]

	switch record.directive.kind {
	case .Absolute:
		row[name_column] = 1
		row[variable_count] = f64(record.directive.coordinates[0])
		row[variable_count + 1] = f64(record.directive.coordinates[1])
	case .Offset:
		// name - reference = offset
		reference_column := indices[record.directive.first_ref]
		row[name_column] += 1
		row[reference_column] -= 1
		row[variable_count] = f64(record.directive.coordinates[0])
		row[variable_count + 1] = f64(record.directive.coordinates[1])
	case .Midpoint:
		// 2 * name - first - second = 0
		first_column := indices[record.directive.first_ref]
		second_column := indices[record.directive.second_ref]
		row[name_column] += 2
		row[first_column] -= 1
		row[second_column] -= 1
	}
}

row_reduce :: proc(
	augmented: []f64,
	equation_count, variable_count: int,
) -> (
	pivot_rows: []int,
) {
	stride := variable_count + 2
	pivot_rows = make([]int, variable_count)
	for column in 0 ..< variable_count do pivot_rows[column] = -1

	next_pivot_row := 0
	for column in 0 ..< variable_count {
		if next_pivot_row == equation_count do break

		best_row := next_pivot_row
		for candidate in next_pivot_row + 1 ..< equation_count {
			if abs_f64(augmented[candidate * stride + column]) >
			   abs_f64(augmented[best_row * stride + column]) {
				best_row = candidate
			}
		}
		if abs_f64(augmented[best_row * stride + column]) <= LINEAR_EPSILON {
			continue
		}

		if best_row != next_pivot_row do for c in 0 ..< stride {
			a := next_pivot_row * stride + c
			b := best_row * stride + c
			augmented[a], augmented[b] = augmented[b], augmented[a]
		}

		pivot_base := next_pivot_row * stride
		pivot := augmented[pivot_base + column]
		for c in column ..< stride do augmented[pivot_base + c] /= pivot

		for row in 0 ..< equation_count {
			if row == next_pivot_row do continue
			base := row * stride
			factor := augmented[base + column]
			if abs_f64(factor) <= LINEAR_EPSILON do continue
			for c in column ..< stride {
				augmented[base + c] -= factor * augmented[pivot_base + c]
			}
		}

		pivot_rows[column] = next_pivot_row
		next_pivot_row += 1
	}

	for row in 0 ..< equation_count {
		base := row * stride
		has_coefficient := false
		for column in 0 ..< variable_count {
			if abs_f64(augmented[base + column]) > LINEAR_EPSILON {
				has_coefficient = true
				break
			}
		}
		if !has_coefficient {
			fmt.assertf(
				abs_f64(augmented[base + variable_count]) <= LINEAR_EPSILON &&
				abs_f64(augmented[base + variable_count + 1]) <=
					LINEAR_EPSILON,
				"Location instructions are inconsistent",
			)
		}
	}

	return
}

build_system :: proc(input: string) -> (system: Linear_System) {
	directives := parse_directives(input)
	defer delete(directives)
	system.indices = make(map[string]int)

	for record in directives {
		add_variable(record.name, &system.indices)
		if record.directive.kind == .Offset {
			add_variable(record.directive.first_ref, &system.indices)
		} else if record.directive.kind == .Midpoint {
			add_variable(record.directive.first_ref, &system.indices)
			add_variable(record.directive.second_ref, &system.indices)
		}
	}

	system.variable_count = len(system.indices)
	equation_count := len(directives)
	system.stride = system.variable_count + 2
	// Each row represents one instruction; the last columns hold x and y.
	system.augmented = make([]f64, equation_count * system.stride)

	for row in 0 ..< equation_count {
		base := row * system.stride
		write_equation(
			system.augmented[base:base + system.stride],
			directives[row],
			system.indices,
		)
	}

	system.pivot_rows = row_reduce(
		system.augmented[:],
		equation_count,
		system.variable_count,
	)
	return
}

delete_system :: proc(system: ^Linear_System) {
	delete(system.indices)
	delete(system.augmented)
	delete(system.pivot_rows)
}

location :: proc(system: Linear_System, name: string) -> [2]int {
	target_column, target_exists := system.indices[name]
	fmt.assertf(target_exists, "No location instruction refers to %s", name)
	target_row := system.pivot_rows[target_column]
	fmt.assertf(target_row >= 0, "The %s location is not determined", name)
	target_base := target_row * system.stride
	for column in 0 ..< system.variable_count {
		if system.pivot_rows[column] >= 0 do continue
		fmt.assertf(
			abs_f64(system.augmented[target_base + column]) <= LINEAR_EPSILON,
			"The %s location is not uniquely determined",
			name,
		)
	}

	x_value := system.augmented[target_base + system.variable_count]
	y_value := system.augmented[target_base + system.variable_count + 1]
	x := int(x_value)
	y := int(y_value)
	fmt.assertf(
		abs_f64(x_value - f64(x)) <= LINEAR_EPSILON &&
		abs_f64(y_value - f64(y)) <= LINEAR_EPSILON,
		"The %s location is not on integer coordinates",
		name,
	)
	return [2]int{x, y}
}

solve :: proc(input, name: string) -> [2]int {
	system := build_system(input)
	defer delete_system(&system)
	return location(system, name)
}

main :: proc() {
	start_time := time.now()
	system := build_system(INPUT)
	defer delete_system(&system)

	shovel := location(system, "SHOVEL")
	fmt.printfln("Part 1: %d,%d", shovel[0], shovel[1])

	x := location(system, "X")
	fmt.printfln("Part 2: %d,%d", x[0], x[1])

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
