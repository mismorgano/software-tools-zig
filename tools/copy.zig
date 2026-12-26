const std = @import("std");
const Io = std.Io;
const MAX_LINE_LEN = 1024;

const unicode = std.unicode;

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

    while (stdin_reader.takeDelimiterExclusive('\n')) |line| {

        // for each line we need to get rid of the "endLine" character/s
        const endLine = stdin_reader.take(1) catch |err| switch (err) {
            error.EndOfStream => continue,
            error.ReadFailed => return err,
        };

        const lineView = try unicode.Utf8View.init(line);
        var it = lineView.iterator();
        while (it.nextCodepoint()) |codepoint| {
            try stdout_writer.print("{u}", .{codepoint});
        }

        try stdout_writer.print("{s}", .{endLine});
        try stdout_writer.flush();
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
