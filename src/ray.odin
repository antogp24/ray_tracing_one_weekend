package main

Ray :: struct {
    origin: Point3,
    direction: Vec3,
}

ray_at :: proc(using ray: Ray, t: f64) -> Vec3 {
    return origin + t * direction
}