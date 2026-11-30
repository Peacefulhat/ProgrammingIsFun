const std = @import("std");
const json = @import("json");
const print = std.debug.print;

pub fn main() !void {
    _ = try json.parse(void, "TODO");
}
