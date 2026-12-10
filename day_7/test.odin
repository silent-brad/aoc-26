package day_7

import "core:testing"

@(test)
test_part_one :: proc(t: ^testing.T) {
	input := `A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B`
	expected := [2]int{10185, 13797}
	result := solve(input, "SHOVEL")
	testing.expectf(
		t,
		result == expected,
		"Expected coordinates (%d, %d), got (%d, %d)",
		expected[0],
		expected[1],
		result[0],
		result[1],
	)
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	input := `A is between X and C
A is at 6,8
C is at 2,4`
	expected := [2]int{10, 12}
	result := solve(input, "X")
	testing.expectf(
		t,
		result == expected,
		"Expected inferred coordinates (%d, %d), got (%d, %d)",
		expected[0],
		expected[1],
		result[0],
		result[1],
	)

	shared_midpoint_input := `A is between X and C
A is between C and D
D is at 10,12`
	shared_midpoint_expected := [2]int{10, 12}
	shared_midpoint_result := solve(shared_midpoint_input, "X")
	testing.expectf(
		t,
		shared_midpoint_result == shared_midpoint_expected,
		"Expected inferred coordinates (%d, %d), got (%d, %d)",
		shared_midpoint_expected[0],
		shared_midpoint_expected[1],
		shared_midpoint_result[0],
		shared_midpoint_result[1],
	)
}
