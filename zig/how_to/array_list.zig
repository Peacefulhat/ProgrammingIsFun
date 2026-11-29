const std = @import("std");
const print = std.debug.print;

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    errdefer _ = gpa.deinit();
    // create a new empty list; length = 0, capacity = 0.
    //    const list = std.ArrayList(u8).empty;
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa.allocator());
    //  for (0..10) |i| {
    //      const idx: u8 = @intCast(i);
    //      try list.append(gpa.allocator(), idx + 65);
    //  }
    printList(list);
    // array list can be used as a stack, no need to implement your own.

    // adding slice to the list
    try list.appendSlice(gpa.allocator(), "Hello,World");

    // remove element at index. commplixity O(N) because of shift of elements.
    //const comma = list.orderedRemove(5);
    //printList(list);
    //print("comma: {c}", .{comma});

    // if order doesn't matter O(1)
    const comma = list.swapRemove(5);
    printList(list);
    print("comma: {c}\n", .{comma});

    // arraylist is just a wrapper aroud the slice with some other functionality.
    list.items[5] = 'i';
    printList(list);
    var arraylist: std.ArrayList(i32) = try std.ArrayList(i32).initCapacity(gpa.allocator(), 23);
    defer arraylist.deinit(gpa.allocator());
    print("new list: {}\n", .{arraylist});

    // example function using an arraylist internally.
    const bytes = try gatherBytes(gpa.allocator(), "Hey, there!");
    defer gpa.allocator().free(bytes); // here are are freeing the slices of bytes which ownership was transfered here.
    print("bytes: {s}", .{bytes});
}

fn printList(list: std.ArrayList(u8)) void {

    // iterating over the list
    for (list.items) |list_item| {
        print("{c} ", .{list_item});
    }
    print("\n", .{});
    // with pop
    //while (list.items.len != 0) {
    //    print("{c}, ", .{list.pop().?});
    //}

}

fn gatherBytes(allocator: std.mem.Allocator, slice: []const u8) ![]u8 {
    var list = try std.ArrayList(u8).initCapacity(allocator, slice.len);
    defer list.deinit(allocator);
    for (slice) |byte| list.appendAssumeCapacity(byte);
    return try list.toOwnedSlice(allocator);
}
