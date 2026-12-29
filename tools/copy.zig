const std = @import("std");
const prim = @import("tlib").prim;
const mem = std.mem;
const Io = std.Io;
const unicode = std.unicode;

const MAX_LINE_LEN = 1024;

pub fn main(init: std.process.Init) !void {
    // This is appropriate for anything that lives as long as the process.
    // const arena: std.mem.Allocator = init.arena.allocator();
    // In order to do I/O operations need an `Io` instance.

    const io = init.io;
    // Stdout is for the actual output of your application, for example if you
    // are implementing gzip, then only the compressed bytes should be sent to
    // stdout, not any debugging messages.
    var stdout_buffer: [MAX_LINE_LEN]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    var stdin_buffer: [MAX_LINE_LEN]u8 = undefined;
    var stdin_file_reader: Io.File.Reader = .init(.stdin(), io, &stdin_buffer);
    const stdin_reader = &stdin_file_reader.interface;

    var stderr_buffer: [MAX_LINE_LEN]u8 = undefined;
    var stderr_file_writer: Io.File.Writer = .init(.stderr(), io, &stderr_buffer);
    const stderr_writer = &stderr_file_writer.interface;

    try stderr_writer.print("", .{});

    while (prim.getCharacter(stdin_reader)) |char| {
        try prim.putString(stdout_writer, char);
        if (mem.eql(u8, char, "\n")) {
            try stdout_writer.flush(); // print each (buffered) line
        }
    } else |err| switch (err) {
        error.EndOfStream => {
            // what
            try stdout_writer.print("{s}", .{stdin_reader.buffered()});
        },
        else => return err,
    }
    try stderr_writer.flush();
    try stdout_writer.flush();
}
