package day_6

import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/6.txt", string)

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

bfs_eccentricity :: proc(graph: Graph, start: int) -> int {
	visited := make(map[int]bool)
	distances := make(map[int]int)
	queue: [dynamic]int
	defer {
		delete(visited)
		delete(distances)
		delete(queue)
	}

	visited[start] = true
	distances[start] = 0
	append(&queue, start)
	visited_count := 1
	eccentricity := 0

	for head := 0; head < len(queue); head += 1 {
		node := queue[head]
		distance := distances[node]
		if distance > eccentricity do eccentricity = distance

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

main :: proc() {
	start_time := time.now()

	fmt.printfln("Part 1: %d", part_one(INPUT))

	//fmt.printfln("Part 2: %d", part_two(INPUT))

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
