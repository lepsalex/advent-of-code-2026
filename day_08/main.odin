package day_08

import "../utils"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

main :: proc() {
	file_s, err := utils.read_file("day_08/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	result := part_one(file_s)
	defer delete(result)

	fmt.println(result)
}

part_one :: proc(file_s: string, allocator := context.allocator) -> string {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	seed: string
	pass_start: int
	pass_len: int

	it := file_s
	for line in strings.split_lines_iterator(&it) {
		line_trimmed := strings.trim_space(line)

		if len(line_trimmed) == 0 {
			continue
		}

		label, _, subject := strings.partition(line_trimmed, ": ")

		switch label {
		case "Seed":
			seed = subject
		case "Password start":
			pass_start, _ = strconv.parse_int(subject, 10)
		case "Password length":
			pass_len, _ = strconv.parse_int(subject, 10)
		}
	}

	min_pass_len := pass_start + pass_len
	pass := slice.to_dynamic(transmute([]u8)seed)

	idx := 0
	for len(pass) <= min_pass_len {
		// can't use #reverse or for..in loops here due to mutating pass in place
		for i := 2 * idx; i >= idx; i -= 1 {
			append(&pass, pass[i])
		}

		idx += 1
	}

	return strings.clone(string(pass[pass_start - 1:pass_start + pass_len - 1]), allocator)
}

part_two :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	return 0
}

@(test)
part_one_test :: proc(t: ^testing.T) {
	result := part_one(`
		Seed: abcde
		Password start: 60
		Password length: 8
		`)
	defer delete(result)
	testing.expect_value(t, result, "dceacbed")
}

@(test)
part_two_test :: proc(t: ^testing.T) {
	result := part_two("test")
	testing.expect_value(t, result, 0)
}
