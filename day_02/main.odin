#+feature dynamic-literals
package day_02

import "../utils"
import fmt "core:fmt"
import "core:testing"

path_idx := map[u8]int{
    'r' = 0,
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