package day_1

//import "../aoc"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

get_most_common_ids :: proc(input: []int) -> [3]int {
	// Get occurrences of each id
	counts := make(map[int]int)
	defer delete(counts)
	for id in input do counts[id] += 1

	// Keep the three IDs with the highest counts in descending order.
	top_three := [3]int{}
	top_count := 0
	for id, count in counts {
		insert_index := top_count
		for i := 0; i < top_count; i += 1 {
			top_id := top_three[i]
			if count > counts[top_id] ||
			   (count == counts[top_id] && id < top_id) {
				insert_index = i
				break
			}
		}

		if insert_index == 3 do continue
		if top_count < 3 do top_count += 1
		for i := top_count - 1; i > insert_index; i -= 1 {
			top_three[i] = top_three[i - 1]
		}
		top_three[insert_index] = id
	}

	return top_three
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
		value, ok := strconv.parse_int(line)
		if !ok {
			fmt.printfln(
				"Failed to parse integer in file %s: %s",
				filepath,
				line,
			)
			delete(data)
			return [dynamic]int{}, false
		}
		append(&data, int(value))
	}
	return data, true
}

main :: proc() {
	input, ok := get_data("inputs/1.txt")
	if !ok do return
	defer delete(input)

	most_common_ids := get_most_common_ids(input[:])
	solution :=
		i64(most_common_ids[0]) *
		i64(most_common_ids[1]) *
		i64(most_common_ids[2])
	fmt.printfln("Solution is %d", solution)
}

@(test)
test_most_common_ids :: proc(t: ^testing.T) {
	input, ok := get_data("test-inputs/1.txt")
	testing.expect(t, ok, "Failed to read test input")
	if !ok do return
	defer delete(input)

	most_common_ids := get_most_common_ids(input[:])
	CORRECT_ANSWER :: [3]int{57, 43, 76}
	testing.expect(
		t,
		most_common_ids == CORRECT_ANSWER,
		"Expected solution is 57, 43, 76",
	)
}
