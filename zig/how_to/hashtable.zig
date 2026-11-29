const std = @import("std");
const print = std.debug.print;

// allocates memroy for the email

const User = struct {
    allocator: std.mem.Allocator,
    id: usize,
    email: []u8,
    fn init(allocator: std.mem.Allocator, id: usize, email: []const u8) !User {
        return .{
            .allocator = allocator,
            .id = id,
            .email = try allocator.dupe(u8, email),
        };
    }
    fn deinit(self: *User) void {
        self.allocator.free(self.email);
    }
};

// uses a hash map internally to store User mapped to their IDs.
const UserData = struct {
    map: std.AutoHashMap(usize, User),
    fn init(allocator: std.mem.Allocator) UserData {
        return .{ .map = std.AutoHashMap(usize, User).init(allocator) };
    }
    fn deinit(self: *UserData) void {
        self.map.deinit();
    }

    fn put(self: *UserData, user: User) !void {
        try self.map.put(user.id, user);
    }
    fn get(self: UserData, id: usize) ?User {
        return (self.map.get(id));
    }

    fn del(self: *UserData, id: usize) ?User {
        return if (self.map.fetchRemove(id)) |kv| kv.value else null;
    }
};

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();
    var users = UserData.init(allocator);
    defer users.deinit();

    // adding some entries.

    var jeff = try User.init(allocator, 1, "jeff@foo.ami");
    defer jeff.deinit();
    try users.put(jeff);

    var alice = try User.init(allocator, 2, "alice@foo.ami");
    defer alice.deinit();
    try users.put(alice);

    var bob = try User.init(allocator, 3, "bob@foo.ami");
    defer bob.deinit();
    try users.put(bob);

    // get some entries.
    if (users.get(jeff.id)) |user| print("id: {}, email: {s}\n", .{ user.id, user.email });
    if (users.get(alice.id)) |user| print("id: {}, email: {s}\n", .{ user.id, user.email });
    // delete an entry
    _ = users.del(bob.id);
    if (users.get(bob.id)) |user| print("id: {}, email: {s}\n", .{ user.id, user.email });

    //entry count
    print("count: {}\n", .{users.map.count()});

    // check if entyr in map.
    print("contains alice? : {}\n", .{users.map.contains(alice.id)});

    // you can iterate over entries, keys, or values.
    var entry_iter = users.map.iterator();
    while (entry_iter.next()) |entry| {
        print("id: {}, email: {s}\n", .{ entry.key_ptr.*, entry.value_ptr.*.email });
    }
    // you can get an existing entry or add it if not there.
    const gopr = try users.map.getOrPut(bob.id);
    if (!gopr.found_existing) gopr.value_ptr.* = bob;
    print("contains bob? : {}\n", .{users.map.contains(bob.id)});

    // if you need a set of unique items, you can create a
    // Set in zig
    var primes = std.AutoHashMap(usize, void).init(allocator);
    defer primes.deinit();

    // add some primes
    try primes.put(5, {});
    try primes.put(5, {});
    try primes.put(7, {});
    try primes.put(7, {});

    var primes_itr = primes.iterator();
    print("primes:\n", .{});
    while (primes_itr.next()) |prime| print("{} ", .{prime.key_ptr.*});
    print("\ncount : {}\n", .{primes.count()});
    print("contains 5? : {}\n", .{primes.contains(5)});
}
