const std = @import("std");

// i know this not the best bst implemetation, but im learning, so don't
// know much about this language idoms,
// as time passes may be i will wirte idomatic zig verison of this bst

fn Bst(comptime T: type) type {
    return struct {
        const Node = struct {
            left: ?*Node,
            right: ?*Node,
            data: T,
            const Self = @This();
            fn init(allocator: std.mem.Allocator, data: T) !*Node {
                const node = try allocator.create(Node);
                errdefer node;
                node.data = data;
                node.left = null;
                node.right = null;
                return (node);
            }

            fn deinit(self: ?*Node, allocator: std.mem.Allocator) void { // post order travesal
                // free a single node.
                allocator.destroy(self.?);
            }
        };

        allocator: std.mem.Allocator,
        root: ?*Node,
        const Self = @This();

        fn init(allocator: std.mem.Allocator, data: T) Self {
            return .{
                .allocator = allocator,
                .root = Node.init(allocator, data) catch null,
            };
        }

        fn createNode(self: Self, data: T) ?*Node {
            const node = Node.init(self.allocator, data) catch null;
            return (node);
        }

        fn insertNode(self: *Self, node: ?*Node) void {
            if (node == null) {
                return;
            }
            if (self.root == null) {
                self.root = node;
                return;
            }
            var temp_node: ?*Node = self.root;
            while (temp_node != null) {
                if (temp_node.?.data > node.?.data and temp_node.?.left == null) {
                    temp_node.?.left = node;
                    return;
                }

                if (temp_node.?.data > node.?.data) {
                    temp_node = temp_node.?.left;
                }
                if (temp_node.?.data < node.?.data and temp_node.?.right == null) {
                    temp_node.?.right = node;
                    return;
                }

                if (temp_node.?.data < node.?.data) {
                    temp_node = temp_node.?.right;
                }
            }
        }

        fn freeBstNode(allocator: std.mem.Allocator, root: ?*Node) void {
            if (root == null) {
                return;
            }
            freeBstNode(allocator, root.?.left);
            freeBstNode(allocator, root.?.right);
            Node.deinit(root, allocator);
        }
        fn deinit(self: *Self, root: ?*Node) void {
            if (root == null) {
                return;
            }
            freeBstNode(self.allocator, root);
            self.root = null; // reseting the root after freeing the memroy
        }

        fn printBst(self: Self, root: ?*const Node) void {
            if (root == null) {
                return;
            }
            std.debug.print("{},", .{root.?.data});
            printBst(self, root.?.left);
            printBst(self, root.?.right);
        }

        fn isTreeEmpty(self: Self) bool {
            return (self.root == null);
        }

        fn findNode(self: Self, data: T) ?*Node {
            if (self.isTreeEmpty()) {
                return null;
            }

            var temp_node: ?*Node = self.root;
            while (temp_node != null) {
                if (data == temp_node.?.data) {
                    return temp_node;
                }
                if (data < temp_node.?.data) {
                    temp_node = temp_node.?.left;
                } else {
                    temp_node = temp_node.?.right;
                }
            }
            return null;
        }

        fn height(root: ?*Node) i32 {
            if (root == null) {
                return -1;
            } else {
                const lheight = height(root.left);
                const rheight = height(root.right);
                if (lheight > rheight) {
                    return (lheight + 1);
                } else {
                    return (rheight + 1);
                }
            }
        }
    };
}

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    const allocator = gpa.allocator();
    const bst = Bst(i32);
    var number_bst = bst.init(allocator, 25);
    //    const node = number_bst.createNode(3.14);
    number_bst.insertNode(number_bst.createNode(23));
    number_bst.insertNode(number_bst.createNode(14));
    number_bst.insertNode(number_bst.createNode(36));
    number_bst.insertNode(number_bst.createNode(29));
    number_bst.insertNode(number_bst.createNode(24));
    number_bst.insertNode(number_bst.createNode(52));
    //    std.debug.print("bst: \n", .{});
    //    number_bst.printBst(number_bst.root);
    //    number_bst.deinit(number_bst.root);
    //    std.debug.print("\nfreeing bst: ", .{});
    //    if (number_bst.isTreeEmpty()) {
    //        std.debug.print("tree Empty\n", .{});
    //    }
    //    std.debug.print("bst: \n", .{});
    number_bst.insertNode(number_bst.createNode(838));
    number_bst.printBst(number_bst.root);
    const found_node = number_bst.findNode(23);
    if (found_node != null) {
        std.debug.print("\n{?}", .{found_node});
    }
}
