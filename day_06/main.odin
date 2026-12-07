package day_06

import "../utils"
import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"
import "core:testing"

Vec2 :: [2]int
Int_Set :: map[int]struct{}
Adj_List :: map[int]Int_Set

main :: proc() {
	file_s, err := utils.read_file("day_06/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	result := find_middle(file_s)
	fmt.println(result)

	part_two, ok := find_coords(file_s, {47, 30}, {29, 59}, {56, 35}, 2026)
	if !ok {
		fmt.eprintln("Failed to orient grid")
		return
	}
	fmt.println(part_two)
}

find_middle :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	light_map, side_len := build_grid(file_s)
	mid := side_len / 2
	return light_map[mid * side_len + mid]
}

find_coords :: proc(
	file_s: string,
	target_1, target_2, target_3: Vec2,
	target_id: int,
) -> (
	coord: Vec2,
	ok: bool,
) {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

	light_map, side_len := build_grid(file_s)

	local_1 := find_local_coord(light_map, side_len, 1) or_return
	local_2 := find_local_coord(light_map, side_len, 2) or_return
	local_3 := find_local_coord(light_map, side_len, 3) or_return
	local_target := find_local_coord(light_map, side_len, target_id) or_return

	for orient in 0 ..< 8 {
		offset := target_1 - transform(local_1, orient)
		if transform(local_2, orient) + offset == target_2 &&
		   transform(local_3, orient) + offset == target_3 {
			return transform(local_target, orient) + offset, true
		}
	}

	return {}, false
}

transform :: proc(p: Vec2, orient: int) -> Vec2 {
	switch orient {
	case 0:
		return {p.x, p.y}
	case 1:
		return {-p.y, p.x}
	case 2:
		return {-p.x, -p.y}
	case 3:
		return {p.y, -p.x}
	case 4:
		return {-p.x, p.y}
	case 5:
		return {-p.y, -p.x}
	case 6:
		return {p.x, -p.y}
	case 7:
		return {p.y, p.x}
	}
	return p
}

find_local_coord :: proc(light_map: []int, side_len: int, id: int) -> (Vec2, bool) {
	for val, idx in light_map {
		if val == id {
			return {idx % side_len, idx / side_len}, true
		}
	}
	return {}, false
}

build_grid :: proc(file_s: string) -> ([]int, int) {
	adj_list := build_adj_list(file_s)

	num_nodes := len(adj_list)
	side_len := int(math.round(math.sqrt(f64(num_nodes))))

	corner := 0
	for node, neighbours in adj_list {
		if len(neighbours) == 2 {
			corner = node
			break
		}
	}

	light_map := make([]int, side_len * side_len)
	placed := make(Int_Set)

	// Place (0, 0) and its two adjacent nodes at (1, 0) and (0, 1)
	light_map[0] = corner
	placed[corner] = {}

	corner_neighbors: [2]int
	idx := 0
	for n in adj_list[corner] {
		corner_neighbors[idx] = n
		idx += 1
	}

	light_map[1] = corner_neighbors[0]
	placed[corner_neighbors[0]] = {}

	light_map[side_len] = corner_neighbors[1]
	placed[corner_neighbors[1]] = {}

	// Fill top row (y = 0)
	for x in 2 ..< side_len {
		prev := light_map[x - 1]
		for candidate in adj_list[prev] {
			if candidate not_in placed && len(adj_list[candidate]) <= 3 {
				light_map[x] = candidate
				placed[candidate] = {}
				break
			}
		}
	}

	// Fill left column (x = 0)
	for y in 2 ..< side_len {
		prev := light_map[(y - 1) * side_len]
		for candidate in adj_list[prev] {
			if candidate not_in placed && len(adj_list[candidate]) <= 3 {
				light_map[y * side_len] = candidate
				placed[candidate] = {}
				break
			}
		}
	}

	// Fill remaining interior cells by common unplaced neighbor of left and top
	for y in 1 ..< side_len {
		for x in 1 ..< side_len {
			left := light_map[y * side_len + (x - 1)]
			top := light_map[(y - 1) * side_len + x]
			for candidate in adj_list[left] {
				if candidate not_in placed && candidate in adj_list[top] {
					light_map[y * side_len + x] = candidate
					placed[candidate] = {}
					break
				}
			}
		}
	}

	return light_map, side_len
}

build_adj_list :: proc(file_s: string) -> Adj_List {
	adj_list := make(Adj_List)

	it := file_s
	for line in strings.split_lines_iterator(&it) {
		line_trimmed := strings.trim_space(line)
		if len(line_trimmed) == 0 {
			continue
		}

		node_s, _, edges_s := strings.partition(line_trimmed, "-")

		node, ok := strconv.parse_int(node_s, 10)
		if !ok {
			fmt.println("Unable to parse node string: ", node_s)
		}

		for edge in strings.split_iterator(&edges_s, ",") {
			edge_node, edge_ok := strconv.parse_int(edge, 10)
			if !edge_ok {
				fmt.println("Unable to parse edge string: ", edge)
			}

			_, node_p, _, _ := map_entry(&adj_list, node)
			node_p[edge_node] = {}

			_, edge_p, _, _ := map_entry(&adj_list, edge_node)
			edge_p[node] = {}
		}
	}

	return adj_list
}

@(test)
find_middle_example_test :: proc(t: ^testing.T) {
	result := find_middle(`
		7-8
		6-9,8
		1-4,6
		5-7,6,2
		9-2,4
		3-1
		8-3
		`)
	testing.expect_value(t, result, 6)
}

@(test)
find_coords_example_test :: proc(t: ^testing.T) {
	result, ok := find_coords(
		`
		7-8
		6-9,8
		1-4,6
		5-7,6,2
		9-2,4
		3-1
		8-3
		`,
		{11, 20},
		{10, 22},
		{12, 20},
		7,
	)
	testing.expect(t, ok)
	testing.expect_value(t, result, Vec2{12, 22})
}
