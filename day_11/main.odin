package day_11

import "core:fmt"
import "core:strconv"
import "core:time"

INPUT :: #load("../inputs/11.txt", string)

HARD_COPY_OF_PI :: 2026

parse_int :: proc(s: string) -> int {
	num, ok := strconv.parse_int(s)
	fmt.assertf(ok, "Failed to parse integer: %s", num)
	return num
}

main :: proc() {
	start_time := time.now()

	location_id := part_one(INPUT)
	fmt.printfln("Part 1: %d", location_id)

	location_ids := part_two(INPUT)
	fmt.printfln("Part 2: %d", location_ids)

	elapsed := time.since(start_time)
	fmt.printfln("Elapsed time: %.3f ms", time.duration_milliseconds(elapsed))
}
