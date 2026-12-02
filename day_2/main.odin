package day_2

import "core:fmt"
import "core:strings"
import "core:testing"
import "core:time"

INPUT :: #load("../inputs/2.txt", string)
WAYPOINT_COUNT :: 6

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

get_total_distance :: proc(positions: []int) -> int {
	dist := 0
	pos := 0
	for next_pos in positions {
		dist += get_distance_to_waypoint(pos, next_pos)
		pos = next_pos
	}
	return dist
}

get_distance_to_waypoint :: proc(from, to: int) -> int {
	distance := (to - from + WAYPOINT_COUNT) % WAYPOINT_COUNT
	if distance == 0 do return WAYPOINT_COUNT
	return distance
}

count_waypoints :: proc(positions: []int) -> (counts: [WAYPOINT_COUNT]int) {
	for pos in positions do counts[pos] += 1
	return counts
}

get_optimized_distance :: proc(positions: []int) -> int {
	waypoint_counts := count_waypoints(positions)
	pos := 0
	total_distance := 0

	for _ in positions {
		best_waypoint := -1
		best_distance := -1
		for candidate := 0; candidate < len(waypoint_counts); candidate += 1 {
			if waypoint_counts[candidate] == 0 do continue

			distance := get_distance_to_waypoint(pos, candidate)
			if distance > best_distance {
				best_distance = distance
				best_waypoint = candidate
			}
		}
		assert(best_waypoint >= 0)
		total_distance += best_distance
		waypoint_counts[best_waypoint] -= 1
		pos = best_waypoint
	}
	return total_distance
}

main :: proc() {
	start_time := time.now()

	positions := convert_waypoints_to_position(INPUT)
	defer delete(positions)

	fmt.printfln("Part 1: %d", get_total_distance(positions))

	fmt.printfln("Part 2: %d", get_optimized_distance(positions))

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

test_get_optimized_distance :: proc(
	t: ^testing.T,
	input: string,
	output: int,
) {
	positions := convert_waypoints_to_position(input)
	defer delete(positions)
	total_distance := get_optimized_distance(positions)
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

@(test)
test_part_two_one :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "rybryb"
	SAMPLE_OUTPUT := 32
	test_get_optimized_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}

@(test)
test_part_two_two :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "vrvbvg"
	SAMPLE_OUTPUT := 33
	test_get_optimized_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}

@(test)
test_part_two_three :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "groovyyoyo"
	SAMPLE_OUTPUT := 55
	test_get_optimized_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}

@(test)
test_part_two_four :: proc(t: ^testing.T) {
	SAMPLE_INPUT := "roygbvroygbvroygbv"
	SAMPLE_OUTPUT := 103
	test_get_optimized_distance(t, SAMPLE_INPUT, SAMPLE_OUTPUT)
}
