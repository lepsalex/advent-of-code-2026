package day_07

import "../utils"
import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"
import "core:testing"

Vec2 :: [2]int

Node_Relative :: struct {
	from:     string,
	distance: Vec2,
}

Node_Mid :: struct {
	start: string,
	end:   string,
}

Node :: union {
	Vec2,
	Node_Relative,
	Node_Mid,
}

Node_Map :: map[string]Node

main :: proc() {
	file_s, err := utils.read_file("day_07/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	node_map := parse_nodes(file_s)
	defer delete(node_map)

	part_one_loc, found_one := locate_node("SHOVEL", node_map)
	if !found_one {
		fmt.println("Shovel not found!")
	}
	fmt.println(part_one_loc)

	part_two_loc, found_two := solve_linear("X", file_s)
	if !found_two {
		fmt.println("X not found!")
	}
	fmt.println(part_two_loc)
}

parse_nodes :: proc(file_s: string) -> Node_Map {
	node_map := make(Node_Map)

	it := file_s
	for line in strings.split_lines_iterator(&it) {
		line_trimmed := strings.trim_space(line)
		if len(line_trimmed) == 0 {
			continue
		}

		words := strings.fields(line_trimmed)
		defer delete(words)
		id := words[0]

		if words[3] == "from" {
			from := words[4]
			from_x_y := words[2]
			xs, _, ys := strings.partition(from_x_y, ",")
			x, _ := strconv.parse_int(xs, 10)
			y, _ := strconv.parse_int(ys, 10)

			node_map[id] = Node_Relative {
				from     = from,
				distance = {x, y},
			}
			continue
		}

		if words[2] == "between" {
			start := words[3]
			end := words[5]

			node_map[id] = Node_Mid {
				start = start,
				end   = end,
			}

			continue
		}

		known_x_y := words[3]
		xs, _, ys := strings.partition(known_x_y, ",")
		x, _ := strconv.parse_int(xs, 10)
		y, _ := strconv.parse_int(ys, 10)
		node_map[id] = Vec2{x, y}
	}

	return node_map
}

locate_node :: proc(id: string, node_map: Node_Map) -> (coord: Vec2, found: bool) {
	root := node_map[id]

	switch node in root {
	case Vec2:
		return node, true
	case Node_Relative:
		from := locate_node(node.from, node_map) or_return

		return from + node.distance, true
	case Node_Mid:
		start := locate_node(node.start, node_map) or_return
		end := locate_node(node.end, node_map) or_return
		mid_point := (end - start) / 2
		return start + mid_point, true
	}

	return {}, false
}

solve_linear :: proc(target_id: string, file_s: string) -> (Vec2, bool) {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	EPS :: 1e-9

	Equation :: struct {
		id:   string,
		node: Node,
	}

	equations: [dynamic]Equation
	col_of := make(map[string]int)

	it := file_s
	for line in strings.split_lines_iterator(&it) {
		line_trimmed := strings.trim_space(line)
		if len(line_trimmed) == 0 {
			continue
		}

		words := strings.fields(line_trimmed)
		id := words[0]
		if id not_in col_of {
			col_of[id] = len(col_of)
		}

		if words[3] == "from" {
			from := words[4]
			if from not_in col_of {
				col_of[from] = len(col_of)
			}
			xs, _, ys := strings.partition(words[2], ",")
			x, _ := strconv.parse_int(xs, 10)
			y, _ := strconv.parse_int(ys, 10)
			append(
				&equations,
				Equation{id = id, node = Node_Relative{from = from, distance = {x, y}}},
			)
			continue
		}

		if words[2] == "between" {
			start := words[3]
			end := words[5]
			if start not_in col_of {
				col_of[start] = len(col_of)
			}
			if end not_in col_of {
				col_of[end] = len(col_of)
			}
			append(&equations, Equation{id = id, node = Node_Mid{start = start, end = end}})
			continue
		}

		xs, _, ys := strings.partition(words[3], ",")
		x, _ := strconv.parse_int(xs, 10)
		y, _ := strconv.parse_int(ys, 10)
		append(&equations, Equation{id = id, node = Vec2{x, y}})
	}

	if target_id not_in col_of {
		return {}, false
	}

	num_vars := len(col_of)
	num_cols := num_vars + 2

	rows := make([][]f64, len(equations))
	for eq, row_idx in equations {
		row := make([]f64, num_cols)
		rows[row_idx] = row
		switch n in eq.node {
		case Vec2:
			row[col_of[eq.id]] = 1
			row[num_vars] = f64(n.x)
			row[num_vars + 1] = f64(n.y)
		case Node_Relative:
			row[col_of[eq.id]] = 1
			row[col_of[n.from]] = -1
			row[num_vars] = f64(n.distance.x)
			row[num_vars + 1] = f64(n.distance.y)
		case Node_Mid:
			row[col_of[eq.id]] = 2
			row[col_of[n.start]] = -1
			row[col_of[n.end]] = -1
		}
	}

	pivot_row := 0
	for col in 0 ..< num_vars {
		if pivot_row >= len(rows) {
			break
		}

		// 1. Find the row with the largest abs value in this column
		best_row := -1
		best_val := 0.0
		for r in pivot_row ..< len(rows) {
			abs_val := abs(rows[r][col])
			if abs_val > best_val {
				best_val = abs_val
				best_row = r
			}
		}

		if best_row == -1 || best_val < EPS {
			continue
		}

		// 2. Swap into pivot_row and normalize so rows[pivot_row][col] == 1.0
		rows[pivot_row], rows[best_row] = rows[best_row], rows[pivot_row]
		pivot_val := rows[pivot_row][col]
		for c in col ..< num_cols {
			rows[pivot_row][c] /= pivot_val
		}

		// 3. Zero out this column in every other row
		for r in 0 ..< len(rows) {
			if r == pivot_row {
				continue
			}

			factor := rows[r][col]
			if abs(factor) < EPS {
				continue
			}

			for c in col ..< num_cols {
				rows[r][c] -= factor * rows[pivot_row][c]
			}
		}

		pivot_row += 1
	}

	target_col := col_of[target_id]
	row_loop: for row in rows {
		// skip if not a pivot row for target_id
		if abs(row[target_col] - 1.0) > EPS {
			continue
		}

		for c in 0 ..< num_vars {
			if c == target_col {
				continue
			}

			if abs(row[c]) > EPS {
				continue row_loop
			}
		}

		return Vec2{int(math.round(row[num_vars])), int(math.round(row[num_vars + 1]))}, true
	}

	return {}, false
}

@(test)
part_one_test :: proc(t: ^testing.T) {
	node_map := parse_nodes(
		`
		A is at 10606,13707
		B is +17,-161 from A
		C is -91,+60 from D
		E is at 10379,13888
		G is +0,-0 from H
		SHOVEL is between F and C
		F is at 9960,13817
		D is between E and B
	`,
	)
	defer delete(node_map)

	result, found := locate_node("SHOVEL", node_map)
	testing.expect_value(t, found, true)
	testing.expect_value(t, result, {10185, 13797})
}

@(test)
part_one__linear_solve_test :: proc(t: ^testing.T) {
	result, found := solve_linear(
		"SHOVEL",
		`
		A is at 10606,13707
		B is +17,-161 from A
		C is -91,+60 from D
		E is at 10379,13888
		G is +0,-0 from H
		SHOVEL is between F and C
		F is at 9960,13817
		D is between E and B
	`,
	)
	testing.expect_value(t, found, true)
	testing.expect_value(t, result, {10185, 13797})
}
