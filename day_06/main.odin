package day_06

import "../utils"
import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"
import "core:testing"

main :: proc() {
	file_s, err := utils.read_file("day_06/data/input.txt")
	if err != nil {
		return
	}
	defer delete(file_s)

	result := find_middle(file_s)

	fmt.println(result)
}

find_middle :: proc(file_s: string) -> int {
	context.allocator = context.temp_allocator
	defer free_all(context.temp_allocator)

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
	placed := make(map[int]struct{})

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

	mid := side_len / 2
	return light_map[mid * side_len + mid]
}

build_adj_list :: proc(file_s: string) -> map[int]map[int]struct{} {
	adj_list := make(map[int]map[int]struct{})

	it := file_s
	for line in strings.split_lines_iterator(&it) {
		line_trimmed := strings.trim_space(line)
		if len(line_trimmed) == 0 {
			continue
		}

		split_line, err := strings.split(line_trimmed, "-")
		if err != nil {
			fmt.println("Error: ", err)
		}

		node, ok := strconv.parse_int(split_line[0])
		if !ok {
			fmt.println("Unable to parse node string: ", split_line[0])
		}

		for edge in strings.split_iterator(&split_line[1], ",") {
			edge_node, edge_ok := strconv.parse_int(edge)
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
