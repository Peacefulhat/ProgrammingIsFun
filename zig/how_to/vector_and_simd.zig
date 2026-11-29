const std = @import("std");
const print = std.debug.print;
pub fn main() void {
    // vector in zig, specific structure that is capable of performing operations with simd capabilities.
    // vector items can only be booleans, integers, floats, or pointers, they are created with the
    // @Vector() builtin
    const bool_vector_a: @Vector(3, bool) = .{ true, false, true };
    const bool_vector_b: @Vector(3, bool) = .{ true, false, true };
    // relational operator
    const bool_vector_c = bool_vector_a == bool_vector_b;
    // index based accessing
    print("bool_vector: {}, type: {}, bool_vector_item: {}\n", .{ bool_vector_c, @TypeOf(bool_vector_c), bool_vector_c[0] });
    // arithmetic operaions
    const num_vector_a: @Vector(3, u8) = .{ 25, 26, 27 };
    const num_arr: [3]u8 = .{ 25, 26, 27 };
    const num_vector_b: @Vector(3, u8) = num_arr; // init vector with array, (array coercion init)
    const num_vector_c: @Vector(3, u8) = @splat(33); // init vector with default value.
    print("adding two vectors: {}\n", .{num_vector_a + num_vector_b + num_vector_c});

    // @reduce
    const bool_vector_d: @Vector(3, bool) = .{ true, false, true };
    print("{}", .{@reduce(.And, bool_vector_d)}); // performs logical and between elements of vector.
    // @shuffle, @select  read docs

}
