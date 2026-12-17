package day_10

import "core:strings"

shortest_path :: proc(k: int, walls: []bool) -> int {
	visited := make([]bool, k * k)
	defer delete(visited)

	queue := make([dynamic]int, 0, 64)
	defer delete(queue)

	append(&queue, 0)
	visited[0] = true

	goal := k * k - 1
	if goal == 0 do return 0

	head, distance := 0, 0

	for head < len(queue) {
		level_end := len(queue)

		for head < level_end {
			pos := queue[head]
			head += 1

			y, x := pos / k, pos % k

			for dir in DIR {
				ny, nx := y + dir[0], x + dir[1]

				if ny < 0 || ny >= k || nx < 0 || nx >= k do continue

				next := ny * k + nx

				if walls[next] || visited[next] do continue

				if next == goal do return distance + 1

				visited[next] = true
				append(&queue, next)
			}
		}

		distance += 1
	}

	return -1
}

solve_region :: proc(region: string) -> (total: int) {
	lines := strings.split(strings.trim_space(region), "\n")
	defer delete(lines)

	h, w := len(lines), len(lines[0])
	k := h - 2
	n := (w - 1) / (k + 1)

	for i in 0 ..< n {
		left := i * (k + 1)

		walls := make([]bool, k * k)

		for dy in 0 ..< k do for dx in 0 ..< k {
			walls[dy * k + dx] = lines[1 + dy][left + 1 + dx] == '#'
		}

		total += shortest_path(k, walls)
		delete(walls)
	}

	return total
}
