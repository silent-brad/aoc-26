package day_3

import "core:testing"

test_count_squares :: proc(t: ^testing.T, input: string, expect: int) {
	bits := parse_forest(input)
	defer delete(bits.cells)
	squares := count_squares(bits)
	testing.expectf(
		t,
		squares == expect,
		"Expected %d squares, got %d",
		expect,
		squares,
	)
}

test_count_squares_part_two :: proc(
	t: ^testing.T,
	input: string,
	expect: int,
) {
	bits := parse_forest(input)
	defer delete(bits.cells)
	squares := count_squares_part_two(bits)
	testing.expectf(
		t,
		squares == expect,
		"Expected %d squares, got %d",
		expect,
		squares,
	)
}

@(test)
test_count_squares_across_word_boundary :: proc(t: ^testing.T) {
	bitset := Forest_Bitset {
		cells         = make([]u64, 6),
		width         = 66,
		height        = 3,
		words_per_row = 2,
	}
	defer delete(bitset.cells)

	bitset.cells[0] |= u64(1) << 62
	bitset.cells[1] |= u64(1)
	bitset.cells[4] |= u64(1) << 62
	bitset.cells[5] |= u64(1)

	squares := count_squares(bitset)
	testing.expectf(t, squares == 1, "Expected 1 square, got %d", squares)
}

@(test)
test_part_one_one :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#...#
.....
.....
.....
#...#
`
	OUTPUT := 1
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_two :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
.#..#
.....
.....
.#..#
.....
`
	OUTPUT := 1
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_three :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
.....
.....
.##..
.##..
.....
`
	OUTPUT := 1
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_four :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#.###
.##.#
##.##
.#.#.
.##.#
`
	OUTPUT := 1
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_five :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#..#
.##.
.##.
#..#
`
	OUTPUT := 2
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_six :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#...#
.....
..#.#
.....
#.#.#
`
	OUTPUT := 2
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_seven :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
`
	OUTPUT := 2
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_eight :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
.##..
.##.#
.....
#.##.
..##.
`
	OUTPUT := 2
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_nine :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#.#.#
.....
#.#.#
.....
#.#.#
`
	OUTPUT := 5
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_one_ten :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#####
#####
#####
#####
#####
`
	OUTPUT := 30
	test_count_squares(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_one :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#...#
.....
.....
.....
#...#
`
	OUTPUT := 1
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_two :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
.#...
....#
.....
#....
...#.
`
	OUTPUT := 1
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_three :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
..#..
.....
#...#
.....
..#..
`
	OUTPUT := 1
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_four :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
....#..
.......
#......
.......
......#
.......
..#....
`
	OUTPUT := 1
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_five :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
`
	OUTPUT := 6
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_six :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
`
	OUTPUT := 6
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_seven :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#.###
.##.#
##.##
.#.#.
.##.#
`
	OUTPUT := 5
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}

@(test)
test_part_two_eight :: proc(t: ^testing.T) {
	SAMPLE_INPUT := `
#######
#######
#######
#######
#######
#######
#######
`
	OUTPUT := 196
	test_count_squares_part_two(t, SAMPLE_INPUT, OUTPUT)
}
