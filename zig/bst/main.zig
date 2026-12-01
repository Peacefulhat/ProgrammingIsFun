const std = @import("std");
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
                allocator.destroy(self);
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
        fn insertNode(self: Self, node: ?*Node) void {
            if (node == null) {
                return;
            }

            // root is never going to be null, because we put value in root with init function
            var temp_node: ?*Node = self.root; // do it form here

            //            std.process.exit(0);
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

        fn deinit(self: Self, root: ?*Node) void {
            if (root == null) {
                return;
            }
            deinit(self, root.?.left);
            deinit(self, root.?.right);
            Node.deinit(root, self.allocator); // free memory
        }

        pub fn printBst(self: Self, root: ?*const Node) void {
            if (root == null) {
                return;
            }
            std.debug.print("{},", .{root.?.data});
            printBst(self, root.?.left);
            printBst(self, root.?.right);
        }
    };
}

pub fn main() !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    const allocator = gpa.allocator();
    const bst = Bst(i32);
    const number_bst = bst.init(allocator, 25);
    //    const node = number_bst.createNode(3.14);
    number_bst.insertNode(number_bst.createNode(23));
    number_bst.insertNode(number_bst.createNode(14));
    number_bst.insertNode(number_bst.createNode(36));
    number_bst.insertNode(number_bst.createNode(29));
    number_bst.insertNode(number_bst.createNode(24));
    number_bst.insertNode(number_bst.createNode(52));
    number_bst.printBst(number_bst.root);
    // number_bst.deinit(number_bst.root);

}
