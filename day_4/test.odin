package day_4

import "core:testing"

@(test)
test_part_one :: proc(t: ^testing.T) {
	input := `
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
`
	expected := 16
	instructions := solve(input)
	testing.expectf(
		t,
		instructions == expected,
		"Expected %d, got %d",
		expected,
		instructions,
	)
}
