package day_12

DIR :: [][2]int{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}

find_door :: proc(grid: Mundane_Room, size: int, door: Door) -> int {
	switch door {
	case .Top: for x in 0 ..< size do if !grid[x] do return x
	case .Right: for y in 0 ..< size {
				index := y * size + size - 1
				if !grid[index] do return index
			}
	case .Bottom: for x in 0 ..< size {
				index := (size - 1) * size + x
				if !grid[index] do return index
			}
	case .Left: for y in 0 ..< size do if !grid[y * size] do return y * size
	}
	return -1
}

// Returns -1 for unreachable cells.
bfs :: proc(grid: Mundane_Room, size, start: int) -> []int {
	distances := make([]int, size * size)
	for &distance in distances do distance = -1
	if start < 0 || start >= len(grid) || grid[start] do return distances

	queue := make([dynamic]int, 0, size * size)
	defer delete(queue)
	append(&queue, start)
	distances[start] = 0

	for i in 0 ..< len(queue) {
		current := queue[i]
		x, y := current % size, current / size
		for dir in DIR {
			nx, ny := x + dir[0], y + dir[1]
			if nx < 0 || nx >= size || ny < 0 || ny >= size do continue
			neighbor := ny * size + nx
			if grid[neighbor] || distances[neighbor] != -1 do continue
			distances[neighbor] = distances[current] + 1
			append(&queue, neighbor)
		}
	}
	return distances
}

mundane_distances :: proc(grid: Mundane_Room, size: int) -> Room_Distances {
	result := Room_Distances{}
	doors: [Door]int
	for door in Door do doors[door] = find_door(grid, size, door)

	for door in Door {
		distances := bfs(grid, size, doors[door])
		for other in Door do result[door][other] = distances[doors[other]]
		delete(distances)
	}
	return result
}
