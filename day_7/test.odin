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
	result := part_one(input)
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
