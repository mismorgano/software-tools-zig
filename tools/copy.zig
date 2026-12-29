const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdout_buffer: [1]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    var stdin_file_reader: Io.File.Reader = .initStreaming(.stdin(), io, &.{});
    const stdin_reader = &stdin_file_reader.interface;

    while (stdin_reader.stream(stdout_writer, .unlimited)) |_| {} else |err| switch (err) {
        error.EndOfStream => {
            // try stdout_writer.print("{s}", .{stdin_reader.buffered()});
            // it's note necessary as reader buffer is empty
        },
        else => return err,
    }

    try stdout_writer.flush();
}
