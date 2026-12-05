package day_04

import "../utils"
import "core:fmt"
import "core:strings"
import "core:testing"

main :: proc() {
	file_s, err := utils.read_file("day_04/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	part_one_total := 0

	it := file_s
	for line in strings.split_lines_iterator(&it) {
		result := shortest_pattern_len(line)
		part_one_total += result
	}

	fmt.println(part_one_total)

	part_two_s, was_allocation := strings.remove_all(file_s, "\n")
	if was_allocation {
		defer delete(part_two_s)
	}

	result_two := shortest_pattern_len(part_two_s)

	fmt.println(result_two)
}

shortest_pattern_len :: proc(line: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	if len(line) <= 1 {
		return len(line)
	}

	outer: for k in 1 ..= len(line) {
		slots := make([]u8, k)

		for i in 0 ..< len(line) {
			char := line[i]
			if char == '?' {
				continue
			}

			slot := i % k
			if slots[slot] == 0 {
				slots[slot] = char
			} else if slots[slot] != char {
				continue outer // conflict: try next k
			}
		}

		return k
	}

	return len(line)
}

@(test)
test_basic_one :: proc(t: ^testing.T) {
	result := shortest_pattern_len("rgbrgbrgbr")
	testing.expect_value(t, result, 3)
}

@(test)
test_basic_two :: proc(t: ^testing.T) {
	result := shortest_pattern_len("?rv")
	testing.expect_value(t, result, 2)
}

@(test)
test_basic_three :: proc(t: ^testing.T) {
	result := shortest_pattern_len("o??v???y")
	testing.expect_value(t, result, 5)
}

@(test)
test_basic_four :: proc(t: ^testing.T) {
	result := shortest_pattern_len("??bg?v??")
	testing.expect_value(t, result, 4)
}

@(test)
test_basic_five :: proc(t: ^testing.T) {
	result := shortest_pattern_len("??b?????")
	testing.expect_value(t, result, 1)
}

@(test)
test_basic_six :: proc(t: ^testing.T) {
	result := shortest_pattern_len("???")
	testing.expect_value(t, result, 1)
}
