#+feature dynamic-literals
package day_02

import "../utils"
import fmt "core:fmt"
import "core:slice"
import "core:testing"

path_idx := map[u8]int{
    'r' = 6,
    'o' = 1,
    'y' = 2,
    'g' = 3,
    'b' = 4,
    'v' = 5,
}

path_length := 6

main :: proc() {
    defer free_all(context.temp_allocator)

    file_s, err := utils.read_file("day_02/data/input.txt")
    if err != nil {
        return
    }

    total := calculate_total_distance(file_s)
    fmt.println(total)

    longest_total := calculate_longest_total_distance(file_s)
    fmt.println(longest_total)
}

calculate_longest_total_distance :: proc (program: string) -> int {
// sort in reverse index order to get max distance
    chars := slice.clone(transmute([]u8) program)

    slice.sort_by(chars, proc(a, b: u8) -> bool {
        a_idx := path_idx[a]
        b_idx := path_idx[b]

        return a_idx > b_idx
    })

    total := 0

    for idx := 0; idx < len(chars); idx += 1 {
        start := 0 if idx == 0 else chars[idx - 1]
        end := chars[idx]
        distance := calculate_distance(start, end)
        total += distance
    }

    return total
}

calculate_total_distance :: proc (program: string) -> int {
    total := 0

    for idx := 0; idx < len(program); idx += 1 {
        start := 0 if idx == 0 else program[idx - 1]
        end := program[idx]
        distance := calculate_distance(start, end)
        total += distance
    }

    return total
}

calculate_distance :: proc (start: u8, end: u8) -> int {
    start := path_idx[start]
    end := path_idx[end]

    distance := (end - start + path_length) % path_length

    return distance if distance > 0 else path_length
}

@(test)
basic_one :: proc(t: ^testing.T) {
    total := calculate_total_distance("roygbv")
    testing.expect_value(t, total, 11)
}

@(test)
basic_two :: proc(t: ^testing.T) {
    total := calculate_total_distance("vbgyor")
    testing.expect_value(t, total, 30)
}

@(test)
basic_three :: proc(t: ^testing.T) {
    total := calculate_total_distance("vvvvvv")
    testing.expect_value(t, total, 35)
}

@(test)
part_two_one :: proc(t: ^testing.T) {
    total := calculate_longest_total_distance("vrvbvg")
    testing.expect_value(t, total, 33)
}

@(test)
part_two_two :: proc(t: ^testing.T) {
    total := calculate_longest_total_distance("groovyyoyo")
    testing.expect_value(t, total, 55)
}

@(test)
part_two_three :: proc(t: ^testing.T) {
    total := calculate_longest_total_distance("roygbvroygbvroygbv")
    testing.expect_value(t, total, 103)
}