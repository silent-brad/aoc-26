package day_10

import "core:fmt"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/10.txt", string)

Pos :: struct {
	y, x: int,
}

DIR :: [4][2]int {
	{-1, 0}, // up
	{1, 0},  // down
	{0, -1}, // left
	{0, 1},  // right
}

MAX_ARRAY_STATES :: 10_000_000

Robot :: struct {
	size, goal, power:          int,
	transitions, contributions: [][4]int,
	distances:                  []int,
}

Search_Data :: struct {
	robots:                  []Robot,
	state_count, goal_state: int,
}

A_Star_Node :: struct {
	state, g, f: int,
}

Min_Heap :: distinct [dynamic]A_Star_Node

solve :: proc(input: string, broadcast_mode: bool = false) -> int {
	regions := strings.split(strings.trim_space(input), "\n\n")
	defer delete(regions)

	result := 1

	for region in regions {
		result *=
			solve_region_broadcast_mode(region) if broadcast_mode else solve_region(region)
	}

	return result
}

main :: proc() {
	start := time.now()

	fmt.printfln("Part 1: %d", solve(INPUT))

	fmt.printfln("Part 2: %d", solve(INPUT, true))

	fmt.printfln(
		"Elapsed: %.3f ms",
		time.duration_milliseconds(time.since(start)),
	)
}
