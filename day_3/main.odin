package day_3

import "core:fmt"
import "core:math/bits"
import "core:strings"
import "core:testing"
import "core:time"

INPUT :: #load("../inputs/3.txt", string)

Forest_Bitset :: struct {
	cells:         []u64,
	width:         int,
	height:        int,
	words_per_row: int,
}

parse_forest :: proc(input: string) -> Forest_Bitset {
	input := strings.trim_space(input)
	lines := strings.split(input, "\n")
	defer delete(lines)

	width := len(lines[0])

	word_count := (width + 63) / 64
	bits := Forest_Bitset {
		cells         = make([]u64, len(lines) * word_count),
		width         = width,
		height        = len(lines),
		words_per_row = word_count,
	}
	for line, i in lines {
		row_start := i * word_count
		for char, j in line do if char == '#' {
			word_index := row_start + j / 64
			bits.cells[word_index] |= u64(1) << u64(j % 64)
		}
	}
	return bits
}

count_squares :: proc(bitset: Forest_Bitset) -> int {
	total := 0
	for top in 0 ..< bitset.height {
		max_side := min(bitset.height - top, bitset.width)
		for side in 1 ..< max_side {
			bottom := top + side
			top_start := top * bitset.words_per_row
			bottom_start := bottom * bitset.words_per_row
			word_offset := side / 64
			bit_offset := side % 64

			for word in 0 ..< bitset.words_per_row {
				common :=
					bitset.cells[top_start + word] &
					bitset.cells[bottom_start + word]
				source_word := word + word_offset
				shifted := u64(0)
				if source_word < bitset.words_per_row {
					shifted =
						(bitset.cells[top_start + source_word] &
							bitset.cells[bottom_start + source_word]) >>
						u64(bit_offset)
					if bit_offset != 0 &&
					   source_word + 1 < bitset.words_per_row {
						next_common :=
							bitset.cells[top_start + source_word + 1] &
							bitset.cells[bottom_start + source_word + 1]
						shifted |= next_common << u64(64 - bit_offset)
					}
				}
				total += int(bits.count_ones(common & shifted))
			}
		}
	}
	return total
}

is_tree_at :: proc(bitset: Forest_Bitset, x, y: int) -> bool {
	if x < 0 || x >= bitset.width ||
	   y < 0 || y >= bitset.height {
		return false
	}

	word_index := y * bitset.words_per_row + x / 64
	mask := u64(1) << u64(x % 64)
	return bitset.cells[word_index] & mask != 0
}

count_squares_part_two :: proc(bitset: Forest_Bitset) -> int {
	tree_positions: [dynamic]int
	defer delete(tree_positions)

	for y in 0 ..< bitset.height {
		for x in 0 ..< bitset.width {
			if is_tree_at(bitset, x, y) {
				append(&tree_positions, y * bitset.width + x)
			}
		}
	}

	total := 0
	for i in 0 ..< len(tree_positions) {
		p1 := tree_positions[i]
		x1 := p1 % bitset.width
		y1 := p1 / bitset.width
		for j in i + 1 ..< len(tree_positions) {
			p2 := tree_positions[j]
			x2 := p2 % bitset.width
			y2 := p2 / bitset.width
			dx := x2 - x1
			dy := y2 - y1
			x_sum := x1 + x2
			y_sum := y1 + y2

			if (x_sum - dy) % 2 != 0 || (y_sum + dx) % 2 != 0 {
				continue
			}

			// Rotate half the diagonal by 90 degrees to find the other corners.
			x3 := (x_sum - dy) / 2
			y3 := (y_sum + dx) / 2
			x4 := (x_sum + dy) / 2
			y4 := (y_sum - dx) / 2
			if is_tree_at(bitset, x3, y3) && is_tree_at(bitset, x4, y4) {
				total += 1
			}
		}
	}

	total /= 2
	return total
}

main :: proc() {
	start_time := time.now()

	bits := parse_forest(INPUT)
	defer delete(bits.cells)
	squares := count_squares(bits)
	fmt.printfln("Part 1: %d", squares)

	squares = count_squares_part_two(bits)
	fmt.printfln("Part 2: %d", squares)

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}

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
