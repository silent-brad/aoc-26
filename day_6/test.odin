package day_6

import "core:testing"

SAMPLE_INPUT :: `
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
`

@(test)
test_parse_input :: proc(t: ^testing.T) {
	graph := parse_input("7-8\n8-7\n6-9,8\n")
	defer delete_graph(graph)
	testing.expectf(
		t,
		len(graph.edges[7]) == 1 && graph.edges[7][0] == 8,
		"Node 7 neighbors were parsed incorrectly",
	)
	testing.expectf(
		t,
		len(graph.edges[6]) == 2 &&
		graph.edges[6][0] == 9 &&
		graph.edges[6][1] == 8,
		"Node 6 neighbors were parsed incorrectly",
	)
	testing.expectf(
		t,
		len(graph.edges[8]) == 2 &&
		graph.edges[8][0] == 7 &&
		graph.edges[8][1] == 6,
		"Connections were not made bidirectional or duplicate edges were added",
	)
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	expected := 6
	result := part_one(SAMPLE_INPUT)
	testing.expectf(
		t,
		result == expected,
		"Expected %d, got %d",
		expected,
		result,
	)
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	anchors: [3][2]int
	anchors[0] = [2]int{11, 20}
	anchors[1] = [2]int{10, 22}
	anchors[2] = [2]int{12, 20}

	expected := [2]int{12, 22}
	result := part_two(SAMPLE_INPUT, anchors, 7)
	testing.expectf(
		t,
		result == expected,
		"Expected coordinates (%d, %d), got (%d, %d)",
		expected[0],
		expected[1],
		result[0],
		result[1],
	)
}
