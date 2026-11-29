const std = @import("std");
const print = std.debug.print;

// interface , (to achieve polymorphism at runtime).
// tagged union interface
//const Stringer = union(enum) {
//    user: User,
//    animal: Animal,
//    fn toString(self: Stringer, buf: []u8) ![]u8 {
//        return switch (self) {
//            inline else => |it| it.toString(buf), // this like the dispatch of the toString implementation.
//        };
//    }
//};
//
//const User = struct {
//    name: []const u8,
//    email: []const u8,
//
//    fn toString(self: User, buf: []u8) ![]u8 {
//        return std.fmt.bufPrint(buf, "User(name: {[name]s}, email: {[email]s}", self);
//    }
//};
//
//const Animal = struct {
//    name: []const u8,
//    greeting: []const u8,
//
//    fn toString(self: Animal, buf: []u8) ![]u8 {
//        return std.fmt.bufPrint(buf, "{[name]s} says {[greeting]s}", self);
//    }
//};

const Stringer = struct {
    ptr: *anyopaque,
    toStringFn: *const fn (*anyopaque, []u8) anyerror![]u8,
    // you can have interface with more than one function .
    // usually you define vtable struct which contains the funciton pointers
    fn toString(self: Stringer, buf: []u8) anyerror![]u8 {
        return self.toStringFn(self.ptr, buf);
    }
};

const User = struct {
    name: []const u8,
    email: []const u8,

    fn toString(ptr: *anyopaque, buf: []u8) anyerror![]u8 {
        const self: *User = @ptrCast(@alignCast(ptr));
        return std.fmt.bufPrint(buf, "User(name: {[name]s}, email: {[email]s}", self.*);
    }

    fn stringer(self: *User) Stringer {
        return .{ .ptr = self, .toStringFn = User.toString };
    }
};

const Animal = struct {
    name: []const u8,
    greeting: []const u8,

    fn toString(ptr: *anyopaque, buf: []u8) anyerror![]u8 {
        const self: *Animal = @ptrCast(@alignCast(ptr));
        return std.fmt.bufPrint(buf, "{[name]s} says {[greeting]s}", self.*);
    }

    fn stringer(self: *Animal) Stringer {
        return .{ .ptr = self, .toStringFn = Animal.toString };
    }
};

fn printString(s: Stringer) !void {
    var buf: [256]u8 = undefined;
    const str = try s.toString(&buf);
    print("{s}\n", .{str});
}

pub fn main() !void {

    // tagged union interface

    // const bob = Stringer2{ .user = .{ .name = "Bob", .email = "bob@exmaple.com" } };
    // try printString(bob);
    // const donald = Stringer2{ .animal = .{
    //     .name = "Donald Duck",
    //     .greeting = "Quack!",
    // } };
    // try printString(donald);
    // print("\n", .{});

    // pointer cast interface
    var bob2: User = .{ .name = "Bob2", .email = "bob2@exmaple.com" };
    // to get the actual interface of this struct type we call stringer
    const bob_impl = bob2.stringer();
    try printString(bob_impl);

    var donald2: Animal = .{
        .name = "Donald Duck2",
        .greeting = "Quack2!",
    };
    const donald_impl = donald2.stringer();
    try printString(donald_impl);
}
