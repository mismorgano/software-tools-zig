const std = @import("std");
const prim = @import("tlib").prim;
const mem = std.mem;
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdin_buffer: [1024]u8 = undefined;
    var stdin_file_reader: Io.File.Reader = .init(.stdin(), io, &stdin_buffer);
    const stdin = &stdin_file_reader.interface;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout = &stdout_file_writer.interface;

    const count = try lineCount(stdin);

    try stdout.print("{d}", .{count});
    try stdout.flush();
}

fn lineCount(reader: *Io.Reader) !usize {
    var count: usize = 0;
    return while (prim.getCharacter(reader)) |char| {
        if (mem.eql(u8, char, "\n")) {
            count += 1;
        }
    } else |err| switch (err) {
        error.EndOfStream => if (reader.bufferedLen() > 0) count + 1 else count,
        else => {
            return err;
        },
    };
}
