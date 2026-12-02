package utils

import "core:os"

read_file :: proc(filepath: string, allocator := context.allocator) -> (res: string, err: os.Error) {
    data := os.read_entire_file(filepath, allocator) or_return
    return string(data), nil
}