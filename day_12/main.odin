package day_12

import "core:fmt"
import "core:time"

INPUT :: #load("../inputs/12.txt", string)

solve :: proc(input: string) -> int {
	rooms := parse_rooms(input)
	defer free_rooms(&rooms)

	current := make([]Room_Distances, len(rooms.names))
	defer delete(current)
	for i in 0 ..< len(current) do current[i] = mundane_distances(rooms.mundane[i], rooms.size)

	// Initial recursive deployment plus eight expansions.
	for _ in 0 ..< 9 {
		next := expand_distances(&rooms, current)
		delete(current)
		current = next
	}

	t_index := find_room(&rooms, 'T')
	if t_index < 0 do return -1
	return current[t_index][.Left][.Right]
}

main :: proc() {
	start_time := time.now()

	location_id := solve(INPUT)
	fmt.printfln("Solution: %d", location_id)

	elapsed := time.since(start_time)
	fmt.printfln("Elapsed time: %.3f ms", time.duration_milliseconds(elapsed))
}
