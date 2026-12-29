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
/// Get one character from reader,
/// only utf-8 encoded strings
pub fn getCharacter(reader: *Io.Reader) error{ ReadFailed, EndOfStream }![]const u8 {
    const first_byte = try reader.peekByte();
    const length_in_bytes = unicode.utf8ByteSequenceLength(first_byte) catch unreachable;
    const slice = try reader.take(length_in_bytes);
    return slice;
}

// message should be a simple print

// nargs number of command line arguments trough juicy main

// open (file), it's implemented in std

// putc put a character to standard output
// putcf put a character to a file
// putstr put string in file
// This should be implemented trough a writer
pub fn putString(writer: *Io.Writer, s: []const u8) error{WriteFailed}!void {
    try writer.print("{s}", .{s});
}

// remove (file), it's implemented in std as delete

// seek position file access pointer
// I don't understand this function but maybe due to an ancient way to handling files

test "get next character" {
    var r: Io.Reader = .fixed("a€bè😀");
    try testing.expectEqualStrings("a", try getCharacter(&r));
    try testing.expectEqualStrings("€", try getCharacter(&r));
    try testing.expectEqualStrings("b", try getCharacter(&r));
    try testing.expectEqualStrings("è", try getCharacter(&r));
    try testing.expectEqualStrings("😀", try getCharacter(&r));
}
