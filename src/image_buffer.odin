package main

import stbi "vendor:stb/image"

Image_Buffer :: struct {
    data: []byte,
    width: i32,
    height: i32,
}

img_buf_make :: proc(width, height: i32, allocator := context.allocator) -> (buf: Image_Buffer) {
    buf.data = make([]byte, width * height * 3, allocator=allocator)
    buf.width = width
    buf.height = height
    return
}

img_buf_write_pixel :: #force_inline proc "contextless" (using buf: Image_Buffer, x, y: i32, color: Color3) {
    assert_contextless(x >= 0 && x < width)
    assert_contextless(y >= 0 && y < height)
    data[3*x + y * 3*width + 0] = byte(255.999 * color.r)
    data[3*x + y * 3*width + 1] = byte(255.999 * color.g)
    data[3*x + y * 3*width + 2] = byte(255.999 * color.b)
}

img_buf_save_to_png :: proc "contextless" (using buf: Image_Buffer, path: cstring) {
    ok := stbi.write_png(path, width, height, 3, raw_data(data[:]), 3 * width)
    assert_contextless(ok != 0)
}