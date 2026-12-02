package utils

import "core:os"
import "core:strings"

read_file :: proc(filepath: string, allocator := context.allocator) -> (res: string, err: os.Error) {
    data := os.read_entire_file(filepath, allocator) or_return
    data_s := strings.trim_space(string(data))
    return data_s, nil
}