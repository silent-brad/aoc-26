package day_8

import "core:testing"

SAMPLE_INPUT :: `Seed: abcde
Password start: 60
Password length: 8`

@(test)
test_part_one :: proc(t: ^testing.T) {
	expected := "dceacbed"
	result := solve(SAMPLE_INPUT)
	defer delete(result)
	testing.expectf(
		t,
		result == expected,
		"Expected %s, got %s",
		expected,
		result,
	)
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	expected := "edebcaac"
	result := solve(SAMPLE_INPUT, ADDED_START_NUM)
	defer delete(result)
	testing.expectf(
		t,
		result == expected,
		"Expected %s, got %s",
		expected,
		result,
	)
}
