package day_1

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

Frequency_Order :: enum {
	MOST_COMMON,
	LEAST_COMMON,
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
	frequency_order: Frequency_Order,
) -> [3]int {
	result := [3]int{}
	for result_index := 0; result_index < len(result); result_index += 1 {
		best_id := -1
		best_count := 0
		for id := 0; id < len(counts); id += 1 {
			count := counts[id]
			if count == 0 do continue

			already_selected := false
			for previous := 0; previous < result_index; previous += 1 {
				if result[previous] == id {
					already_selected = true
					break
				}
			}
			if already_selected do continue

			is_better := best_id < 0
			if !is_better {
				switch frequency_order {
				case Frequency_Order.MOST_COMMON:
					is_better = count > best_count
				case Frequency_Order.LEAST_COMMON:
					is_better = count < best_count
				}
				if count == best_count && id < best_id do is_better = true
			}
			if is_better {
				best_id = id
				best_count = count
			}
		}

		if best_id < 0 do break
		result[result_index] = best_id
	}
	return result
}

get_data :: proc(filepath: string) -> (data: [dynamic]int, ok: bool) {
	contents, err := os.read_entire_file_from_path(filepath, context.allocator)
	if err != nil {
		fmt.printfln("Failed to read file: %s", err)
		return [dynamic]int{}, false
	}
	defer delete(contents, context.allocator)

	it := string(contents)
	for line in strings.split_lines_iterator(&it) {
		value, parse_ok := strconv.parse_int(line)
		if !parse_ok {
			fmt.printfln(
				"Failed to parse integer in file %s: %s",
				filepath,
				line,
			)
			delete(data)
			return [dynamic]int{}, false
		}
		append(&data, value)
	}
	return data, true
}

main :: proc() {
	input, ok := get_data("inputs/1.txt")
	if !ok do return
	defer delete(input)

	counts := count_ids(input[:])
	defer delete(counts, context.allocator)

	// Part 1: Get the three most common IDs and multiply them together.
	most_common_ids := get_three_ids(counts, Frequency_Order.MOST_COMMON)
	solution :=
		i64(most_common_ids[0]) *
		i64(most_common_ids[1]) *
		i64(most_common_ids[2])
	fmt.printfln("Solution to part one is %d", solution)

	// Part 2: Get the three least common IDs and multiply them together.
	least_common_ids := get_three_ids(counts, Frequency_Order.LEAST_COMMON)
	solution =
		i64(least_common_ids[0]) *
		i64(least_common_ids[1]) *
		i64(least_common_ids[2])
	fmt.printfln("Solution to part two is %d", solution)
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	input, ok := get_data("test-inputs/1.txt")
	testing.expect(t, ok, "Failed to read test input")
	if !ok do return
	defer delete(input)

	counts := count_ids(input[:])
	defer delete(counts, context.allocator)

	most_common_ids := get_three_ids(counts, Frequency_Order.MOST_COMMON)
	CORRECT_ANSWER :: [3]int{57, 43, 76}
	testing.expect(
		t,
		most_common_ids == CORRECT_ANSWER,
		"Expected solution is 57, 43, 76",
	)
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	input, ok := get_data("test-inputs/1.txt")
	testing.expect(t, ok, "Failed to read test input")
	if !ok do return
	defer delete(input)

	counts := count_ids(input[:])
	defer delete(counts, context.allocator)

	least_common_ids := get_three_ids(counts, Frequency_Order.LEAST_COMMON)
	CORRECT_ANSWER :: [3]int{55, 45, 78}
	testing.expect(
		t,
		least_common_ids == CORRECT_ANSWER,
		"Expected solution is 55, 45, 78",
	)
}
