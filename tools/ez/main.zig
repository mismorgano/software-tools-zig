const std = @import("std");
const Io = std.Io;
const mem = std.mem;

const MAX_NUM_LINES = 1024;
const MAX_LINE_LEN = 1024;

pub fn main(init: std.process.Init) !void {

    // This is appropriate for anything that lives as long as the process.
    const arena: std.mem.Allocator = init.arena.allocator();

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);

    for (args) |arg| {
        std.log.info("arg: {s}", .{arg});
    }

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

    // avoid error
    try stderr_writer.print("", .{});

    var lines: [MAX_NUM_LINES][]const u8 = undefined;
    var current_line: u32 = 0;
    // var count_line = 0; // count line in lines
    var input_mode = false; // the ez editor is either on input mode or command mode

    while (true) {
        const line = stdin_reader.takeDelimiterExclusive('\n') catch return; // ignore the endline do we want the line before \n or \r\n?
        _ = stdin_reader.take(1) catch return; // move the seek past the \n

        if (input_mode) {
            if (isCommand(line, ".")) {
                input_mode = false;
            } else {
                current_line += 1;

                lines[current_line] = try arena.dupe(u8, line);
            }
        } else if (isCommand(line, "q")) {
            break;
        } else if (isCommand(line, "a")) {
            input_mode = true;
        } else if (isCommand(line, "i")) {
            input_mode = true;
        }
    }

    // const name = stdin_reader.takeDelimiterExclusive('\n') catch |err| blk: switch (err) {
    //     error.StreamTooLong => {
    //         try stderr_writer.print("Error: {s}.", .{@errorName(err)});
    //         try stderr_writer.print("The max line length is: {d} bytes.", .{MAX_LINE_LEN});
    //         try stderr_writer.flush();
    //         break :blk "error";
    //     },
    //     else => "",
    // };
    // const name = try stdin_reader.takeDelimiterExclusive('\n');

    // try stdout_writer.print("{s}", .{name});

    try stdout_writer.flush(); // Don't forget to flush!
}

fn isCommand(cmd: []const u8, mode: []const u8) bool {
    return mem.eql(u8, cmd, mode);
}

fn readLine() !void {}
