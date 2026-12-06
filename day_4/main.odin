package day_4

import "core:fmt"
import "core:strings"
import "core:time"

INPUT :: #load("../inputs/4.txt", string)

part_one :: proc(input: string) -> int {
	input := strings.trim_space(input)
	lines := strings.split(input, "\n")
	defer delete(lines)
	total_instruction_count := 0
	for line in lines do total_instruction_count += minimum_instructions(line)
	return total_instruction_count
}

part_two :: proc(input: string) -> int {
	barcode_lines := strings.split(strings.trim_space(input), "\n")
	defer delete(barcode_lines)
	barcode := strings.join(barcode_lines, "")
	defer delete(barcode)
	return minimum_instructions(barcode)
}

minimum_instructions :: proc(barcode: string) -> int {
	n := len(barcode)
	if n == 0 do return 0

	slot_colors := make([]u8, n)
	defer delete(slot_colors)

	slot_assigned := make([]u64, (n + 63) / 64)
	defer delete(slot_assigned)

	for p in 1 ..= n {
		active_words := (p + 63) / 64
		for i in 0 ..< active_words do slot_assigned[i] = 0
		valid := true

		for i in 0 ..< n {
			color := barcode[i]
			if color == '?' do continue

			slot := i % p
			word := slot / 64
			mask := u64(1) << u64(slot % 64)
			if slot_assigned[word] & mask != 0 {
				if slot_colors[slot] != color {
					valid = false
					break
				}
			} else {
				slot_colors[slot] = color
				slot_assigned[word] |= mask
			}
		}

		if valid do return p
	}
	return n
}

main :: proc() {
	start_time := time.now()

	fmt.printfln("Part 1: %d", part_one(INPUT))

	fmt.printfln("Part 2: %d", part_two(INPUT))

	elapsed := time.since(start_time)
	fmt.printfln(
		"Part 1 and 2 took: %.3f ms",
		time.duration_milliseconds(elapsed),
	)
}
