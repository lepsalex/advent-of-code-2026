package main

import "../utils"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

main :: proc() {
    file_s, err := utils.read_file("day_01/data/input.txt")
    if (err != nil) {
        return
    }
    defer delete(file_s)

    freq_map := make(map[int]int)
    defer delete(freq_map)

    it := file_s
    for line in strings.split_lines_iterator(&it) {
        id_s := strings.trim_space(line)
        id, ok := strconv.parse_int(id_s, 10)
        if !ok {
            fmt.eprintln("Invalid integer")
            return
        }
        freq_map[id] += 1
    }

    entries, alloc_err := slice.map_entries(freq_map)
    if alloc_err != nil {
        return
    }
    defer delete(entries)

    // sort desc
    slice.sort_by(entries, proc(a, b: slice.Map_Entry(int, int)) -> bool {
        return a.value > b.value
    })

    // get the most common answer
    max_product := 1
    for entry in entries[:3] {
        max_product *= entry.key
    }

    fmt.println(max_product)

    // get the least common answer
    min_product := 1
    for entry in entries[len(entries) - 3:] {
        min_product *= entry.key
    }

    fmt.println(min_product)
}