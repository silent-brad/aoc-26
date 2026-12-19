package day_12

import "core:fmt"
import "core:time"

INPUT :: #load("../inputs/12.txt", string)

main :: proc() {
	start_time := time.now()

	location_id := part_one(INPUT)
	fmt.printfln("Part 1: %d", location_id)

	elapsed := time.since(start_time)
	fmt.printfln("Elapsed time: %.3f ms", time.duration_milliseconds(elapsed))
}
