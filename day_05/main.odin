package day_05

import "../utils"
import "core:fmt"
import "core:strings"
import "core:testing"

Command :: struct {
	num:        rune,
	num_target: rune,
	type:       Command_Type,
}

Command_Type :: enum {
	UNKNOWN,
	APPEND,
	MULT,
	DIV,
	REPLACE,
	OCT,
	BKSP,
}

main :: proc() {
	file_s, err := utils.read_file("day_05/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	result := press_buttons(file_s, 3)

	fmt.println(result)
}

press_buttons :: proc(file_s: string, max_presses: int) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	command_strings, err := strings.fields(strings.trim_space(file_s))
	if err != nil {
		fmt.println(err)
	}

	commands := parse_commands(command_strings)

	seen := make(map[int]struct{})
	current: [dynamic]Command
	explore(commands, max_presses, &current, &seen)

	total := 0
	for val in seen {
		total += val
	}

	return total
}

explore :: proc(
	commands: []Command,
	max_presses: int,
	current: ^[dynamic]Command,
	seen: ^map[int]struct{},
) {
	screen := apply_combo(current[:])
	seen[screen] = {}

	if len(current) == max_presses {
		return
	}

	for cmd in commands {
		append(current, cmd)
		explore(commands, max_presses, current, seen)
		pop(current)
	}
}

apply_combo :: proc(combo: []Command) -> int {
	screen := 0
	for cmd in combo {
		switch cmd.type {
		case .UNKNOWN:
		case .APPEND:
			screen = screen * 10 + int(cmd.num - '0')
		case .MULT:
			screen *= int(cmd.num - '0')
		case .DIV:
			divisor := int(cmd.num - '0')
			if divisor != 0 {
				screen /= divisor
			}
		case .REPLACE:
			from := int(cmd.num - '0')
			to := int(cmd.num_target - '0')
			if screen == 0 {
				if from == 0 {
					screen = to
				}
			} else {
				out := 0
				place := 1
				for tmp := screen; tmp > 0; tmp /= 10 {
					d := tmp % 10
					if d == from {
						d = to
					}
					out += d * place
					place *= 10
				}
				screen = out
			}
		case .OCT:
			out := 0
			place := 1
			for tmp := screen; tmp > 0; tmp /= 8 {
				out += (tmp % 8) * place
				place *= 10
			}
			screen = out
		case .BKSP:
			screen /= 10
		}
	}
	return screen
}

parse_commands :: proc(command_strings: []string) -> []Command {
	commands := make([]Command, len(command_strings))

	for cmd_s, idx in command_strings {
		type: Command_Type
		num: rune
		num_target: rune

		raw := cmd_s[1:len(cmd_s) - 1]

		if raw == "oct" {
			type = .OCT
		} else if raw == "bksp" {
			type = .BKSP
		} else if raw[0] == '*' {
			type = .MULT
			num = rune(raw[1])
		} else if raw[0] == '/' {
			type = .DIV
			num = rune(raw[1])
		} else if before, match, after := strings.partition(raw, "->"); match == "->" {
			type = .REPLACE
			num = rune(before[0])
			num_target = rune(after[0])
		} else {
			type = .APPEND
			num = rune(raw[0])
		}

		commands[idx] = Command{num, num_target, type}
	}

	return commands
}

@(test)
example_test :: proc(t: ^testing.T) {
	result := press_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]", 3)
	testing.expect_value(t, result, 4268)
}
