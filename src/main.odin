package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:math/linalg"
import "core:math"
import "core:time"

main :: proc() {
    OUTPUT_PATH  :: "output.png"

    // Setting up camera with Virtual Display.
    cam := camera_make(image_width=400, aspect_ratio=16./9.)

    // Setting up World of Hittable Objects.
    world := Hittable_List{
        Sphere{ center={0,-100.5,-1}, radius=100, },
        Sphere{ center={0,0,-1},      radius=0.5, },
    }

    // Creating the image buffer of RGB pixels.
    img_buf := img_buf_make(cam.image_width, cam.image_height)
    defer delete(img_buf.data)

    // Rendering the image to the buffer of pixels.
    start_time := time.now()
    camera_render(cam, world, img_buf)
    render_time := time.since(start_time)

    // Saving the image to disk.
    start_time = time.now()
    img_buf_save_to_png(img_buf, OUTPUT_PATH)
    saving_time := time.since(start_time)

    // Timing results.
    fmt.printfln(`Done saving image to '%s'.`, OUTPUT_PATH)
    fmt.printfln(`Took %v to render the image.`, render_time)
    fmt.printfln(`Took %v to save to disk.`, saving_time)
}