package day_9

import "core:fmt"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/9.txt", string)

Tile :: enum {
	OBSTRUCTION,     // #
	DAMAGED,         // .
	VERTICAL,        // |
	HORIZONTAL,      // -
	BELOW_AND_RIGHT, // F
	BELOW_AND_LEFT,  // 7
	ABOVE_AND_RIGHT, // L
	ABOVE_AND_LEFT,  // J
}

TRACE_TIME :: [Tile]int {
	.OBSTRUCTION     = 0,
	.DAMAGED         = 0,
	.VERTICAL        = 2,
	.HORIZONTAL      = 3,
	.BELOW_AND_RIGHT = 5,
	.BELOW_AND_LEFT  = 7,
	.ABOVE_AND_RIGHT = 11,
	.ABOVE_AND_LEFT  = 13,
}

Circuit :: struct {
	tiles:  []Tile,
	length: int,
}

parse_input :: proc(input: string) -> Circuit {
	lines := strings.split(strings.trim_space(input), "\n")
	defer delete(lines)
	l := len(lines)
	fmt.assertf(
		l > 0 && len(lines[0]) == l,
		"Circuit must be a non-empty square",
	)
	circuit := Circuit{}
	circuit.tiles = make([]Tile, l * l)
	circuit.length = l
	for line, i in lines {
		fmt.assertf(
			len(line) == l,
			"Circuit row %d has width %d; expected %d",
			i,
			len(line),
			l,
		)
		for char, j in line {
			tile := Tile.OBSTRUCTION
			switch char {
			case '.': tile = Tile.DAMAGED
			case '|': tile = Tile.VERTICAL
			case '-': tile = Tile.HORIZONTAL
			case 'F': tile = Tile.BELOW_AND_RIGHT
			case '7': tile = Tile.BELOW_AND_LEFT
			case 'L': tile = Tile.ABOVE_AND_RIGHT
			case 'J': tile = Tile.ABOVE_AND_LEFT
			}
			circuit.tiles[i * l + j] = tile
		}
	}
	return circuit
}

TRACE_TILES :: [6]Tile {
	Tile.VERTICAL,
	Tile.HORIZONTAL,
	Tile.BELOW_AND_RIGHT,
	Tile.BELOW_AND_LEFT,
	Tile.ABOVE_AND_RIGHT,
	Tile.ABOVE_AND_LEFT,
}

ALL_TILES :: [7]Tile {
	Tile.OBSTRUCTION,
	Tile.VERTICAL,
	Tile.HORIZONTAL,
	Tile.BELOW_AND_RIGHT,
	Tile.BELOW_AND_LEFT,
	Tile.ABOVE_AND_RIGHT,
	Tile.ABOVE_AND_LEFT,
}

UP :: u8(1)
RIGHT :: u8(2)
DOWN :: u8(4)
LEFT :: u8(8)

tile_connections :: proc(tile: Tile) -> u8 {
	switch tile {
	case .VERTICAL: return UP | DOWN
	case .HORIZONTAL: return LEFT | RIGHT
	case .BELOW_AND_RIGHT: return DOWN | RIGHT
	case .BELOW_AND_LEFT: return DOWN | LEFT
	case .ABOVE_AND_RIGHT: return UP | RIGHT
	case .ABOVE_AND_LEFT: return UP | LEFT
	case .OBSTRUCTION, .DAMAGED: return 0
	}
	return 0
}

tile_candidate :: proc(tile: Tile) -> u16 {
	return u16(1) << u16(tile)
}

fill_in_circuit :: proc(circuit: Circuit) -> Circuit {
	n := circuit.length
	domains := make([]u16, n * n)
	defer delete(domains)

	for tile, i in circuit.tiles {
		if tile == .DAMAGED {
			for candidate in TRACE_TILES {
				domains[i] |= tile_candidate(candidate)
			}
		} else do domains[i] = tile_candidate(tile)
	}

	dx := [4]int{-1, 0, 1, 0}
	dy := [4]int{0, 1, 0, -1}
	direction := [4]u8{UP, RIGHT, DOWN, LEFT}
	opposite := [4]u8{DOWN, LEFT, UP, RIGHT}

	changed := true
	for changed {
		changed = false
		for x in 0 ..< n {
			for y in 0 ..< n {
				index := x * n + y
				old_domain := domains[index]
				new_domain := u16(0)

				neighbor_connects := [4]bool{}
				neighbor_does_not_connect := [4]bool{}
				for d in 0 ..< 4 {
					nx, ny := x + dx[d], y + dy[d]
					neighbor_domain := tile_candidate(.OBSTRUCTION)
					if nx >= 0 && nx < n && ny >= 0 && ny < n {
						neighbor_domain = domains[nx * n + ny]
					}

					for neighbor in ALL_TILES {
						if neighbor_domain & tile_candidate(neighbor) == 0 do continue
						if tile_connections(neighbor) & opposite[d] != 0 {
							neighbor_connects[d] = true
						} else do neighbor_does_not_connect[d] = true
					}
				}

				for candidate in ALL_TILES {
					candidate_bit := tile_candidate(candidate)
					if old_domain & candidate_bit == 0 do continue

					connections := tile_connections(candidate)
					is_supported := true
					for d in 0 ..< 4 {
						has_support := neighbor_does_not_connect[d]
						if connections & direction[d] != 0 {
							has_support = neighbor_connects[d]
						}
						if !has_support {
							is_supported = false
							break
						}
					}

					if is_supported do new_domain |= candidate_bit
				}

				if new_domain == 0 {
					fmt.assertf(
						false,
						"No valid tile at row %d, column %d",
						x,
						y,
					)
				}
				if new_domain != old_domain {
					domains[index] = new_domain
					changed = true
				}
			}
		}
	}

	new_circuit := Circuit {
		tiles  = make([]Tile, n * n),
		length = n,
	}
	for tile, i in circuit.tiles {
		domain := domains[i]
		if tile == .OBSTRUCTION {
			new_circuit.tiles[i] = tile
			continue
		}

		new_circuit.tiles[i] = .DAMAGED
		for candidate in TRACE_TILES do if domain == tile_candidate(candidate) {
			new_circuit.tiles[i] = candidate
			break
		}
	}
	return new_circuit
}

solve :: proc(input: string) -> int {
	circuit := parse_input(input)
	filled_circuit := fill_in_circuit(circuit)
	defer delete(circuit.tiles)
	defer delete(filled_circuit.tiles)

	trace_times := TRACE_TIME
	total_time := 0
	for tile, i in filled_circuit.tiles {
		base_time := trace_times[tile]
		if base_time == 0 do continue

		row, column := i / circuit.length, i % circuit.length
		position_factor := 1 + row + column * 1000
		total_time += base_time * position_factor
	}

	return total_time
}

main :: proc() {
	start_time := time.now()

	result := solve(INPUT)
	fmt.printfln("Part 1: %d", result)

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
