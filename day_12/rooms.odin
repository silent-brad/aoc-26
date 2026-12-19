package day_12

import "core:strings"
import "core:unicode/utf8"

Door           :: enum {
	Top,
	Right,
	Bottom,
	Left,
}
Room_Distances :: distinct [Door][Door]int
Recursive_Room :: distinct []rune
Mundane_Room   :: distinct []bool

Rooms :: struct {
	names:     []rune,
	recursive: []Recursive_Room,
	mundane:   []Mundane_Room,
	size:      int,
}

extract_room_name :: proc(s: string) -> rune {
	return utf8.rune_at(s, strings.index(s, "\"") + 1)
}

parse_rooms :: proc(input: string) -> Rooms {
	blocks := strings.split(strings.trim_space(input), "\n\n")
	defer delete(blocks)

	count := len(blocks) / 3
	rooms := Rooms {
		names     = make([]rune, count),
		recursive = make([]Recursive_Room, count),
		mundane   = make([]Mundane_Room, count),
		size      = strings.index(blocks[1], "\n"),
	}

	for i in 0 ..< count {
		room_string := blocks[i * 3]
		recursive := blocks[i * 3 + 1]
		mundane := blocks[i * 3 + 2]
		rooms.names[i] = extract_room_name(room_string)

		lines := strings.split(recursive, "\n")
		size := len(lines[0]) * len(lines)
		delete(lines)

		rooms.recursive[i] = make(Recursive_Room, size)
		rooms.mundane[i] = make(Mundane_Room, size)

		j := 0
		for symbol in recursive {
			if symbol == '\n' do continue
			rooms.recursive[i][j] = rune(symbol)
			j += 1
		}

		j = 0
		for symbol in mundane {
			if symbol == '\n' do continue
			rooms.mundane[i][j] = symbol == '#'
			j += 1
		}
	}
	return rooms
}

find_room :: proc(rooms: ^Rooms, name: rune) -> int {
	for room_name, i in rooms.names do if room_name == name do return i
	return -1
}

free_rooms :: proc(rooms: ^Rooms) {
	for room in rooms.recursive do delete(room)
	for room in rooms.mundane do delete(room)
	delete(rooms.names)
	delete(rooms.recursive)
	delete(rooms.mundane)
}
