const std = @import("std");
const DBusType = @import("DBusType.zig");
const expect = std.testing.expect;

const SingleCompleteType = struct {
    dbus_type: DBusType.TokenTypes,
    data: *anyopaque,
    data_type: type,

    pub fn reteriveData(self: *SingleCompleteType) type {
    
        return @ptrCast(data,@alignCast(data_type));
    
    }
};


const Signature = struct {
    types: std.ArrayList(*SingleCompleteType),
};

