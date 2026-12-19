package day_12

outer_door_node :: proc(size: int, door: Door) -> int {
	middle := size / 2
	switch door {
	case .Top: return door_node(middle, .Top)
	case .Right: return door_node(middle * size + size - 1, .Right)
	case .Bottom: return door_node((size - 1) * size + middle, .Bottom)
	case .Left: return door_node(middle * size, .Left)
	}
	return -1
}

recursive_distances :: proc(
	rooms: ^Rooms,
	room_index: int,
	child_distances: []Room_Distances,
) -> Room_Distances {
	graph := build_recursive_graph(rooms, room_index, child_distances)
	defer delete_graph(&graph)

	result := Room_Distances{}
	for door in Door {
		start := outer_door_node(rooms.size, door)
		distances := dijkstra(&graph, start)
		for other in Door {
			end := outer_door_node(rooms.size, other)
			distance := distances[end]
			result[door][other] = -1 if distance == INF else distance
		}
		delete(distances)
	}
	return result
}

expand_distances :: proc(
	rooms: ^Rooms,
	previous: []Room_Distances,
) -> []Room_Distances {
	result := make([]Room_Distances, len(rooms.names))
	for i in 0 ..< len(result) do result[i] = recursive_distances(rooms, i, previous)
	return result
}
