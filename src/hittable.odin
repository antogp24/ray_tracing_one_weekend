package main

import "core:fmt"
import "core:math"
import "core:container/small_array"


// Hit_Info
// ------------------------------------------------------------------- //

Hit_Info :: struct {
    point: Point3,
    normal: Vec3,
    t: f64,
    front_face: bool,
}

hit_info_set_face_normal :: proc(
    hit_info: ^Hit_Info,
    ray: Ray,
    outward_normal: Vec3)
{
    hit_info.front_face = dot(ray.direction, outward_normal) < 0
    hit_info.normal = outward_normal if hit_info.front_face else -outward_normal
}

// Hittable
// ------------------------------------------------------------------- //

Hittable :: union {
    Sphere,
}

// Hittable_List
// ------------------------------------------------------------------- //

Hittable_List :: [dynamic]Hittable

hit :: proc(
    hittable_list: Hittable_List,
    ray: Ray,
    t_min, t_max: f64) -> Maybe(Hit_Info)
{
    hit_anything: Maybe(Hit_Info) = nil
    closest_so_far := t_max

    for hittable in hittable_list {
        info: Hit_Info = ---
        did_hit:  bool = ---
        switch object in hittable {
            case Sphere: info, did_hit = sphere_hit(object, ray, t_min, t_max).?
            case: did_hit = false
        }
        if did_hit {
            closest_so_far = info.t
            hit_anything = info
        }
    }

    return hit_anything
}

// Sphere
// ------------------------------------------------------------------- //

Sphere :: struct {
    center: Vec3,
    radius: f64,
}

sphere_hit :: #force_inline proc(
    sphere: Sphere,
    ray: Ray,
    t_min, t_max: f64) -> Maybe(Hit_Info)
{
    oc := sphere.center - ray.origin
    a := dot(ray.direction, ray.direction)
    b := dot(-2 * ray.direction, oc)
    c := dot(oc, oc) - sphere.radius * sphere.radius

    discriminant := b * b - 4 * a * c
    if discriminant < 0 do return nil
    sqrt_d := math.sqrt(discriminant)

    t := (-b - sqrt_d) / (2 * a)
    if (t <= t_min || t >= t_max) {
        t = (-b + sqrt_d) / (2 * a)
        if t <= t_min || t >= t_max do return nil
    }

    info := Hit_Info{t=t, point=ray_at(ray, t)}
    outward_normal := (info.point - sphere.center) / sphere.radius
    hit_info_set_face_normal(&info, ray, outward_normal)
    return info
}