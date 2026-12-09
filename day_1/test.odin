package day_1

import "core:testing"

SAMPLE_INPUT :: `57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76`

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
