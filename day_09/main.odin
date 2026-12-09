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

	part_two_result := part_two(file_s)
	fmt.println(part_two_result)
}

part_one :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	grid, width, height := parse_grid(file_s)
	deduce(grid, width, height, 0, false)
	return score_grid(grid, width, height)
}

part_two :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	grid, width, height := parse_grid(file_s)
	total_traces := 0
	for tile in grid {
		if tile != .Wall {
			total_traces += 1
		}
	}

	if solve_part_two(grid, width, height, total_traces) {
		return score_grid(grid, width, height)
	}
	return 0
}

// Compute the must-connect and cannot-connect direction sets for cell (x, y)
cell_constraints :: proc(grid: []Tile, width, height, x, y: int) -> (must: Dir_Set, cant: Dir_Set) {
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
	return must, cant
}

// Repeatedly deduce forced tiles; returns false if a contradiction or premature loop is found.
deduce :: proc(grid: []Tile, width, height, total_traces: int, check_loops: bool) -> bool {
	n := width * height
	comp_id: []int
	comp_size: [dynamic]int
	if check_loops {
		comp_id = make([]int, n)
	}

	for progress := true; progress; {
		progress = false

		// 1. Local must/cant deduction pass
		for y in 0 ..< height {
			for x in 0 ..< width {
				if grid[y * width + x] != .Unknown {
					continue
				}

				must, cant := cell_constraints(grid, width, height, x, y)

				if card(must) > 2 || card(cant) > 2 || (must & cant) != {} {
					return false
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

		if !check_loops {
			continue
		}

		// 2. Check for premature closed loops and forbid edges that would close one
		for i in 0 ..< n {
			comp_id[i] = -1
		}
		clear(&comp_size)

		// Label every connected component of known trace tiles
		queue: [dynamic]int
		for start in 0 ..< n {
			if grid[start] == .Unknown || grid[start] == .Wall || comp_id[start] != -1 {
				continue
			}

			cid := len(comp_size)
			clear(&queue)
			append(&queue, start)
			comp_id[start] = cid
			size := 0
			has_open_end := false

			for head := 0; head < len(queue); head += 1 {
				curr := queue[head]
				size += 1
				cx := curr % width
				cy := curr / width
				dirs := TILE_DIRS[grid[curr]]

				for dir in Dir {
					if dir not_in dirs {
						continue
					}
					nx := cx + DIR_OFFSET[dir].x
					ny := cy + DIR_OFFSET[dir].y
					if nx < 0 || nx >= width || ny < 0 || ny >= height {
						return false
					}
					nidx := ny * width + nx
					ntile := grid[nidx]
					if ntile == .Wall {
						return false
					}
					if ntile == .Unknown {
						has_open_end = true
						continue
					}
					if OPPOSITE[dir] not_in TILE_DIRS[ntile] {
						return false
					}
					if comp_id[nidx] == -1 {
						comp_id[nidx] = cid
						append(&queue, nidx)
					}
				}
			}

			// A closed loop with fewer than all trace tiles is illegal
			if !has_open_end && size < total_traces {
				return false
			}
			append(&comp_size, size)
		}

		// If two adjacent unknown cells both have a `must` stub from the same chain,
		// connecting them would close a premature loop -> forbid the edge between them.
		for y in 0 ..< height {
			for x in 0 ..< width {
				idx := y * width + x
				if grid[idx] != .Unknown {
					continue
				}

				must, cant := cell_constraints(grid, width, height, x, y)
				if card(must) != 1 {
					continue
				}

				// Find the component ID attached to this cell's single `must` stub
				my_comp := -1
				for dir in Dir {
					if dir in must {
						nx := x + DIR_OFFSET[dir].x
						ny := y + DIR_OFFSET[dir].y
						my_comp = comp_id[ny * width + nx]
						break
					}
				}
				if my_comp == -1 || comp_size[my_comp] + 2 >= total_traces {
					continue
				}

				// Check adjacent unknown neighbors for a `must` stub from the same component
				for dir in Dir {
					if dir in must || dir in cant {
						continue
					}
					nx := x + DIR_OFFSET[dir].x
					ny := y + DIR_OFFSET[dir].y
					if nx < 0 || nx >= width || ny < 0 || ny >= height {
						continue
					}
					if grid[ny * width + nx] != .Unknown {
						continue
					}

					nmust, _ := cell_constraints(grid, width, height, nx, ny)
					for ndir in Dir {
						if ndir in nmust {
							nnx := nx + DIR_OFFSET[ndir].x
							nny := ny + DIR_OFFSET[ndir].y
							if comp_id[nny * width + nnx] == my_comp {
								cant += {dir}
								break
							}
						}
					}
				}

				if card(cant) > 2 || (must & cant) != {} {
					return false
				}
				if card(cant) == 2 {
					grid[idx] = dirs_to_tile(ALL_DIRS - cant)
					progress = true
				}
			}
		}
	}

	return true
}

// Backtracking solver with constraint propagation (MRV: branch on most-constrained unknown tile)
solve_part_two :: proc(grid: []Tile, width, height, total_traces: int) -> bool {
	if !deduce(grid, width, height, total_traces, true) {
		return false
	}

	// Pick the unknown cell with the fewest legal tile candidates
	best_idx := -1
	best_count := 7
	best_must: Dir_Set
	best_cant: Dir_Set

	for y in 0 ..< height {
		for x in 0 ..< width {
			idx := y * width + x
			if grid[idx] != .Unknown {
				continue
			}

			must, cant := cell_constraints(grid, width, height, x, y)
			count := 0
			for tile in Tile.Vertical ..= Tile.J {
				dirs := TILE_DIRS[tile]
				if (must <= dirs) && (cant & dirs == {}) {
					count += 1
				}
			}
			if count == 0 {
				return false
			}
			if count < best_count {
				best_count = count
				best_idx = idx
				best_must = must
				best_cant = cant
				if best_count == 2 {
					break
				}
			}
		}
		if best_count == 2 {
			break
		}
	}

	// No unknown tiles left and deduce verified no premature loops -> solved!
	if best_idx == -1 {
		return true
	}

	backup := make([]Tile, len(grid))
	copy(backup, grid)

	for tile in Tile.Vertical ..= Tile.J {
		dirs := TILE_DIRS[tile]
		if !((best_must <= dirs) && (best_cant & dirs == {})) {
			continue
		}

		copy(grid, backup)
		grid[best_idx] = tile
		if solve_part_two(grid, width, height, total_traces) {
			return true
		}
	}

	copy(grid, backup)
	return false
}

score_grid :: proc(grid: []Tile, width, height: int) -> int {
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
part_two_small_test :: proc(t: ^testing.T) {
	result := part_two(`
		...#..
		......
		F...F.
		L..7..
		......
		...#..
	`)
	testing.expect_value(t, result, 662985)
}

@(test)
part_two_large_test :: proc(t: ^testing.T) {
	result := part_two(`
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
	testing.expect_value(t, result, 2663193)
}
