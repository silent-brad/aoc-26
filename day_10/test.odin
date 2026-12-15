package day_10

import "core:testing"

SAMPLE_INPUT_ONE    :: `
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################
`
SAMPLE_EXPECTED_ONE :: 28

SAMPLE_INPUT_TWO    :: `
#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################
`
SAMPLE_EXPECTED_TWO :: 36

SAMPLE_INPUT_THREE    :: `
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
SAMPLE_EXPECTED_THREE :: 48

@(test)
test_navigate_labyrinths_one :: proc(t: ^testing.T) {
	input := solve_region(SAMPLE_INPUT_ONE)
	testing.expectf(
		t,
		input == SAMPLE_EXPECTED_ONE,
		"Expected %d, got %d",
		SAMPLE_EXPECTED_ONE,
		input,
	)
}

@(test)
test_navigate_labyrinths_two :: proc(t: ^testing.T) {
	input := solve_region(SAMPLE_INPUT_TWO)
	testing.expectf(
		t,
		input == SAMPLE_EXPECTED_TWO,
		"Expected %d, got %d",
		SAMPLE_EXPECTED_TWO,
		input,
	)
}

@(test)
test_navigate_labyrinths_three :: proc(t: ^testing.T) {
	input := solve_region(SAMPLE_INPUT_THREE)
	testing.expectf(
		t,
		input == SAMPLE_EXPECTED_THREE,
		"Expected %d, got %d",
		SAMPLE_EXPECTED_THREE,
		input,
	)
}
