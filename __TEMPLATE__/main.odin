package day_00

import "../utils"
import "core:fmt"
import "core:testing"

main :: proc() {
	file_s, err := utils.read_file("day_00/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	result := part_one(file_s)

	fmt.println(result)
}

part_one :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	return 0
}

part_two :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	return 0
}

@(test)
part_one_test :: proc(t: ^testing.T) {
	result := part_one("test")
	testing.expect_value(t, result, 0)
}

@(test)
part_two_test :: proc(t: ^testing.T) {
	result := part_two("test")
	testing.expect_value(t, result, 0)
}
