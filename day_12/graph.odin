package day_12

import "core:container/priority_queue"

INF :: 1 << 60

Edge        :: struct {
	to, weight: int,
}
Graph       :: distinct [][dynamic]Edge
Queue_Entry :: struct {
	node, distance: int,
}

queue_less :: proc(a, b: Queue_Entry) -> bool {
	return a.distance < b.distance
}

make_graph :: proc(node_count: int) -> Graph {
	return make(Graph, node_count)
}

delete_graph :: proc(graph: ^Graph) {
	for &edges in graph^ do delete(edges)
	delete(graph^)
}

door_node :: proc(child_index: int, door: Door) -> int {
	return child_index * 4 + int(door)
}

add_edge :: proc(graph: ^Graph, from, to, weight: int) {
	append(&graph[from], Edge{to, weight})
	append(&graph[to], Edge{from, weight})
}

build_recursive_graph :: proc(
	rooms: ^Rooms,
	room_index: int,
	child_distances: []Room_Distances,
) -> Graph {
	size := rooms.size
	template := rooms.recursive[room_index]
	graph := make_graph(size * size * 4)

	for y in 0 ..< size {
		for x in 0 ..< size {
			child := y * size + x
			child_room := find_room(rooms, template[child])
			distances := child_distances[child_room]

			for from in Door {
				for to in Door {
					if to <= from do continue
					weight := distances[from][to]
					if weight < 0 || weight >= INF do continue
					add_edge(
						&graph,
						door_node(child, from),
						door_node(child, to),
						weight,
					)
				}
			}

			if x < size - 1 do add_edge(&graph, door_node(child, .Right), door_node(child + 1, .Left), 1)
			if y < size - 1 do add_edge(&graph, door_node(child, .Bottom), door_node(child + size, .Top), 1)
		}
	}
	return graph
}

dijkstra :: proc(graph: ^Graph, start: int) -> []int {
	count := len(graph)
	distances := make([]int, count)
	for &distance in distances do distance = INF
	if start < 0 || start >= count do return distances

	queue: priority_queue.Priority_Queue(Queue_Entry)
	priority_queue.init(
		pq = &queue,
		less = queue_less,
		swap = priority_queue.default_swap_proc(Queue_Entry),
	)
	defer priority_queue.destroy(&queue)

	distances[start] = 0
	priority_queue.push(&queue, Queue_Entry{node = start, distance = 0})

	for priority_queue.len(queue) > 0 {
		current := priority_queue.pop(&queue)
		if current.distance != distances[current.node] do continue

		for edge in graph[current.node] {
			if edge.weight < 0 || current.distance > INF - edge.weight do continue
			next_distance := current.distance + edge.weight
			if next_distance < distances[edge.to] {
				distances[edge.to] = next_distance
				priority_queue.push(
					&queue,
					Queue_Entry{node = edge.to, distance = next_distance},
				)
			}
		}
	}
	return distances
}
