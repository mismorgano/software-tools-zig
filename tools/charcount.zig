const std = @import("std");
const prim = @import("tlib").prim;

const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_file_reader: Io.File.Reader = .init(.stdin(), io, &stdin_buffer);
    const stdin = &stdin_file_reader.interface;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout = &stdout_file_writer.interface;

    const count = try characterCount(stdin);

    try stdout.print("{d}", .{count});
    try stdout.flush();
}

fn characterCount(reader: *Io.Reader) !usize {
    var count: usize = 0;
    return while (prim.getCharacter(reader)) |_| {
        count += 1;
    } else |err| switch (err) {
        error.EndOfStream => count,
        else => {
            return err;
        },
    };
}
