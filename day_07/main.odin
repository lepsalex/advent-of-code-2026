package day_07

import "../utils"
import "core:fmt"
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

	part_two_loc, found_two := locate_node("X", node_map)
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
