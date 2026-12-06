package day_05

import "../utils"
import "core:fmt"
import "core:strings"
import "core:testing"

Cmd_Append :: struct {
	digit: int,
}

Cmd_Mult :: struct {
	factor: int,
}

Cmd_Div :: struct {
	divisor: int,
}

Cmd_Replace :: struct {
	from: int,
	to:   int,
}

Cmd_Oct :: struct {}

Cmd_Bksp :: struct {}

Command :: union #no_nil {
	Cmd_Append,
	Cmd_Bksp,
	Cmd_Div,
	Cmd_Mult,
	Cmd_Oct,
	Cmd_Replace,
}

main :: proc() {
	file_s, err := utils.read_file("day_05/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	result := press_buttons(file_s, 3)
	fmt.println(result)

	result_part_two := press_buttons_part_two(file_s)
	fmt.println(result_part_two)
}

press_buttons_part_two :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	commands := parse_commands(file_s)

	visited: [10000]bool
	visited[0] = true

	worklist: [dynamic]int
	append(&worklist, 0)

	for len(worklist) > 0 {
		val := pop(&worklist)

		for cmd in commands {
			next_val := apply_command(val, cmd)

			if next_val >= 0 && next_val <= 9999 && !visited[next_val] {
				visited[next_val] = true
				append(&worklist, next_val)
			}
		}
	}

	total := 0

	for is_seen, num in visited {
		if is_seen {
			total += num
		}
	}

	return total
}

press_buttons :: proc(file_s: string, max_presses: int) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	commands := parse_commands(file_s)

	seen := make(map[int]struct{})
	explore(commands, 0, max_presses, &seen)

	total := 0
	for val in seen {
		total += val
	}

	return total
}

explore :: proc(commands: []Command, screen: int, presses_left: int, seen: ^map[int]struct{}) {
	seen[screen] = {}

	if presses_left == 0 {
		return
	}

	for cmd in commands {
		next_screen := apply_command(screen, cmd)
		explore(commands, next_screen, presses_left - 1, seen)
	}
}

apply_command :: proc(screen: int, cmd: Command) -> int {
	screen_out := screen

	switch c in cmd {
	case Cmd_Append:
		screen_out = screen_out * 10 + c.digit
	case Cmd_Mult:
		screen_out *= c.factor
	case Cmd_Div:
		if c.divisor != 0 {
			screen_out /= c.divisor
		}
	case Cmd_Replace:
		from := c.from
		to := c.to
		if screen_out == 0 {
			if from == 0 {
				screen_out = to
			}
		} else {
			out := 0
			place := 1
			for tmp := screen_out; tmp > 0; tmp /= 10 {
				d := tmp % 10
				if d == from {
					d = to
				}
				out += d * place
				place *= 10
			}
			screen_out = out
		}
	case Cmd_Oct:
		out := 0
		place := 1
		for tmp := screen_out; tmp > 0; tmp /= 8 {
			out += (tmp % 8) * place
			place *= 10
		}
		screen_out = out
	case Cmd_Bksp:
		screen_out /= 10
	}

	return screen_out
}

parse_commands :: proc(file_s: string) -> []Command {
	command_strings, err := strings.fields(strings.trim_space(file_s))
	if err != nil {
		fmt.println(err)
		return nil
	}

	commands := make([]Command, len(command_strings))

	for cmd_s, idx in command_strings {
		raw := cmd_s[1:len(cmd_s) - 1]

		if raw == "oct" {
			commands[idx] = Cmd_Oct{}
		} else if raw == "bksp" {
			commands[idx] = Cmd_Bksp{}
		} else if raw[0] == '*' {
			commands[idx] = Cmd_Mult {
				factor = int(raw[1] - '0'),
			}
		} else if raw[0] == '/' {
			commands[idx] = Cmd_Div {
				divisor = int(raw[1] - '0'),
			}
		} else if before, match, after := strings.partition(raw, "->"); match == "->" {
			commands[idx] = Cmd_Replace {
				from = int(before[0] - '0'),
				to   = int(after[0] - '0'),
			}
		} else {
			commands[idx] = Cmd_Append {
				digit = int(raw[0] - '0'),
			}
		}
	}

	return commands
}

@(test)
example_test :: proc(t: ^testing.T) {
	result := press_buttons("[9] [*9] [/2] [1->9] [oct] [bksp]", 3)
	testing.expect_value(t, result, 4268)
}

@(test)
part_two_example_test :: proc(t: ^testing.T) {
	result := press_buttons_part_two("[9] [*9] [/2] [1->9] [oct] [bksp]")
	testing.expect_value(t, result, 35332647)
}
