const std = @import("std");
const expect = std.testing.expect;

pub const TypeError = error {
    InvalidBasicType,
    InvalidContainerType, 
    InvalidType
};

///Basic types as defined by DBus Standard 
pub const BasicTypes = enum (u8){
    BYTE = 121,
    BOOLEAN = 98,
    INT16 = 110,
    UINT16 = 113,
    INT32 = 105, 
    UINT32 = 117,
    INT64 = 120,
    UINT64 = 116,
    DOUBLE = 100,
    UNIX_FD = 104,
    STRING = 115, 
    OBJECT_PATH = 111, 
    SIGNATURE = 103,
    INVALID = 0, 

    pub fn getAlignment(self: BasicTypes) u8 {
        return switch(self) {
            BasicTypes.BYTE => 1, 
            BasicTypes.BOOLEAN =>  4,
            BasicTypes.INT16 => 2,
            BasicTypes.UINT16 => 2,
            BasicTypes.INT32 => 4, 
            BasicTypes.UINT32 => 4, 
            BasicTypes.INT64 => 8, 
            BasicTypes.UINT64 => 8, 
            BasicTypes.DOUBLE => 8, 
            BasicTypes.UNIX_FD => 4,
            BasicTypes.STRING => 4,
            BasicTypes.OBJECT_PATH => 4, 
            BasicTypes.SIGNATURE => 1, 
            BasicTypes.INVALID => 0,
        };

    }

    pub fn getType(value: u8) TypeError! BasicTypes{
        return switch(value) {
            121 => BasicTypes.BYTE,
            98 => BasicTypes.BOOLEAN,
            110 => BasicTypes.INT16,
            113 => BasicTypes.UINT16,
            105 => BasicTypes.INT32, 
            117 => BasicTypes.UINT32, 
            120 => BasicTypes.INT64, 
            116 => BasicTypes.UINT64, 
            100 => BasicTypes.DOUBLE, 
            104 => BasicTypes.UNIX_FD,
            115 => BasicTypes.STRING,
            111 => BasicTypes.OBJECT_PATH, 
            103 => BasicTypes.SIGNATURE, 
            0 => BasicTypes.INVALID,
            else => TypeError.InvalidBasicType,

        };

    } 

};

/// Container types as defined by DBusStandard 
/// Effectively enums ending in _START and _END are the same as the first half so STRUCT_END = STRUCT and DICT_END = DICT etc.
pub const ContainerTypes = enum (u8) {
    ARRAY = 97,
    STRUCT = 114, 
    STRUCT_START = 40, 
    STRUCT_END = 41,
    VARIANT = 118, 
    DICT = 101,
    DICT_START = 123, 
    DICT_END = 125,

    pub fn getAlignment(self: ContainerTypes) u8 {
        return switch(self) {
            ContainerTypes.ARRAY => 4, 
            ContainerTypes.STRUCT => 8, 
            ContainerTypes.STRUCT_START => 8, 
            ContainerTypes.STRUCT_END => 8,
            ContainerTypes.DICT => 8, 
            ContainerTypes.DICT_START => 8, 
            ContainerTypes.DICT_END => 8,
            ContainerTypes.VARIANT => 1,
        };
    }

    pub fn getType(value: u8) TypeError!ContainerTypes {
        return switch(value) {
         97 => ContainerTypes.ARRAY, 
         114 => ContainerTypes.STRUCT, 
         40 => ContainerTypes.STRUCT_START, 
         41 => ContainerTypes.STRUCT_END,
         101 => ContainerTypes.DICT, 
         123 => ContainerTypes.DICT_START, 
         125 => ContainerTypes.DICT_END,
         118 => ContainerTypes.VARIANT,
        else => TypeError.InvalidContainerType,
        };

    }
};

pub const Types = enum {
    basic,
    container
};

pub const Type = union(Types) {
    basic: BasicTypes,
    container: ContainerTypes
};
 
pub fn getType(value: u8) TypeError!Type {

    if (BasicTypes.getType(value)) |basic| {
        return Type{.basic = basic};
    } else |_| {} 

    if (ContainerTypes.getType(value)) |container| {
        return Type{.container = container};
    } else |_| {}

    return TypeError.InvalidType;

}



// X-X-X TESTS START X-X-X

test "basic type alignment" {
    try expect(BasicTypes.getAlignment(BasicTypes.BYTE) == 1);
    try expect(BasicTypes.getAlignment(BasicTypes.BOOLEAN) == 4);
    try expect(BasicTypes.getAlignment(BasicTypes.INT16) == 2);
    try expect(BasicTypes.getAlignment(BasicTypes.UINT16) == 2);
    try expect(BasicTypes.getAlignment(BasicTypes.INT32) == 4);
    try expect(BasicTypes.getAlignment(BasicTypes.UINT32) == 4);
    try expect(BasicTypes.getAlignment(BasicTypes.INT64) == 8);
    try expect(BasicTypes.getAlignment(BasicTypes.UINT64) == 8);
    try expect(BasicTypes.getAlignment(BasicTypes.DOUBLE) == 8);
    try expect(BasicTypes.getAlignment(BasicTypes.UNIX_FD) == 4);
    try expect(BasicTypes.getAlignment(BasicTypes.STRING) == 4);
    try expect(BasicTypes.getAlignment(BasicTypes.OBJECT_PATH) == 4);
    try expect(BasicTypes.getAlignment(BasicTypes.SIGNATURE) == 1);
    try expect(BasicTypes.getAlignment(BasicTypes.INVALID) == 0);
}

test "basic type getType" {
    var item  = BasicTypes.getType('y') catch |err| return err;
    try expect(item == BasicTypes.BYTE);

    item = BasicTypes.getType('b') catch |err| return err;
    try expect(item == BasicTypes.BOOLEAN);

    item = BasicTypes.getType('n') catch |err| return err;
    try expect(item == BasicTypes.INT16);

    item = BasicTypes.getType('q') catch |err| return err;
    try expect(item == BasicTypes.UINT16);

    item = BasicTypes.getType('i') catch |err| return err;
    try expect(item == BasicTypes.INT32);

    item = BasicTypes.getType('u') catch |err| return err;
    try expect(item == BasicTypes.UINT32);

    item = BasicTypes.getType('x') catch |err| return err;
    try expect(item == BasicTypes.INT64);

    item = BasicTypes.getType('t') catch |err| return err;
    try expect(item == BasicTypes.UINT64);

    item = BasicTypes.getType('d') catch |err| return err;
    try expect(item == BasicTypes.DOUBLE);

    item = BasicTypes.getType('h') catch |err| return err;
    try expect(item == BasicTypes.UNIX_FD);

    item = BasicTypes.getType('s') catch |err| return err;
    try expect(item == BasicTypes.STRING);

    item = BasicTypes.getType('o') catch |err| return err;
    try expect(item == BasicTypes.OBJECT_PATH);

    item = BasicTypes.getType('g') catch |err| return err;
    try expect(item == BasicTypes.SIGNATURE);

    item = BasicTypes.getType(0) catch |err| return err;
    try expect(item == BasicTypes.INVALID);

    if (BasicTypes.getType('a')) |_| {
        return expect(false);
    } else |err| switch (err) {
        TypeError.InvalidBasicType => return expect(true),
        else => return expect(false),
    }
}

test "container type alignment" {
    try expect(ContainerTypes.getAlignment(ContainerTypes.ARRAY) == 4);
    try expect(ContainerTypes.getAlignment(ContainerTypes.STRUCT) == 8);
    try expect(ContainerTypes.getAlignment(ContainerTypes.STRUCT_START) == 8);
    try expect(ContainerTypes.getAlignment(ContainerTypes.STRUCT_END) == 8);
    try expect(ContainerTypes.getAlignment(ContainerTypes.DICT) == 8);
    try expect(ContainerTypes.getAlignment(ContainerTypes.DICT_START) == 8);
    try expect(ContainerTypes.getAlignment(ContainerTypes.DICT_END) == 8);
    try expect(ContainerTypes.getAlignment(ContainerTypes.VARIANT) == 1);
}

test "container type getType" {
    var item = ContainerTypes.getType('a') catch |err| return err; 
    try expect(item == ContainerTypes.ARRAY);

    item = ContainerTypes.getType('r') catch |err| return err; 
    try expect(item == ContainerTypes.STRUCT);

    item = ContainerTypes.getType('(') catch |err| return err; 
    try expect(item == ContainerTypes.STRUCT_START);

    item = ContainerTypes.getType(')') catch |err| return err; 
    try expect(item == ContainerTypes.STRUCT_END);

    item = ContainerTypes.getType('e') catch |err| return err; 
    try expect(item == ContainerTypes.DICT);

    item = ContainerTypes.getType('{') catch |err| return err; 
    try expect(item == ContainerTypes.DICT_START);

    item = ContainerTypes.getType('}') catch |err| return err; 
    try expect(item == ContainerTypes.DICT_END);

    item = ContainerTypes.getType('v') catch |err| return err; 
    try expect(item == ContainerTypes.VARIANT);

    if (ContainerTypes.getType('z')) |_| {
        return expect(false);
    } else |err| switch(err) {
        TypeError.InvalidContainerType => return expect(true),
        else => return expect(false)
    }

}

test "DBus getType" {
    var item = getType('y') catch |err| return err;
    switch(item) {
        .basic => |value| try expect(value == BasicTypes.BYTE),
        .container => unreachable,
    }

    item = getType('a') catch |err| return err;
    switch(item) {
        .basic => unreachable,
        .container => |value| try expect(value == ContainerTypes.ARRAY),
    }

    if(getType('z')) |_| {
        return expect(false);
    } else |err| switch (err) {
        TypeError.InvalidType => return expect(true),
        else => return expect(false),
    }

}
