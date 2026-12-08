package day_5

import "core:testing"

@(test)
test_parse_command_examples :: proc(t: ^testing.T) {
	testing.expectf(t, parse_command(0, "9") == 9, "Appending to zero failed")
	testing.expectf(
		t,
		parse_command(12, "34") == 1234,
		"Appending digits failed",
	)
	testing.expectf(
		t,
		parse_command(123, "*11") == 1353,
		"Multiplication failed",
	)
	testing.expectf(t, parse_command(118, "/7") == 16, "Division failed")
	testing.expectf(
		t,
		parse_command(101, "1->8") == 808,
		"Digit replacement failed",
	)
	testing.expectf(
		t,
		parse_command(0, "0->8") == 8,
		"Zero replacement failed",
	)
	testing.expectf(
		t,
		parse_command(123, "4->8") == 123,
		"Nonexistent digit replacement failed",
	)
	testing.expectf(
		t,
		parse_command(123, "oct") == 173,
		"Octal conversion failed",
	)
	testing.expectf(
		t,
		parse_command(173, "oct") == 255,
		"Repeated octal conversion failed",
	)
	testing.expectf(t, parse_command(26, "bksp") == 2, "Backspace failed")
	testing.expectf(
		t,
		parse_command(5, "bksp") == 0,
		"Single-digit backspace failed",
	)
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	input := "[9] [*9] [/2] [1->9] [oct] [bksp]"
	expected := 4268
	testing.expectf(t, part_one(input) == expected, "Part one failed")
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	input := "[9] [*9] [/2] [1->9] [oct] [bksp]"
	expected := 35332647
	testing.expectf(t, part_two(input) == expected, "Part two failed")
}
