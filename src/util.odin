package main

import "core:math/linalg"
import "core:math/rand"
import "core:math"

Vec2   :: [2]f64
Vec3   :: [3]f64
Point3 :: Vec3
Color3 :: Vec3

infinity : f64 : 1e5000  // Infinity constant.
dot :: linalg.vector_dot // N-dimentional vector dot product.

rand_vec3 :: #force_inline proc() -> Vec3 {
    return {rand.float64(), rand.float64(), rand.float64()}
}

rand_unit_vec3 :: #force_inline proc() -> (result: Vec3) {
    for {
        p := rand_vec3()
        len_sq := linalg.length2(p)
        if len_sq > 1e-160 && len_sq <= 1 {
            return p / math.sqrt(len_sq)
        }
    }
}

rand_vec3_on_hemisphere :: proc(normal: Vec3) -> Vec3 {
    unit := rand_unit_vec3()
    if dot(unit, normal) > 0 do return  unit
    else                     do return -unit
}

rand_vec3_range :: #force_inline proc(low, high: f64) -> Vec3 {
    return {
        rand.float64_range(low, high),
        rand.float64_range(low, high),
        rand.float64_range(low, high),
    }
}