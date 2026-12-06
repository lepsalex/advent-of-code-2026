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

	result := some_proc(file_s)

	fmt.println(result)
}

some_proc :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	return 0
}

@(test)
some_test :: proc(t: ^testing.T) {
	result := some_proc("test")
	testing.expect_value(t, result, 0)
}
