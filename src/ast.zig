const std = @import("std");
const DBusType = @import("DBusType.zig");
const expect = std.testing.expect;

pub const AstType = enum {
    byte, 
    boolean, 
    integer, 
    double, 
    unix_fd,
    string, 
    object_path, 
    array, 
    struct_def,
    dict, 
    variant
};

pub const SingleCompleteType = union(AstType) {
    byte: *Byte, 
    boolean: *Boolean,
    integer: *Integer, 
    double: *Double, 
    unix_fd: *UnixFD, 
    string: *String,
    object_path: *ObjectPath,
    array: *Array, 
    struct_def: *Struct,
    dict: *Dict, 
    variant: *Variant,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*SingleCompleteType {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator: std.mem.Allocator) void {
        switch(self.*) {
            inline else => |item| item.destroy(allocator),
        
            
        }
        
        
            
        allocator.destroy(self);
    }
};

pub const Byte = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.BYTE,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*Byte {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }
};

pub const Boolean = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.BOOLEAN,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*Boolean {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }
};

pub const Integer = struct { 
    dbus_type: DBusType.TokenTypes,
    size: u8,
    signed: bool,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*Integer {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }

};

pub const Double = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.DOUBLE,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*Double {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }
};

pub const UnixFD = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.UNIX_FD,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*UnixFD {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }
};

pub const String = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.STRING,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*String {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }
};

pub const ObjectPath = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.OBJECT_PATH,
    const Self = @This();
    pub fn create(allocator:std.mem.Allocator) !*ObjectPath {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator:std.mem.Allocator) void {
        return allocator.destroy(self);
    }
};

pub const Array  = struct { 
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.ARRAY,
    internal_type: *SingleCompleteType,
    const Self = @This(); 
    pub fn create(allocator:std.mem.Allocator) !*Array {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator: std.mem.Allocator) void {
        self.internal_type.destroy(allocator);
        return allocator.destroy(self);
    }
};

pub const Struct = struct {
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.STRUCT,
    internal_types: std.ArrayList(*SingleCompleteType),
    const Self = @This(); 
    
    pub fn create(allocator: std.mem.Allocator) !*Struct {
        const value = try allocator.create(Self);
        value.* = .{.internal_types = std.ArrayList(*SingleCompleteType).empty};
        return value;
    }
    
    pub fn append(self: *Self, allocator: std.mem.Allocator, item:*SingleCompleteType ) !void {
        try self.internal_types.append(allocator, item);
    }

    pub fn destroy(self: *Self, allocator: std.mem.Allocator) void {
        for (self.internal_types.items) |item| {
                item.destroy(allocator);
        }
        self.internal_types.deinit(allocator);
        return allocator.destroy(self);
    }


};

pub const Dict = struct {
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.DICT,
    key: *SingleCompleteType,
    value: *SingleCompleteType,

    const Self = @This();
    pub fn create(allocator: std.mem.Allocator) !*Dict {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator: std.mem.Allocator) void {
        self.key.destroy(allocator);
        self.value.destroy(allocator);
        allocator.destroy(self);

    }
};

pub const Variant = struct {
    dbus_type: DBusType.TokenTypes = DBusType.TokenTypes.VARIANT, 
    internal_type: *SingleCompleteType,

    const Self = @This(); 

    pub fn create(allocator: std.mem.Allocator) !*Variant {
        return try allocator.create(Self);
    }

    pub fn destroy(self: *Self, allocator: std.mem.Allocator) void {
        self.internal_type.destroy(allocator);
        allocator.destroy(self);
    }
};

pub const Signature = struct {
    types: std.ArrayList(*SingleCompleteType),
    const Self = @This(); 
    
    pub fn create(allocator: std.mem.Allocator) !*Signature {
        const value = try allocator.create(Self);
        value.* = .{.types = std.ArrayList(*SingleCompleteType).empty};
        return value;
    }
    
    pub fn append(self: *Self, allocator: std.mem.Allocator, item:*SingleCompleteType ) !void {
        try self.types.append(allocator, item);
    }

    pub fn destroy(self: *Self, allocator: std.mem.Allocator) void {
        for (self.types.items) |item| {
                item.destroy(allocator);
        }
        self.types.deinit(allocator);
        allocator.destroy(self);
    }
};

test "intialize byte" { 
    const allocator = std.testing.allocator;
    const byte1: *Byte = try Byte.create(allocator);
    const byte2 = try Byte.create(allocator);
    try std.testing.expectEqualDeep(byte1, byte2);
    byte1.destroy(allocator);
    byte2.destroy(allocator);
}

test "intialize Integer" { 
    const allocator = std.testing.allocator;
    const int1: *Integer = try Integer.create(allocator);
    int1.* = .{ .dbus_type = DBusType.TokenTypes.INT32,
                .signed = true,
                .size = 32,
    };
    const int2: *Integer = try Integer.create(allocator);
    int2.* = .{ .dbus_type = DBusType.TokenTypes.INT32,
                .signed = true,
                .size = 32,
    };
    try std.testing.expectEqualDeep(int1,int2);
    int1.destroy(allocator);
    int2.destroy(allocator);
}

test "intialize a struct and add a type to struct" {
    const allocator = std.testing.allocator;
    var item = try Struct.create(allocator);
    const byte = try SingleCompleteType.create(allocator);
    byte.* = .{.byte = try Byte.create(allocator)};
    try item.append(allocator, byte);
    item.destroy(allocator);
}

test "intialize a singature" {
    const allocator = std.testing.allocator;
    const struct_item= try Struct.create(allocator);
    const byte = try SingleCompleteType.create(allocator);
    byte.* = .{.byte = try Byte.create(allocator)};
    try struct_item.append(allocator, byte);
    const struct_type = try SingleCompleteType.create(allocator);
    struct_type.* = .{.struct_def = struct_item};
    const item = try Signature.create(allocator);
    try item.append(allocator, struct_type);
    item.destroy(allocator);
}

 test "destroy struct inside struct" {
    const allocator = std.testing.allocator;
    const byte = try SingleCompleteType.create(allocator);
    byte.* = .{.byte = try Byte.create(allocator)};
    
    const struct1 = try Struct.create(allocator);
    const struct2 = try Struct.create(allocator);
    try struct2.append(allocator, byte);
    
    const type1 = try SingleCompleteType.create(allocator);
    type1.* = .{.struct_def = struct2};
    try struct1.append(allocator,type1);

    struct1.destroy(allocator);

 }




