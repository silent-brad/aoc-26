package day_11

import "core:slice"
import "core:strings"

Range :: struct {
	min, max: int,
}

add_range :: proc(ranges: ^[dynamic]Range, min_val, max_val: int) {
	if min_val > max_val do return
	append(ranges, Range{min_val, max_val})
}

merge_ranges :: proc(ranges: ^[dynamic]Range) {
	if len(ranges) <= 1 do return

	slice.sort_by(
		ranges[:],
		proc(a, b: Range) -> bool { return a.min < b.min },
	)

	write := 0

	for read in 1 ..< len(ranges) {
		if ranges[read].min <= ranges[write].max ||
		   ranges[read].min - 1 == ranges[write].max {
			ranges[write].max = max(ranges[write].max, ranges[read].max)
		} else {
			write += 1
			ranges[write] = ranges[read]
		}
	}

	resize(ranges, write + 1)
}

part_two :: proc(input: string) -> (result: int) {
	lines := strings.split(input, "\n")

	current, next := make([dynamic]Range), make([dynamic]Range)

	defer {
		delete(lines)
		delete(current)
		delete(next)
	}

	append(&current, Range{HARD_COPY_OF_PI, HARD_COPY_OF_PI})

	#reverse for line in lines {
		if line == "" do continue
		tokens := strings.split(line, " ")
		defer delete(tokens)

		is_add := tokens[3] == "+"
		num := parse_int(tokens[4]) if is_add else parse_int(tokens[2])

		has_condition := len(tokens) == 9
		sign := ""
		cond_num := 0

		if has_condition {
			sign = tokens[7]
			cond_num = parse_int(tokens[8])
		}

		// Reuse the existing allocation.
		clear(&next)

		for range in current {
			// Reverse the arithmetic operation.
			new_min, new_max: int

			if is_add {
				new_min, new_max = range.min - num, range.max - num
			} else do new_min, new_max = num - range.max, num - range.min

			if has_condition {
				if sign == ">" {
					// Condition true: reverse the operation.
					add_range(&next, max(new_min, cond_num + 1), new_max)

					// Condition false: accumulator unchanged.
					add_range(&next, range.min, min(range.max, cond_num))
				} else {
					// Condition true: reverse the operation.
					add_range(&next, new_min, min(new_max, cond_num - 1))

					// Condition false: accumulator unchanged.
					add_range(&next, max(range.min, cond_num), range.max)
				}
			} else do add_range(&next, new_min, new_max)
		}

		// Sort and merge overlapping/adjacent ranges.
		merge_ranges(&next)

		// Swap buffers instead of allocating new arrays.
		current, next = next, current
	}

	for range in current do result += range.max - range.min + 1

	return result
}
