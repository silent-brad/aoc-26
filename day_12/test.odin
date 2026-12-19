package day_12

import "core:testing"

EXAMPLE_INPUT :: `
Room "T":

92tt9
2929t
TTt2T
ttt29
99t9t

##.##
##..#
..#..
#...#
##.##


Room "t":

t9tt9
9t2tt
t9t9t
tt22t
9tt29

##.##
##..#
..#..
#..##
##.##


Room "9":

92229
ttt9t
t2ttt
t9t29
9tt9t

##.##
###.#
..#..
#.###
##.##


Room "2":

92299
222t2
222t2
9t222
29229

##.##
#..##
..#..
##..#
##.##
`

// Free all nested allocations produced by parse_rooms.
free_test_rooms :: proc(rooms: ^Rooms) {
	for room in rooms.recursive do delete(room)
	for room in rooms.mundane do delete(room)
	delete(rooms.names)
	delete(rooms.recursive)
	delete(rooms.mundane)
}

@(test)
test_parse_rooms :: proc(t: ^testing.T) {
	rooms := parse_rooms(EXAMPLE_INPUT)
	defer free_test_rooms(&rooms)

	testing.expect_value(t, len(rooms.names), 4)
	testing.expect_value(t, rooms.size, 5)

	room_names := []rune{'T', 't', '9', '2'}
	for name in room_names {
		index := find_room(&rooms, name)
		testing.expect(t, index >= 0)
		if index < 0 do continue
		testing.expect_value(t, len(rooms.recursive[index]), 25)
		testing.expect_value(t, len(rooms.mundane[index]), 25)
	}

	index := find_room(&rooms, 'T')
	if index < 0 do return
	expected := "92tt92929tTTt2Tttt2999t9t"
	for symbol, i in expected {
		testing.expect_value(t, rooms.recursive[index][i], rune(symbol))
	}
	testing.expect_value(t, rooms.mundane[index][0], true)
	testing.expect_value(t, rooms.mundane[index][2], false)
	testing.expect_value(t, rooms.mundane[index][12], true)
}

@(test)
test_find_doors :: proc(t: ^testing.T) {
	rooms := parse_rooms(EXAMPLE_INPUT)
	defer free_test_rooms(&rooms)

	for room in rooms.mundane {
		testing.expect_value(t, find_door(room, rooms.size, .Top), 2)
		testing.expect_value(t, find_door(room, rooms.size, .Right), 14)
		testing.expect_value(t, find_door(room, rooms.size, .Bottom), 22)
		testing.expect_value(t, find_door(room, rooms.size, .Left), 10)
	}
}

@(test)
test_mundane_bfs :: proc(t: ^testing.T) {
	rooms := parse_rooms(EXAMPLE_INPUT)
	defer free_test_rooms(&rooms)

	index := find_room(&rooms, 'T')
	if index < 0 do return
	grid := rooms.mundane[index]
	distances := bfs(grid, rooms.size, 10)
	defer delete(distances)

	testing.expect_value(t, distances[10], 0)
	testing.expect_value(t, distances[0], -1)
	testing.expect_value(t, distances[14], 6)
	testing.expect_value(t, distances[22], 4)
	testing.expect_value(t, distances[2], 8)
}

@(test)
test_mundane_distances :: proc(t: ^testing.T) {
	rooms := parse_rooms(EXAMPLE_INPUT)
	defer free_test_rooms(&rooms)

	index := find_room(&rooms, 'T')
	if index < 0 do return
	d := mundane_distances(rooms.mundane[index], rooms.size)
	testing.expect_value(t, d[.Left][.Right], 6)
	testing.expect_value(t, d[.Left][.Bottom], 4)
	testing.expect_value(t, d[.Left][.Top], 8)
	testing.expect_value(t, d[.Top][.Left], d[.Left][.Top])
	testing.expect_value(t, d[.Top][.Top], 0)
}

@(test)
test_dijkstra :: proc(t: ^testing.T) {
	graph := make(Graph, 4)
	defer {
		for edges in graph do delete(edges)
		delete(graph)
	}
	add_edge(&graph, 0, 1, 8)
	add_edge(&graph, 0, 2, 3)
	add_edge(&graph, 2, 1, 2)
	add_edge(&graph, 1, 3, 4)

	distances := dijkstra(&graph, 0)
	defer delete(distances)
	testing.expect_value(t, distances[0], 0)
	testing.expect_value(t, distances[1], 5)
	testing.expect_value(t, distances[2], 3)
	testing.expect_value(t, distances[3], 9)
}

@(test)
test_part_one_example :: proc(t: ^testing.T) {
	testing.expect_value(t, part_one(EXAMPLE_INPUT), 19_472_200)
}
