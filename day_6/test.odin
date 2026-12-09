package day_6

import "core:testing"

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
	input := `
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
`
	expected := 6
	result := part_one(input)
	testing.expectf(
		t,
		result == expected,
		"Expected %d, got %d",
		expected,
		result,
	)
}
