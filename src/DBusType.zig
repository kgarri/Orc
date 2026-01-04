const std = @import("std");
const expect = std.testing.expect;

pub const TypeError = error {
    InvalidType
};

pub const TokenTypes = enum (u8) {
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
    ARRAY = 97,
    STRUCT = 114, 
    STRUCT_START = 40, 
    STRUCT_END = 41,
    VARIANT = 118, 
    DICT = 101,
    DICT_START = 123, 
    DICT_END = 125,

    pub fn getAlignment(self: TokenTypes) u8 {
        return switch(self) {
            TokenTypes.BYTE, TokenTypes.SIGNATURE, TokenTypes.VARIANT => 1, 
            TokenTypes.BOOLEAN, TokenTypes.INT32, TokenTypes.UINT32,
            TokenTypes.UNIX_FD, TokenTypes.STRING, TokenTypes.OBJECT_PATH, 
            TokenTypes.ARRAY =>  4,
            TokenTypes.INT16, TokenTypes.UINT16 => 2,
            TokenTypes.INT64, TokenTypes.UINT64, TokenTypes.DOUBLE, 
            TokenTypes.STRUCT,TokenTypes.STRUCT_END, TokenTypes.STRUCT_START, 
            TokenTypes.DICT, TokenTypes.DICT_START, TokenTypes.DICT_END => 8, 
            TokenTypes.INVALID => 0,
        };
    }

    pub fn getType(value: u8) TypeError!TokenTypes {
        return switch(value) {
            //Basic Types a single value
            121 => TokenTypes.BYTE,
            98 => TokenTypes.BOOLEAN,
            110 => TokenTypes.INT16,
            113 => TokenTypes.UINT16,
            105 => TokenTypes.INT32, 
            117 => TokenTypes.UINT32, 
            120 => TokenTypes.INT64, 
            116 => TokenTypes.UINT64, 
            100 => TokenTypes.DOUBLE, 
            104 => TokenTypes.UNIX_FD,
            115 => TokenTypes.STRING,
            111 => TokenTypes.OBJECT_PATH, 
            103 => TokenTypes.SIGNATURE, 
            0 => TokenTypes.INVALID,
            //Container Types are made up of other types
            97 => TokenTypes.ARRAY,
            114 => TokenTypes.STRUCT, 
            40 => TokenTypes.STRUCT_START, 
            41 => TokenTypes.STRUCT_END,
            101 => TokenTypes.DICT, 
            123 => TokenTypes.DICT_START, 
            125 => TokenTypes.DICT_END,
            118 => TokenTypes.VARIANT,
            else => TypeError.InvalidType,

        };
    }

};
 



// X-X-X TESTS START X-X-X

test "basic type alignment" {
    try expect(TokenTypes.getAlignment(TokenTypes.BYTE) == 1);
    try expect(TokenTypes.getAlignment(TokenTypes.BOOLEAN) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.INT16) == 2);
    try expect(TokenTypes.getAlignment(TokenTypes.UINT16) == 2);
    try expect(TokenTypes.getAlignment(TokenTypes.INT32) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.UINT32) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.INT64) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.UINT64) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.DOUBLE) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.UNIX_FD) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.STRING) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.OBJECT_PATH) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.SIGNATURE) == 1);
    try expect(TokenTypes.getAlignment(TokenTypes.INVALID) == 0);
}

test "basic type getType" {
    var item  = TokenTypes.getType('y') catch |err| return err;
    try expect(item == TokenTypes.BYTE);

    item = TokenTypes.getType('b') catch |err| return err;
    try expect(item == TokenTypes.BOOLEAN);

    item = TokenTypes.getType('n') catch |err| return err;
    try expect(item == TokenTypes.INT16);

    item = TokenTypes.getType('q') catch |err| return err;
    try expect(item == TokenTypes.UINT16);

    item = TokenTypes.getType('i') catch |err| return err;
    try expect(item == TokenTypes.INT32);

    item = TokenTypes.getType('u') catch |err| return err;
    try expect(item == TokenTypes.UINT32);

    item = TokenTypes.getType('x') catch |err| return err;
    try expect(item == TokenTypes.INT64);

    item = TokenTypes.getType('t') catch |err| return err;
    try expect(item == TokenTypes.UINT64);

    item = TokenTypes.getType('d') catch |err| return err;
    try expect(item == TokenTypes.DOUBLE);

    item = TokenTypes.getType('h') catch |err| return err;
    try expect(item == TokenTypes.UNIX_FD);

    item = TokenTypes.getType('s') catch |err| return err;
    try expect(item == TokenTypes.STRING);

    item = TokenTypes.getType('o') catch |err| return err;
    try expect(item == TokenTypes.OBJECT_PATH);

    item = TokenTypes.getType('g') catch |err| return err;
    try expect(item == TokenTypes.SIGNATURE);

    item = TokenTypes.getType(0) catch |err| return err;
    try expect(item == TokenTypes.INVALID);

    if (TokenTypes.getType(',')) |_| {
        return expect(false);
    } else |err| switch (err) {
        TypeError.InvalidType => return expect(true),
    }
}

test "container type alignment" {
    try expect(TokenTypes.getAlignment(TokenTypes.ARRAY) == 4);
    try expect(TokenTypes.getAlignment(TokenTypes.STRUCT) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.STRUCT_START) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.STRUCT_END) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.DICT) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.DICT_START) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.DICT_END) == 8);
    try expect(TokenTypes.getAlignment(TokenTypes.VARIANT) == 1);
}

test "container type getType" {
    var item = TokenTypes.getType('a') catch |err| return err; 
    try expect(item == TokenTypes.ARRAY);

    item = TokenTypes.getType('r') catch |err| return err; 
    try expect(item == TokenTypes.STRUCT);

    item = TokenTypes.getType('(') catch |err| return err; 
    try expect(item == TokenTypes.STRUCT_START);

    item = TokenTypes.getType(')') catch |err| return err; 
    try expect(item == TokenTypes.STRUCT_END);

    item = TokenTypes.getType('e') catch |err| return err; 
    try expect(item == TokenTypes.DICT);

    item = TokenTypes.getType('{') catch |err| return err; 
    try expect(item == TokenTypes.DICT_START);

    item = TokenTypes.getType('}') catch |err| return err; 
    try expect(item == TokenTypes.DICT_END);

    item = TokenTypes.getType('v') catch |err| return err; 
    try expect(item == TokenTypes.VARIANT);

    if (TokenTypes.getType('z')) |_| {
        return expect(false);
    } else |err| switch(err) {
        TypeError.InvalidType => return expect(true),
    }

}
