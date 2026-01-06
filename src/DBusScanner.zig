const std = @import("std");
const DBusType = @import("DBusType.zig");
const expect = std.testing.expect;

/// This can be accomplished through some recursion :)
pub fn isSingleCompleteType() !bool{

    return true;
}

pub fn getNextToken(reader: *std.Io.Reader) !DBusType.TokenTypes {
    if (reader.takeByte()) |value| return DBusType.TokenTypes.getType(value) else |err| return err;
}

test "getAllTokens" {
    var reader = std.Io.Reader.fixed("yyy");
    while(getNextToken(&reader)) |item| {
        expect(item == DBusType.TokenTypes.BYTE) catch |err| return err;
    } else |err| switch(err){
        std.Io.Reader.Error.EndOfStream => return expect(true),
        else => return err,
    }

}

