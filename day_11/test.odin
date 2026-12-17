package day_11

import "core:testing"

SAMPLE_INPUT    :: `
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
`
SAMPLE_EXPECTED :: 3545

@(test)
test_computer_one :: proc(t: ^testing.T) {
	input := "acc = acc + 48 if acc < 460"
	expected := HARD_COPY_OF_PI
	result := solve(input)
	testing.expectf(
		t,
		result == expected,
		"Expected %d, got %d",
		expected,
		result,
	)
}

@(test)
test_computer_two :: proc(t: ^testing.T) {
	input := "acc = 1538 - acc"
	expected := 1538 - HARD_COPY_OF_PI
	result := solve(input)
	testing.expectf(
		t,
		result == expected,
		"Expected %d, got %d",
		expected,
		result,
	)
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	result := solve(SAMPLE_INPUT)
	testing.expectf(
		t,
		result == SAMPLE_EXPECTED,
		"Expected %d, got %d",
		SAMPLE_EXPECTED,
		result,
	)
}
