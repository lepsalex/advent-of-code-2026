package day_template

import "../utils"

main :: proc() {
    defer free_all(context.temp_allocator)

    file_s, err := utils.read_file("day_01/data/input.txt")
    if err != nil {
        return
    }
}