package day_template

import "../utils"
import fmt "core:fmt"
import "core:testing"

main :: proc() {
    defer free_all(context.temp_allocator)

    file_s, err := utils.read_file("day_01/data/input.txt")
    if err != nil {
        return
    }

    result := some_proc(file_s)

    fmt.println(result)
}

some_proc :: proc(file_s : string) -> int {
    return 0
}

@(test)
some_test :: proc(t: ^testing.T) {
    result := some_proc("test")
    testing.expect_value(t, result, 0)
}