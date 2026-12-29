/// primitives functions for Software Tools in Pascal
const std = @import("std");
const Io = std.Io;
const unicode = std.unicode;

const testing = std.testing;

// close (file), it's implemented in std

// create (file), it's implemented in std

// error `print a message and exit`
// this should be implemented trough error handling

// getarg trough the new juicy main

// getc get a character from standard input
// getcf get a character from a file
// getline
// This should be implemented trough a reader
/// get one character from reader
/// only utf-8 encoded strings
pub fn getCharacter(reader: *Io.Reader) !void {
    //     var buffer: [4]u8 = undefined;
    //
    //     const first_byte = reader.peekByte();
    //     unicode.utf8ByteSequenceLength(first_byte);
    // unicode.code
    // for (0..4 + 1) |i| {
    //     buffer[i] = try reader.peek(1);
    //     if(unicode.utf8)
    // }
    return try getNextCodepoint(reader);
}

fn getNextCodepoint(reader: *Io.Reader) ![]u8 {
    const first_byte = try reader.peekByte();
    const length_in_bytes = unicode.utf8ByteSequenceLength(first_byte) catch unreachable;
    return try reader.take(length_in_bytes);
    // return unicode.utf8Decode(slice) catch unreachable;
    // return if (unicode.utf8ByteSequenceLength(first_byte)) |length_in_bytes| switch (length_in_bytes) {
    //     1 => try reader.take(1),
    //     2 => try unicode.utf8Decode2((try reader.take(2))[0..2].*),
    //     3 => try unicode.utf8Decode3(try reader.take(3)),
    //     4 => try unicode.utf8Decode4(try reader.take(4)),
    //     else => unreachable,
    // } else |err| {
    //     return err;
    // };
}

test "get next character" {
    var r: Io.Reader = .fixed("a€bè😀");
    try testing.expectEqualStrings("a", try getNextCodepoint(&r));
    try testing.expectEqualStrings("€", try getNextCodepoint(&r));
    try testing.expectEqualStrings("b", try getNextCodepoint(&r));
    try testing.expectEqualStrings("è", try getNextCodepoint(&r));
    try testing.expectEqualStrings("😀", try getNextCodepoint(&r));
}
// message should be a simple print

// nargs number of command line arguments trough juicy main

// open (file), it's implemented in std

// putc put a character to standard output
// putcf put a character to a file
// putstr put string in file
// This should be implemented trough a writer

// remove (file), it's implemented in std as delete

// seek position file access pointer
// I don't understand this function but maybe due to an ancient way to handling files
