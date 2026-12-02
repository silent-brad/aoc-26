package day_2

import "core:fmt"
import "core:strings"
import "core:testing"
import "core:time"

INPUT :: #load("../inputs/2.txt", string)

find_waypoint :: proc(waypoint: rune) -> (pos: int) {
	switch waypoint {
	case 'r': pos = 0
	case 'o': pos = 1
	case 'y': pos = 2
	case 'g': pos = 3
	case 'b': pos = 4
	case 'v': pos = 5
	}
	return pos
}

convert_waypoints_to_position :: proc(input: string) -> []int {
	input := strings.trim_space(input)
	positions := make([]int, len(input))
	for waypoint, i in input do positions[i] = find_waypoint(waypoint)
	return positions
}

get_total_distance :: proc(positions: []int) -> (dist: int) {
	dist = 0
	pos := 0
	for next_pos in positions {
		switch {
		case next_pos == pos: dist += 6
		case next_pos > pos: dist += next_pos - pos
		case next_pos < pos: dist += 6 - pos + next_pos
		}
		pos = next_pos
	}
	return dist
}

main :: proc() {
	start_time := time.now()

	// Part 1
	positions := convert_waypoints_to_position(INPUT)
	defer delete(positions)
	total_distance := get_total_distance(positions)
	fmt.printfln("Part 1: %d", total_distance)

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}

test_get_total_distance :: proc(t: ^testing.T, input: string, output: int) {
	positions := convert_waypoints_to_position(input)
	defer delete(positions)
	total_distance := get_total_distance(positions)
	testing.expectf(
		t,
		total_distance == output,
		"Expected %d, got %d",
		output,
		total_distance,
	)
}

@(test)
test_part_one_one :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "obbvb"
	SAMPLE_OUTPUT := 16
	test_get_total_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}

@(test)
test_part_one_two :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "roygbv"
	SAMPLE_OUTPUT := 11
	test_get_total_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}

@(test)
test_part_one_three :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "vbgyor"
	SAMPLE_OUTPUT := 30
	test_get_total_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}

@(test)
test_part_one_four :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "vvvvvv"
	SAMPLE_OUTPUT := 35
	test_get_total_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}
