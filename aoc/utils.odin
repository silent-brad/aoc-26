package aoc

import "core:os"
import "core:strings"
import "core:fmt"

/*read_file :: proc(filepath: string, func: proc(line: string)) {
	data, err := os.read_entire_file_from_path(filepath, context.allocator)
	if err != nil {
		fmt.printfln("Failed to read file: %s", err)
		return
	}
	defer delete(data, context.allocator)

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		func(line)
	}
}*/
