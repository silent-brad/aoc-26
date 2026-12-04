package day_2

import "core:testing"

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
