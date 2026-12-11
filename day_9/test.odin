package day_9

import "core:testing"

SAMPLE_INPUT :: `...#..
......
F...F.
L..7..
......
...#..`

LARGE_SAMPLE_INPUT :: `..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........`

LARGE_SAMPLE_EXPECTED :: `F7F-.....7
|||F..|L..
..||FJL-..
...LJF-..J
L..7#L..-7
F..JF-.F7|
|F7#L..|||
|||F...JLJ
||||..---7
LJLJL----J`

@(test)
test_fill_in_circuit :: proc(t: ^testing.T) {
	expected := `F-7#F7
L.....
F..JF.
L..7..
F.....
L-J#LJ`
	input := parse_input(SAMPLE_INPUT)
	result := fill_in_circuit(input)
	expected_circuit := parse_input(expected)
	defer delete(input.tiles)
	defer delete(result.tiles)
	defer delete(expected_circuit.tiles)

	for i := 0; i < len(result.tiles); i += 1 {
		testing.expectf(
			t,
			result.tiles[i] == expected_circuit.tiles[i],
			"Expected %s, got %s at position %d",
			expected_circuit.tiles[i],
			result.tiles[i],
			i,
		)
	}
}

@(test)
test_fill_in_larger_circuit :: proc(t: ^testing.T) {
	input := parse_input(LARGE_SAMPLE_INPUT)
	result := fill_in_circuit(input)
	expected := parse_input(LARGE_SAMPLE_EXPECTED)
	defer delete(input.tiles)
	defer delete(result.tiles)
	defer delete(expected.tiles)

	for i := 0; i < len(result.tiles); i += 1 {
		testing.expectf(
			t,
			result.tiles[i] == expected.tiles[i],
			"Expected %s, got %s at position %d",
			expected.tiles[i],
			result.tiles[i],
			i,
		)
	}
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	expected := 290521
	result := solve(SAMPLE_INPUT)
	testing.expectf(
		t,
		result == expected,
		"Expected %d, got %d",
		expected,
		result,
	)
}

@(test)
test_part_one_larger_circuit :: proc(t: ^testing.T) {
	expected := 1853455
	result := solve(LARGE_SAMPLE_INPUT)
	testing.expectf(
		t,
		result == expected,
		"Expected %d, got %d",
		expected,
		result,
	)
}
