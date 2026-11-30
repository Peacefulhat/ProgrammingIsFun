const std = @import("std");
fn Bst(comptime T: type) type {
    return struct {
        const Node = struct {
            left: ?*Node,
            right: ?*Node,
            data: T,
            fn init(allocator: std.mem.Allocator, data: T) !*Node {
                const node = try allocator.create(Node);
                node.allocator = allocator;
                node.data = data;
                node.left = null;
                node.right = null;
                return (node);
            }

            fn deinit(self: *?Node, allocator: std.mem.Allocator) void { // post order travesal
                if (self == null) {
                    return;
                }
                deinit(self.left);
                deinit(self.right);
                allocator.destroy(self); // free memory
            }
        };
        allocator: std.mem.Allocator,
        root: ?*Node,
        const Self = @This();
        fn init(allocator: std.mem.allocator) !Self {
            return .{ .allocator = allocator, .root = null };
        }
        fn insertNode(self: Self, node: ?*Node) void {
            if (self.root == null) {
                self.root = node;
                return;
            }
            const temp_node = self.root; // do it form here
            _ = temp_node;
        }
    };
}

pub fn main() void {}
