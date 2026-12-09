package day_09

import "../utils"
import "core:fmt"
import "core:strings"
import "core:testing"

Dir :: enum {
	Up,
	Down,
	Left,
	Right,
}

Dir_Set :: bit_set[Dir]

ALL_DIRS :: Dir_Set{.Up, .Down, .Left, .Right}

@(rodata)
DIR_OFFSET := [Dir][2]int {
	.Up    = {0, -1},
	.Down  = {0, 1},
	.Left  = {-1, 0},
	.Right = {1, 0},
}

@(rodata)
OPPOSITE := [Dir]Dir {
	.Up    = .Down,
	.Down  = .Up,
	.Left  = .Right,
	.Right = .Left,
}

Tile :: enum {
	Unknown,
	Wall,
	Vertical,
	Horizontal,
	F,
	Seven,
	L,
	J,
}

@(rodata)
TILE_DIRS := [Tile]Dir_Set {
	.Unknown    = {},
	.Wall       = {},
	.Vertical   = {.Up, .Down},
	.Horizontal = {.Left, .Right},
	.F          = {.Down, .Right},
	.Seven      = {.Down, .Left},
	.L          = {.Up, .Right},
	.J          = {.Up, .Left},
}

@(rodata)
TILE_TIME := [Tile]int {
	.Unknown    = 0,
	.Wall       = 0,
	.Vertical   = 2,
	.Horizontal = 3,
	.F          = 5,
	.Seven      = 7,
	.L          = 11,
	.J          = 13,
}

main :: proc() {
	file_s, err := utils.read_file("day_09/data/input.txt")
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

	grid, width, height := parse_grid(file_s)

	// repeatedly deduce unknown tiles until a full pass makes no progress
	for progress := true; progress; {
		progress = false

		for y in 0 ..< height {
			for x in 0 ..< width {
				if grid[y * width + x] != .Unknown {
					continue
				}

				must: Dir_Set
				cant: Dir_Set

				for dir in Dir {
					nx := x + DIR_OFFSET[dir].x
					ny := y + DIR_OFFSET[dir].y

					if nx < 0 || nx >= width || ny < 0 || ny >= height {
						cant += {dir}
						continue
					}

					neighbor := grid[ny * width + nx]
					if neighbor == .Wall {
						cant += {dir}
					} else if neighbor != .Unknown {
						if OPPOSITE[dir] in TILE_DIRS[neighbor] {
							must += {dir}
						} else {
							cant += {dir}
						}
					}
				}

				deduced: Dir_Set
				if card(must) == 2 {
					deduced = must
				} else if card(cant) == 2 {
					deduced = ALL_DIRS - cant
				}

				if deduced != {} {
					grid[y * width + x] = dirs_to_tile(deduced)
					progress = true
				}
			}
		}
	}

	total := 0
	for y in 0 ..< height {
		for x in 0 ..< width {
			tile := grid[y * width + x]
			if tile == .Unknown || tile == .Wall {
				continue
			}
			pos_factor := 1 + y + 1000 * x
			total += TILE_TIME[tile] * pos_factor
		}
	}

	return total
}

parse_grid :: proc(file_s: string) -> (grid: []Tile, width: int, height: int) {
	lines: [dynamic]string
	it := file_s
	for line in strings.split_lines_iterator(&it) {
		trimmed := strings.trim_space(line)
		if len(trimmed) > 0 {
			append(&lines, trimmed)
		}
	}

	height = len(lines)
	if height == 0 {
		return nil, 0, 0
	}
	width = len(lines[0])
	grid = make([]Tile, width * height)

	for line, y in lines {
		for x in 0 ..< width {
			grid[y * width + x] = char_to_tile(line[x])
		}
	}

	return grid, width, height
}

char_to_tile :: proc(ch: u8) -> Tile {
	switch ch {
	case '#':
		return .Wall
	case '|':
		return .Vertical
	case '-':
		return .Horizontal
	case 'F':
		return .F
	case '7':
		return .Seven
	case 'L':
		return .L
	case 'J':
		return .J
	}
	return .Unknown
}

dirs_to_tile :: proc(dirs: Dir_Set) -> Tile {
	switch dirs {
	case {.Up, .Down}:
		return .Vertical
	case {.Left, .Right}:
		return .Horizontal
	case {.Down, .Right}:
		return .F
	case {.Down, .Left}:
		return .Seven
	case {.Up, .Right}:
		return .L
	case {.Up, .Left}:
		return .J
	}
	return .Unknown
}

part_two :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	return 0
}

@(test)
part_one_tiny_test :: proc(t: ^testing.T) {
	result := part_one(`
		F-7
		|#|
		L-J
	`)
	testing.expect_value(t, result, 50104)
}

@(test)
part_one_small_test :: proc(t: ^testing.T) {
	result := part_one(`
		...#..
		......
		F...F.
		L..7..
		......
		...#..
	`)
	testing.expect_value(t, result, 290521)
}

@(test)
part_one_large_test :: proc(t: ^testing.T) {
	result := part_one(`
		..........
		.|.F..|...
		..|....-..
		...L.F-..J
		L...#...-.
		.....-...|
		..7#L..|..
		|.........
		..||..-.-.
		..........
	`)
	testing.expect_value(t, result, 1853455)
}

@(test)
part_two_test :: proc(t: ^testing.T) {
	result := part_two("test")
	testing.expect_value(t, result, 0)
}
