const std = @import("std");
const orc = @import("orc");

const ServerInformation = struct { 
    name: []const u8,
    vendor: []const u8,
    version: []const u8,
    spec_version: []const u8
};

const SERVER_INFO: ServerInformation = ServerInformation{
    .name = "orc",
    .vendor = "redkat", 
    .version = "0.1.0",
    .spec_version = "1.3"
};

const Bus = extern struct {

};

/// DBus Messages for org.desktop.Notifications
pub fn getCapabilities() !void {}

pub fn getServerInformation() !void {

}

pub fn notify() !void {

}

pub fn closeNotification() !void {}

/// DBus Message signals for org.desktop.Notifications
pub fn notificationClosed() !void {}

pub fn actionInvoked() !void {}

pub fn activationToken() !void {}



pub fn main() !void {
     

    return;
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    const Context = struct {
        fn testOne(context: @This(), input: []const u8) anyerror!void {
            _ = context;
            // Try passing `--fuzz` to `zig build test` and see if it manages to fail this test case!
            try std.testing.expect(!std.mem.eql(u8, "canyoufindme", input));
        }
    };
    try std.testing.fuzz(Context{}, Context.testOne, .{});
}
