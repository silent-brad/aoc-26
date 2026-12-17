package day_10

import "core:strings"

heap_push :: proc(heap: ^Min_Heap, node: A_Star_Node) {
	append(heap, node)

	i := len(heap^) - 1

	for i > 0 {
		parent := (i - 1) / 2

		if heap[parent].f <= heap[i].f do break

		heap[parent], heap[i] = heap[i], heap[parent]

		i = parent
	}
}

heap_pop :: proc(heap: ^Min_Heap) -> A_Star_Node {
	result := heap[0]
	last := pop(heap)

	if len(heap^) == 0 do return result

	heap[0] = last

	i := 0
	count := len(heap^)

	for {
		left := i * 2 + 1
		right := left + 1
		smallest := i

		if left < count && heap[left].f < heap[smallest].f do smallest = left
		if right < count && heap[right].f < heap[smallest].f do smallest = right
		if smallest == i do break

		heap[i], heap[smallest] = heap[smallest], heap[i]

		i = smallest
	}

	return result
}

/**
  * Reverse BFS: shortest distance from every reachable position
  * to the shelter.
  *
  * The grid is undirected, so reverse traversal is equivalent
  * to ordinary BFS starting at the shelter.
  */
compute_distances :: proc(transitions: [][4]int, goal: int) -> []int {
	count := len(transitions)

	distances := make([]int, count)

	for i in 0 ..< count do distances[i] = -1

	queue := make([dynamic]int, 0, count)
	defer delete(queue)

	append(&queue, goal)
	distances[goal] = 0

	head := 0

	for head < len(queue) {
		pos := queue[head]
		head += 1
		for dir_idx in 0 ..< 4 {
			next := transitions[pos][dir_idx]

			if distances[next] != -1 do continue

			distances[next] = distances[pos] + 1
			append(&queue, next)
		}
	}

	return distances
}

free_search_data :: proc(data: ^Search_Data) {
	for &robot in data.robots {
		delete(robot.transitions)
		delete(robot.distances)
		delete(robot.contributions)
	}

	delete(data.robots)
	data^ = Search_Data{}
}

// Build all robots and mixed-radix state encoding
build_search_data :: proc(
	lines: []string,
	k, n: int,
) -> (
	data: Search_Data,
	ok: bool,
) {
	data.robots = make([]Robot, n)

	state_count := 1
	max_int := max(int)

	for i in 0 ..< n {
		robot, valid := build_robot(lines, k, i)

		if !valid {
			free_search_data(&data)
			return Search_Data{}, false
		}

		robot.power = state_count

		// Protect against integer overflow.
		if state_count > max_int / robot.size {
			delete(robot.transitions)
			delete(robot.distances)
			free_search_data(&data)
			return Search_Data{}, false
		}

		state_count *= robot.size

		// Precompute contributions to encoded states.
		robot.contributions = make([][4]int, robot.size)

		for pos in 0 ..< robot.size do for dir_idx in 0 ..< 4 {
			robot.contributions[pos][dir_idx] = robot.transitions[pos][dir_idx] * robot.power
		}

		data.goal_state += robot.goal * robot.power
		data.robots[i] = robot
	}

	data.state_count = state_count

	return data, true
}

// Decode a mixed-radix state into robot positions
decode_state :: proc(state: int, robots: []Robot, positions: []int) {
	remaining := state

	for i in 0 ..< len(robots) {
		positions[i] = remaining % robots[i].size
		remaining /= robots[i].size
	}
}

// Apply one broadcast and calculate its A* heuristic
next_broadcast_state :: proc(
	data: ^Search_Data,
	positions: []int,
	dir_idx: int,
) -> (
	state, h: int,
) {
	for robot_idx in 0 ..< len(data.robots) {
		robot := &data.robots[robot_idx]
		pos := positions[robot_idx]

		next_pos := robot.transitions[pos][dir_idx]

		state += robot.contributions[pos][dir_idx]

		d := robot.distances[next_pos]

		if d > h do h = d
	}
	return
}

// A* search
a_star_search :: proc(data: ^Search_Data) -> int {
	if data.goal_state == 0 do return 0

	use_array := data.state_count <= MAX_ARRAY_STATES

	best_array: []int
	best_map: map[int]int

	if use_array {
		best_array = make([]int, data.state_count)

		for i in 0 ..< len(best_array) do best_array[i] = max(int)

		best_array[0] = 0
	} else {
		best_map = make(map[int]int)
		best_map[0] = 0
	}

	defer if use_array { delete(best_array) } else { delete(best_map) }

	heap := make(Min_Heap, 0, 1024)
	defer delete(heap)

	positions := make([]int, len(data.robots))
	defer delete(positions)

	// Calculate the initial heuristic.
	start_h := 0

	for &robot in data.robots do if robot.distances[0] > start_h {
		start_h = robot.distances[0]
	}

	heap_push(&heap, A_Star_Node {
		state = 0,
		g     = 0,
		f     = start_h,
	})

	for len(heap) > 0 {
		node := heap_pop(&heap)

		// Ignore outdated entries.
		if (use_array && node.g > best_array[node.state]) || (!use_array && node.g > best_map[node.state]) do continue

		// The first goal removed from the heap is optimal.
		if node.state == data.goal_state do return node.g

		decode_state(node.state, data.robots, positions)

		for dir_idx in 0 ..< 4 {
			next_state, next_h := next_broadcast_state(
				data,
				positions,
				dir_idx,
			)

			if next_state == node.state do continue

			next_g := node.g + 1

			if use_array {
				if next_g >= best_array[next_state] do continue

				best_array[next_state] = next_g
			} else {
				previous, found := best_map[next_state]

				if found && next_g >= previous do continue

				best_map[next_state] = next_g
			}

			heap_push(&heap, A_Star_Node {
				state = next_state,
				g     = next_g,
				f     = next_g + next_h,
			})
		}
	}

	return -1
}

// Build one robot's compact movement representation
build_robot :: proc(
	lines: []string,
	k, robot_idx: int,
) -> (
	robot: Robot,
	ok: bool,
) {
	base := k * k
	left := robot_idx * (k + 1)

	// -2 = wall, -1 = unvisited, >= 0 = compact ID
	ids := make([]int, base)
	defer delete(ids)

	for y in 0 ..< k do for x in 0 ..< k {
		pos := y * k + x
		ids[pos] = -2 if lines[y + 1][left + x + 1] == '#' else -1
	}

	// Starting position and shelter must be traversable.
	if ids[0] == -2 || ids[base - 1] == -2 do return Robot{}, false

	cells := make([dynamic]int, 0, base)
	defer delete(cells)

	append(&cells, 0)
	ids[0] = 0

	// Flood-fill reachable cells.
	for head := 0; head < len(cells); head += 1 {
		pos := cells[head]
		y, x := pos / k, pos % k

		for dir in DIR {
			ny, nx := y + dir[0], x + dir[1]

			if ny < 0 || ny >= k || nx < 0 || nx >= k do continue

			next := ny * k + nx

			if ids[next] != -1 do continue

			ids[next] = len(cells)
			append(&cells, next)
		}
	}

	// Check whether the shelter is reachable.
	goal := ids[base - 1]
	if goal < 0 do return Robot{}, false

	robot.size = len(cells)
	robot.goal = goal
	robot.transitions = make([][4]int, robot.size)

	// Build compact movement transitions.
	for pos, compact_pos in cells {
		y, x := pos / k, pos % k

		for dir, dir_idx in DIR {
			ny, nx := y + dir[0], x + dir[1]
			next_id := compact_pos

			if ny >= 0 && ny < k && nx >= 0 && nx < k {
				next := ny * k + nx

				if ids[next] >= 0 do next_id = ids[next]
			}

			robot.transitions[compact_pos][dir_idx] = next_id
		}
	}

	robot.distances = compute_distances(robot.transitions, robot.goal)

	return robot, true
}

/**
  * A* heuristic.
  *
  * Every broadcast can move each robot at most one step.
  * Therefore, the number of remaining broadcasts must be at
  * least the maximum individual shortest-path distance.
  *
  * h(state) = max(distance[robot][position])
  */
heuristic :: proc(positions: []int, distances: [][]int) -> int {
	result := 0

	for robot in 0 ..< len(positions) {
		d := distances[robot][positions[robot]]
		if d > result do result = d
	}

	return result
}

solve_region_broadcast_mode :: proc(region: string) -> int {
	lines := strings.split(strings.trim_space(region), "\n")
	defer delete(lines)

	h, w := len(lines), len(lines[0])
	k := h - 2

	if k <= 0 do return -1

	n := (w - 1) / (k + 1)

	if n <= 0 do return -1

	data, ok := build_search_data(lines, k, n)
	if !ok do return -1
	defer free_search_data(&data)

	return a_star_search(&data)
}
