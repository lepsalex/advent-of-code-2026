package day_08

import "../utils"
import "core:fmt"
import "core:math"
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

	part_two_result := part_two(file_s)
	defer delete(part_two_result)
	fmt.println(part_two_result)
}

part_one :: proc(file_s: string) -> string {
	seed, pass_start, pass_len := parse_input(file_s)
	return compute_pass(seed, pass_start, pass_len)
}

part_two :: proc(file_s: string) -> string {
	seed, pass_start, pass_len := parse_input(file_s)
	pass_start += 100_000_000_000_000

	result := make([]u8, pass_len)

	// we can find the step at which the password starts writing and
	// then use that to find the position of each starting char in seed

	for i in 0 ..< pass_len {
		// trace each target position backward until it lands inside seed
		p := (pass_start - 1) + i

		for p >= len(seed) {
			// find step k whose appended block contains p (triangular sum: k*(k+1)/2)
			k := int(math.sqrt(f64(2 * (p - len(seed)))))

			// nudge k to fix any float rounding off-by-one
			for k * (k + 1) > 2 * (p - len(seed)) {
				k -= 1
			}
			for (k + 1) * (k + 2) <= 2 * (p - len(seed)) {
				k += 1
			}

			// map p back to the earlier index step k copied it from (in reverse)
			start := len(seed) + k * (k + 1) / 2
			offset := p - start
			p = 2 * k - offset
		}

		result[i] = seed[p]
	}

	return string(result)
}

parse_input :: proc(file_s: string) -> (seed: string, pass_start: int, pass_len: int) {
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

	return seed, pass_start, pass_len
}

compute_pass :: proc(seed: string, pass_start: int, pass_len: int) -> string {
	min_pass_len := pass_start + pass_len
	pass := slice.to_dynamic(transmute([]u8)seed)
	defer delete(pass)

	idx := 0
	for len(pass) <= min_pass_len {
		// can't use #reverse or for..in loops here due to mutating pass in place
		for i := 2 * idx; i >= idx; i -= 1 {
			append(&pass, pass[i])
		}

		idx += 1
	}

	return strings.clone(string(pass[pass_start - 1:pass_start + pass_len - 1]))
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
