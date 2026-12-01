package day_1

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:time"

SAMPLE_INPUT :: #load("../sample-inputs/1.txt", string)
INPUT :: #load("../inputs/1.txt", string)

parse_numbers :: proc(contents: string) -> (ids: [dynamic]int) {
	contents := contents
	for line in strings.split_lines_iterator(&contents) {
		num, ok := strconv.parse_int(line)
		fmt.assertf(ok, "Failed to parse number from line: %s", line)
		append(&ids, num)
	}
	return ids
}

count_ids :: proc(ids: []int) -> []int {
	max_id := 0
	for id in ids {
		assert(id >= 0)
		if id > max_id do max_id = id
	}

	counts := make([]int, max_id + 1)
	for id in ids do counts[id] += 1
	return counts
}

get_three_ids :: proc(
	counts: []int,
	is_most_common: bool,
) -> (
	result: [3]int,
) {
	for result_index := 0; result_index < 3; result_index += 1 {
		best_id := -1
		best_count := 0
		for id := 0; id < len(counts); id += 1 {
			count := counts[id]
			if count == 0 do continue

			already_selected := false
			for previous_id in result[:result_index] {
				if previous_id == id {
					already_selected = true
					break
				}
			}
			if already_selected do continue

			if best_id < 0 ||
			   (is_most_common && count > best_count) ||
			   (!is_most_common && count < best_count) {
				best_id = id
				best_count = count
			}
		}

		if best_id < 0 do break
		result[result_index] = best_id
	}
	return result
}

main :: proc() {
	start_time := time.now()

	input := parse_numbers(INPUT)
	defer delete(input)

	counts := count_ids(input[:])
	defer delete(counts)

	// Part 1: Get the three most common IDs and multiply them together.
	most_common_ids := get_three_ids(counts, is_most_common = true)
	solution :=
		i64(most_common_ids[0]) *
		i64(most_common_ids[1]) *
		i64(most_common_ids[2])
	fmt.printfln("Solution to part one is %d", solution)

	// Part 2: Get the three least common IDs and multiply them together.
	least_common_ids := get_three_ids(counts, is_most_common = false)
	solution =
		i64(least_common_ids[0]) *
		i64(least_common_ids[1]) *
		i64(least_common_ids[2])
	fmt.printfln("Solution to part two is %d", solution)

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	input := parse_numbers(SAMPLE_INPUT)
	defer delete(input)

	counts := count_ids(input[:])
	defer delete(counts)

	most_common_ids := get_three_ids(counts, is_most_common = true)
	CORRECT_ANSWER :: [3]int{57, 43, 76}
	testing.expect(
		t,
		most_common_ids == CORRECT_ANSWER,
		"Expected solution is 57, 43, 76",
	)
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	input := parse_numbers(SAMPLE_INPUT)
	defer delete(input)

	counts := count_ids(input[:])
	defer delete(counts)

	least_common_ids := get_three_ids(counts, is_most_common = false)
	CORRECT_ANSWER :: [3]int{55, 45, 78}
	testing.expect(
		t,
		least_common_ids == CORRECT_ANSWER,
		"Expected solution is 55, 45, 78",
	)
}
