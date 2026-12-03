package day_03

import "../utils"
import "core:fmt"
import "core:slice"
import "core:strings"
import "core:testing"

X_Coord_Pair :: struct {
    left: int,
    right: int,
    distance: int,
}

Vec2 :: [2]int

main :: proc() {
    file_s, err := utils.read_file("day_03/data/input.txt")
    if err != nil {
        return
    }
    defer delete(file_s)

    part_one_result := count_squares(file_s)
    fmt.println(part_one_result)

    part_two_result := count_squares_part_two(file_s)
    fmt.println(part_two_result)
}

count_squares_part_two :: proc(input: string) -> int {
    context.allocator = context.temp_allocator
    defer free_all(context.temp_allocator)

    count := 0

    coords := extract_coords(input)

    for coord_left in coords {
        for coord_right in coords {
            if coord_left == coord_right {
                continue
            }

            edge := coord_right - coord_left
            perp := Vec2{ -edge.y, edge.x }

            if (coord_left + perp) in coords && (coord_right + perp) in coords {
                count += 1
            }
        }
    }

    return count / 4
}

extract_coords :: proc(input: string) -> map[Vec2]struct{
} {
    coords := make(map[Vec2]struct{
    })

    for line, y in strings.split_lines(input) {
        line_trimmed := strings.trim_space(line)

        for char, x in line_trimmed {
            if char != '#' {
                continue
            }

            coords[{ x, y }] = { }
        }
    }

    return coords
}

count_squares :: proc(input: string) -> int {
    context.allocator = context.temp_allocator
    defer free_all(context.temp_allocator)

    count := 0
    y_map := map_y(input)

    for y, x_coords in y_map {
        pairs := extract_pairs(x_coords[:])

        for pair in pairs {
            target_y := y + pair.distance
            target_x_coords, does_exist := y_map[target_y]
            if !does_exist {
                continue
            }

            if slice.contains(target_x_coords[:], pair.left) && slice.contains(target_x_coords[:], pair.right) {
                count += 1
            }
        }
    }

    return count
}

map_y :: proc(input: string) -> map[int][dynamic]int {
    y_map := make(map[int][dynamic]int)

    for line, y in strings.split_lines(input) {
        line_trimmed := strings.trim_space(line)

        for char, x in line_trimmed {
            if char != '#' {
                continue
            }

            _, x_vals, _, _ := map_entry(&y_map, y)
            append(x_vals, x)
        }
    }

    return y_map
}

extract_pairs :: proc(points: []int) -> [dynamic]X_Coord_Pair {
    if len(points) < 2 {
        return { }
    }

    pairs : [dynamic]X_Coord_Pair

    for l, idx in points[:len(points) - 1] {
        for r in points[idx + 1:] {
            distance := r - l

            append(&pairs, X_Coord_Pair{ l, r, distance })
        }
    }

    return pairs
}

@(test)
one_square_1 :: proc(t: ^testing.T) {
    input := `
    #...#
    .....
    .....
    .....
    #...#
    `

    result := count_squares(input)
    testing.expect_value(t, result, 1)
}

@(test)
one_square_2 :: proc(t: ^testing.T) {
    input := `
    .#..#
    .....
    .....
    .#..#
    .....
    `

    result := count_squares(input)
    testing.expect_value(t, result, 1)
}

@(test)
one_square_3 :: proc(t: ^testing.T) {
    input := `
    .....
    .....
    .##..
    .##..
    .....
    `

    result := count_squares(input)
    testing.expect_value(t, result, 1)
}

@(test)
one_square_4 :: proc(t: ^testing.T) {
    input := `
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
    `

    result := count_squares(input)
    testing.expect_value(t, result, 1)
}

@(test)
two_square_1 :: proc(t: ^testing.T) {
    input := `
    #..#
    .##.
    .##.
    #..#
    `

    result := count_squares(input)
    testing.expect_value(t, result, 2)
}

@(test)
two_square_2 :: proc(t: ^testing.T) {
    input := `
    #...#
    .....
    ..#.#
    .....
    #.#.#
    `

    result := count_squares(input)
    testing.expect_value(t, result, 2)
}

@(test)
two_square_3 :: proc(t: ^testing.T) {
    input := `
    #...#..
    .......
    ..#...#
    .......
    #...#..
    .......
    ..#...#
    `

    result := count_squares(input)
    testing.expect_value(t, result, 2)
}

@(test)
two_square_4 :: proc(t: ^testing.T) {
    input := `
    .##..
    .##.#
    .....
    #.##.
    ..##.
    `

    result := count_squares(input)
    testing.expect_value(t, result, 2)
}

@(test)
five_square :: proc(t: ^testing.T) {
    input := `
    #.#.#
    .....
    #.#.#
    .....
    #.#.#
    `

    result := count_squares(input)
    testing.expect_value(t, result, 5)
}

@(test)
thirty_square :: proc(t: ^testing.T) {
    input := `
    #####
    #####
    #####
    #####
    #####
    `

    result := count_squares(input)
    testing.expect_value(t, result, 30)
}

@(test)
part_two_one_square_1 :: proc(t: ^testing.T) {
    input := `
    #...#
    .....
    .....
    .....
    #...#
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 1)
}

@(test)
part_two_one_square_2 :: proc(t: ^testing.T) {
    input := `
    .#...
    ....#
    .....
    #....
    ...#.
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 1)
}

@(test)
part_two_one_square_3 :: proc(t: ^testing.T) {
    input := `
    ..#..
    .....
    #...#
    .....
    ..#..
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 1)
}

@(test)
part_two_one_square_4 :: proc(t: ^testing.T) {
    input := `
    ....#..
    .......
    #......
    .......
    ......#
    .......
    ..#....
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 1)
}

@(test)
part_two_six_square_1 :: proc(t: ^testing.T) {
    input := `
    #..#..#
    .......
    .......
    #..#..#
    .......
    .......
    #..#..#
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 6)
}

@(test)
part_two_six_square_2 :: proc(t: ^testing.T) {
    input := `
    ..#....
    ....#..
    .#....#
    ...#...
    #....#.
    ..#....
    ....#..
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 6)
}

@(test)
part_two_five_square :: proc(t: ^testing.T) {
    input := `
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 5)
}

@(test)
part_two_196_square :: proc(t: ^testing.T) {
    input := `
    #######
    #######
    #######
    #######
    #######
    #######
    #######
    `

    result := count_squares_part_two(input)
    testing.expect_value(t, result, 196)
}