package day_6

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/6.txt", string)

ANCHOR_COORDINATES :: [3][2]int{{47, 30}, {29, 59}, {56, 35}}
ID :: 2026

Graph :: struct {
	vertices: [dynamic]int,
	edges:    map[int][]int,
}

add_vertex :: proc(graph: ^Graph, id: int) {
	for vertex in graph.vertices do if vertex == id do return

	append(&graph.vertices, id)
	graph.edges[id] = make([]int, 0)
}

add_edge :: proc(graph: ^Graph, from, to: int) {
	add_vertex(graph, from)
	add_vertex(graph, to)

	neighbors := graph.edges[from]
	for neighbor in neighbors do if neighbor == to do return

	neighbor_count := len(neighbors)
	updated := make([]int, neighbor_count + 1)
	for i in 0 ..< neighbor_count do updated[i] = neighbors[i]
	updated[neighbor_count] = to
	delete(neighbors)
	graph.edges[from] = updated
}

parse_input :: proc(input: string) -> (graph: Graph) {
	lines := strings.split(input, "\n")
	defer delete(lines)
	graph.edges = make(map[int][]int)
	for line in lines {
		trimmed_line := strings.trim(line, " \t\r\n")
		if trimmed_line == "" do continue

		parts := strings.split(trimmed_line, "-")
		fmt.assertf(len(parts) == 2, "Invalid graph line: %s", trimmed_line)
		id, id_ok := strconv.parse_int(strings.trim(parts[0], " \t\r\n"))
		fmt.assertf(id_ok, "Invalid node ID in graph line: %s", trimmed_line)

		add_vertex(&graph, id)
		neighbors := strings.split(parts[1], ",")
		for neighbor_text in neighbors {
			neighbor, ok := strconv.parse_int(
				strings.trim(neighbor_text, " \t\r\n"),
			)
			fmt.assertf(
				ok,
				"Invalid neighbor ID in graph line: %s",
				trimmed_line,
			)
			add_edge(&graph, id, neighbor)
			add_edge(&graph, neighbor, id)
		}

		delete(neighbors)
		delete(parts)
	}
	return
}

delete_graph :: proc(graph: Graph) {
	for _, neighbors in graph.edges do delete(neighbors)
	delete(graph.edges)
	delete(graph.vertices)
}

bfs_distances :: proc(graph: Graph, start: int) -> (distances: map[int]int) {
	visited := make(map[int]bool)
	queue: [dynamic]int
	defer delete(visited)
	defer delete(queue)

	start_exists := false
	for vertex in graph.vertices do if vertex == start {
		start_exists = true
		break
	}
	fmt.assertf(start_exists, "Node %d is not in the graph", start)

	distances = make(map[int]int)
	visited[start] = true
	distances[start] = 0
	append(&queue, start)
	visited_count := 1

	for head := 0; head < len(queue); head += 1 {
		node := queue[head]
		distance := distances[node]

		for neighbor in graph.edges[node] do if !visited[neighbor] {
			visited[neighbor] = true
			distances[neighbor] = distance + 1
			visited_count += 1
			append(&queue, neighbor)
		}
	}

	fmt.assertf(
		visited_count == len(graph.vertices),
		"Graph is disconnected from node %d",
		start,
	)
	return
}

bfs_eccentricity :: proc(graph: Graph, start: int) -> int {
	distances := bfs_distances(graph, start)
	defer delete(distances)

	eccentricity := 0
	for _, distance in distances {
		if distance > eccentricity do eccentricity = distance
	}
	return eccentricity
}

part_one :: proc(input: string) -> (middle_id: int) {
	id_graph := parse_input(input)
	defer delete_graph(id_graph)

	smallest_eccentricity := -1
	for id in id_graph.vertices {
		eccentricity := bfs_eccentricity(id_graph, id)
		if smallest_eccentricity == -1 ||
		   eccentricity < smallest_eccentricity {
			smallest_eccentricity = eccentricity
			middle_id = id
		}
	}

	return middle_id
}

grid_coordinate_from_corners :: proc(
	id, side: int,
	from_origin, from_x_corner, from_y_corner: map[int]int,
) -> [2]int {
	x_numerator := from_origin[id] - from_x_corner[id] + side - 1
	y_numerator := from_origin[id] - from_y_corner[id] + side - 1
	fmt.assertf(
		x_numerator % 2 == 0 && y_numerator % 2 == 0,
		"Could not derive grid coordinate for node %d",
		id,
	)

	coordinate := [2]int{x_numerator / 2, y_numerator / 2}
	fmt.assertf(
		coordinate[0] >= 0 &&
		coordinate[0] < side &&
		coordinate[1] >= 0 &&
		coordinate[1] < side,
		"Derived invalid grid coordinate for node %d",
		id,
	)
	return coordinate
}

transform_grid_coordinate :: proc(
	point: [2]int,
	side, orientation: int,
) -> [2]int {
	x, y := point[0], point[1]
	switch orientation {
	case 0: return [2]int{x, y}
	case 1: return [2]int{side - 1 - y, x}
	case 2: return [2]int{side - 1 - x, side - 1 - y}
	case 3: return [2]int{y, side - 1 - x}
	case 4: return [2]int{side - 1 - x, y}
	case 5: return [2]int{x, side - 1 - y}
	case 6: return [2]int{y, x}
	case 7: return [2]int{side - 1 - y, side - 1 - x}
	}
	return point
}

grid_positions :: proc(
	graph: Graph,
) -> (
	positions: map[int][2]int,
	side: int,
) {
	side = 1
	for side * side < len(graph.vertices) do side += 1
	fmt.assertf(
		side * side == len(graph.vertices),
		"Grid does not contain a square number of lights",
	)

	corners: [dynamic]int
	for vertex in graph.vertices {
		if len(graph.edges[vertex]) == 2 do append(&corners, vertex)
	}
	fmt.assertf(
		len(corners) == 4,
		"Expected four grid corners, found %d",
		len(corners),
	)

	origin_corner := corners[0]
	from_origin := bfs_distances(graph, origin_corner)

	x_corner, y_corner := -1, -1
	opposite_corner_found := false
	for corner in corners {
		if corner == origin_corner do continue
		distance := from_origin[corner]
		if distance == side - 1 {
			if x_corner < 0 {
				x_corner = corner
			} else {
				y_corner = corner
			}
		} else if distance == 2 * (side - 1) {
			opposite_corner_found = true
		}
	}
	fmt.assertf(
		x_corner >= 0 && y_corner >= 0 && opposite_corner_found,
		"Could not identify adjacent grid corners",
	)

	from_x_corner := bfs_distances(graph, x_corner)
	from_y_corner := bfs_distances(graph, y_corner)

	positions = make(map[int][2]int)
	for id in graph.vertices {
		positions[id] = grid_coordinate_from_corners(
			id,
			side,
			from_origin,
			from_x_corner,
			from_y_corner,
		)
	}

	defer {
		delete(corners)
		delete(from_origin)
		delete(from_x_corner)
		delete(from_y_corner)
	}
	return
}

position_exists :: proc(positions: map[int][2]int, id: int) -> bool {
	for vertex in positions do if vertex == id do return true
	return false
}

locate :: proc(
	positions: map[int][2]int,
	pins: [3][2]int,
	target: int,
	side: int,
) -> [2]int {
	anchor_ids := [3]int{1, 2, 3}
	for anchor_id in anchor_ids {
		fmt.assertf(
			position_exists(positions, anchor_id),
			"Anchor node %d is not in the graph",
			anchor_id,
		)
	}
	fmt.assertf(
		position_exists(positions, target),
		"Target node %d is not in the graph",
		target,
	)

	matching_coordinate: [2]int
	match_count := 0
	for orientation in 0 ..< 8 {
		transformed_first_anchor := transform_grid_coordinate(
			positions[anchor_ids[0]],
			side,
			orientation,
		)
		shift := [2]int {
			pins[0][0] - transformed_first_anchor[0],
			pins[0][1] - transformed_first_anchor[1],
		}

		matches := true
		for i in 1 ..< len(anchor_ids) {
			transformed_anchor := transform_grid_coordinate(
				positions[anchor_ids[i]],
				side,
				orientation,
			)
			if transformed_anchor[0] + shift[0] != pins[i][0] ||
			   transformed_anchor[1] + shift[1] != pins[i][1] {
				matches = false
				break
			}
		}
		if !matches do continue

		transformed_target := transform_grid_coordinate(
			positions[target],
			side,
			orientation,
		)
		matching_coordinate = [2]int {
			transformed_target[0] + shift[0],
			transformed_target[1] + shift[1],
		}
		match_count += 1
	}

	fmt.assertf(
		match_count == 1,
		"Expected one grid orientation, found %d",
		match_count,
	)
	return matching_coordinate
}

part_two :: proc(input: string, anchors: [3][2]int, id: int) -> [2]int {
	graph := parse_input(input)
	positions, side := grid_positions(graph)
	defer delete_graph(graph)
	defer delete(positions)
	return locate(positions, anchors, id, side)
}

main :: proc() {
	start_time := time.now()

	fmt.printfln("Part 1: %d", part_one(INPUT))

	part_two_coordinates := part_two(INPUT, ANCHOR_COORDINATES, ID)
	fmt.printfln(
		"Part 2: (%d, %d)",
		part_two_coordinates[0],
		part_two_coordinates[1],
	)

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
