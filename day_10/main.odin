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

shortest_path :: proc(k: int, walls: []bool) -> int {
	visited := make([]bool, k * k)

	q := make([dynamic]int, 0, 64) // store linear index
	d := make([dynamic]int, 0, 64)

	defer {
		delete(visited)
		delete(q)
		delete(d)
	}

	append(&q, 0) // (0,0)
	append(&d, 0)
	visited[0] = true

	goal := (k - 1) * k + (k - 1)

	for len(q) > 0 {
		cur := q[0]
		cd := d[0]
		// Dequeue
		q[0] = q[len(q) - 1]; pop(&q)
		d[0] = d[len(d) - 1]; pop(&d)

		cy, cx := cur / k, cur % k

		for dir in DIR {
			ny, nx := cy + dir[0], cx + dir[1]
			if ny < 0 || ny >= k || nx < 0 || nx >= k do continue

			idx := ny * k + nx
			if walls[idx] || visited[idx] do continue
			if idx == goal do return cd + 1

			visited[idx] = true
			append(&q, idx)
			append(&d, cd + 1)
		}
	}
	return -1
}

solve_region :: proc(region: string) -> (total: int) {
	lines := strings.split(strings.trim_space(region), "\n")
	defer delete(lines)

	h := len(lines)
	w := len(lines[0])
	k := h - 2
	n := (w - 1) / (k + 1)

	for i in 0 ..< n {
		left := i * (k + 1)

		walls := make([]bool, k * k)
		defer delete(walls)

		for dy in 0 ..< k do for dx in 0 ..< k {
			walls[dy * k + dx] = lines[1 + dy][left + 1 + dx] == '#'
		}

		total += shortest_path(k, walls)
	}

	return total
}

solve :: proc(input: string) -> int {
	regions := strings.split(strings.trim_space(input), "\n\n")
	defer delete(regions)

	result := 1
	for region in regions do result *= solve_region(region)
	return result
}

main :: proc() {
	start := time.now()

	result := solve(INPUT)
	fmt.printfln("Part 1: %d", result)

	fmt.printfln(
		"Elapsed: %.3f ms",
		time.duration_milliseconds(time.since(start)),
	)
}
