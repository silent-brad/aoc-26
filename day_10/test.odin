package day_10

import "core:testing"

SAMPLE_INPUT_ONE             :: `
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################
`
PART_ONE_SAMPLE_EXPECTED_ONE :: 28
PART_TWO_SAMPLE_EXPECTED_ONE :: 21

SAMPLE_INPUT_TWO             :: `
#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################
`
PART_ONE_SAMPLE_EXPECTED_TWO :: 36
PART_TWO_SAMPLE_EXPECTED_TWO :: 16

SAMPLE_INPUT_THREE             :: `
#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
`
PART_ONE_SAMPLE_EXPECTED_THREE :: 48
PART_TWO_SAMPLE_EXPECTED_THREE :: 34

@(test)
test_part_one_navigate_labyrinths_one :: proc(t: ^testing.T) {
	input := solve_region(SAMPLE_INPUT_ONE)
	testing.expectf(
		t,
		input == PART_ONE_SAMPLE_EXPECTED_ONE,
		"Expected %d, got %d",
		PART_ONE_SAMPLE_EXPECTED_ONE,
		input,
	)
}

@(test)
test_part_one_navigate_labyrinths_two :: proc(t: ^testing.T) {
	input := solve_region(SAMPLE_INPUT_TWO)
	testing.expectf(
		t,
		input == PART_ONE_SAMPLE_EXPECTED_TWO,
		"Expected %d, got %d",
		PART_ONE_SAMPLE_EXPECTED_TWO,
		input,
	)
}

@(test)
test_part_one_navigate_labyrinths_three :: proc(t: ^testing.T) {
	input := solve_region(SAMPLE_INPUT_THREE)
	testing.expectf(
		t,
		input == PART_ONE_SAMPLE_EXPECTED_THREE,
		"Expected %d, got %d",
		PART_ONE_SAMPLE_EXPECTED_THREE,
		input,
	)
}

@(test)
test_part_two_navigate_labyrinths_one :: proc(t: ^testing.T) {
	input := solve_region_broadcast_mode(SAMPLE_INPUT_ONE)
	testing.expectf(
		t,
		input == PART_TWO_SAMPLE_EXPECTED_ONE,
		"Expected %d, got %d",
		PART_TWO_SAMPLE_EXPECTED_ONE,
		input,
	)
}

@(test)
test_part_two_navigate_labyrinths_two :: proc(t: ^testing.T) {
	input := solve_region_broadcast_mode(SAMPLE_INPUT_TWO)
	testing.expectf(
		t,
		input == PART_TWO_SAMPLE_EXPECTED_TWO,
		"Expected %d, got %d",
		PART_TWO_SAMPLE_EXPECTED_TWO,
		input,
	)
}

@(test)
test_part_two_navigate_labyrinths_three :: proc(t: ^testing.T) {
	input := solve_region_broadcast_mode(SAMPLE_INPUT_THREE)
	testing.expectf(
		t,
		input == PART_TWO_SAMPLE_EXPECTED_THREE,
		"Expected %d, got %d",
		PART_TWO_SAMPLE_EXPECTED_THREE,
		input,
	)
}
