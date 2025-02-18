package main

import "core:fmt"
import "core:os"
import "core:math/linalg"
import "core:math/rand"

Camera :: struct {
    using center: Point3,
    direction: Vec3,
    pixel00_pos: Point3,
    pixel_delta_u, pixel_delta_v: Vec3,
    aspect_ratio: f64,
    image_width, image_height: i32,
}

@(require_results)
camera_make :: proc(image_width: i32, aspect_ratio: f64) -> (cam: Camera) {
    cam.aspect_ratio = aspect_ratio
    cam.image_width = image_width

    // Calculate image height and ensure it's at least 1
    cam.image_height = i32(f64(image_width) / aspect_ratio)
    if cam.image_height < 1 do cam.image_height = 1

    // Camera
    focal_length    := 1.0
    viewport_height := 2.0
    viewport_width  := viewport_height * (cast(f64)cam.image_width / cast(f64)cam.image_height)
    cam.center       = Point3{0, 0, 0}

    // Calculate the vectors across the horizontal and down the vertical viewport edges
    viewport_u := Vec3{viewport_width, 0, 0}
    viewport_v := Vec3{0, -viewport_height, 0}

    // Calculate the horizontal and vertical delta vectors from pixel to pixel.
    cam.pixel_delta_u = viewport_u / cast(f64)cam.image_width
    cam.pixel_delta_v = viewport_v / cast(f64)cam.image_height

    // Calculate the location of the upper left pixel.
    viewport_upper_left := cam.center - Vec3{0, 0, focal_length} - viewport_u/2 - viewport_v/2
    cam.pixel00_pos      = viewport_upper_left + (cam.pixel_delta_u + cam.pixel_delta_v) / 2
    return cam
}

@(private="file")
print_progress_bar :: proc(progress, total: i32) {
    bar_width :: 20

    // Calculate percentage completion
    percentage := f64(progress) / f64(total)
    completed  := i32(percentage * bar_width)

    // Print the progress bar
    fmt.print("\r[")
    for i in i32(0)..<bar_width {
        if i < completed do fmt.print("=")
        else do             fmt.print(" ")
    }
    fmt.printf("] (%d/%d) %.2f%%", progress, total, percentage * 100)
    // _ = os.flush(os.stdout)
}

@(private="file", require_results)
make_random_offset :: #force_inline proc() -> Vec2 {
    // Returns the vector to a random point in the [-.5,-.5]-[+.5,+.5] unit square.
    return {rand.float64()-0.5, rand.float64()-0.5}
}

camera_render :: proc(cam: Camera, world: Hittable_List, image_buffer: Image_Buffer) {
    // Hoisted loop invariant variables.
    image_width, image_height := cam.image_width, cam.image_height
    du, dv                    := cam.pixel_delta_u, cam.pixel_delta_v
    p00                       := cam.pixel00_pos
    camera_center             := cam.center

    SAMPLES_PER_PIXEL :: 10
    SAMPLE_SCALE      :: 1.0 / SAMPLES_PER_PIXEL
    MAX_BOUNCE_DEPTH  :: 10

    print_progress_bar(0, image_height)
    for j in i32(0)..<image_height {
        for i in i32(0)..<image_width {
            pixel_color: Color3
            for sample in 0..<SAMPLES_PER_PIXEL {
                offset_pos   := Vec2{f64(i), f64(j)} + make_random_offset()
                pixel_center := p00 + (offset_pos.x * du) + (offset_pos.y * dv)
                ray          := Ray{origin=camera_center, direction=pixel_center-camera_center}
                pixel_color  += ray_color(ray, world, MAX_BOUNCE_DEPTH)
            }
            img_buf_write_pixel(image_buffer, i, j, SAMPLE_SCALE * pixel_color)
        }
        print_progress_bar(j+1, image_height)
    }
    fmt.println()
}

ray_color :: proc(ray: Ray, world: Hittable_List, bounces: int) -> Color3 {
    if bounces <= 0 do return {0, 0, 0}

    hit_info, did_hit := hit(world, ray, 0.001, infinity).?
    if did_hit {
        direction := rand_vec3_on_hemisphere(hit_info.normal)
        return 0.5*ray_color(Ray{hit_info.point, direction}, world, bounces-1)
    }
    unit_direction := linalg.normalize(ray.direction)
    a := (unit_direction.y + 1) / 2
    return (1 - a) * Color3{1, 1, 1} + a * Color3{.5, .7, 1}
}
