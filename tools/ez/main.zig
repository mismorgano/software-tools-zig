const std = @import("std");
const Io = std.Io;
const mem = std.mem;
const fmt = std.fmt;

const MAX_NUM_LINES = 1024;
const MAX_LINE_LEN = 1024;

pub fn main(init: std.process.Init) !void {

    // This is appropriate for anything that lives as long as the process.
    const arena: std.mem.Allocator = init.arena.allocator();

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);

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
    var count_line: u32 = 0; // count line in lines, number of lines in buffer
    var input_mode = false; // the ez editor is either on input mode or command mode

    // read file and copy contents into buffer
    var filename: ?[]const u8 = null;
    try stdout_writer.print("{d}", .{args.len});
    for (args) |arg| {
        try stdout_writer.print("{s}\n", .{arg});
    }
    try stdout_writer.flush();
    if (args.len > 1) {
        const path = args[1];
        filename = try arena.dupe(u8, path);

        if (Io.Dir.openFile(Io.Dir.cwd(), io, path, .{})) |file| { // this is the job of the e command
            var file_buffer: [MAX_LINE_LEN]u8 = undefined;
            var file_reader: Io.File.Reader = .init(file, io, &file_buffer);
            const file_r = &file_reader.interface;
            while (file_r.takeDelimiterExclusive('\n')) |line| {
                _ = file_r.take(1) catch null; // ignore '\n' if exist if not ignore error.EndOfStream
                current_line += 1;
                count_line += 1;
                lines[current_line] = try arena.dupe(u8, line);
            } else |err| switch (err) {
                else => {},
            }
        } else |err| switch (err) {
            error.FileNotFound => {
                try stderr_writer.print("{s}: Not such file or directory.\n", .{path});
            },
            else => {},
        }
        try stderr_writer.flush();
    }

    // the editor always reads
    var j: u32 = 0;
    while (true) {
        const line = try stdin_reader.takeDelimiterExclusive('\n'); // ignore the endline do we want the line before \n or \r\n?

        try stdout_writer.print("{d} times\n", .{j});
        try stdout_writer.print("{s} \n", .{line});
        j += 1;
        _ = stdin_reader.take(1) catch return; // move the seek past the \n

        if (input_mode) {
            if (isCommand(line, ".")) {
                input_mode = false;
            } else {
                current_line += 1;
                count_line += 1;
                lines[current_line] = try arena.dupe(u8, line);
            }
        } else if (isCommand(line, "q")) { // quit ez
            break;
        } else if (isCommand(line, "a")) { // append
            input_mode = true;
        } else if (isCommand(line, "i")) { // insert
            input_mode = true;
        } else if (isCommand(line, "p")) {
            try stdout_writer.print("{s}\n", .{lines[current_line]});
        } else if (isCommand(line, "d")) { // delete
            if (count_line > 0) {
                for (current_line..count_line) |i| {
                    lines[i] = lines[i + 1];
                }
                if (current_line == count_line) {
                    current_line -= 1;
                    count_line -= 1;
                } else {
                    count_line -= 1;
                }
            } else {
                try stdout_writer.print("?\n", .{});
            }
        } else if (mem.startsWith(u8, line, "w")) { // save
            // it could start with w but not be w command like: white and should not be accepted as w command
            var path = mem.trimStart(u8, line[1..], " ");

            if ((path.len == 0 and filename == null) or (mem.eql(u8, line[1..], path) and path.len > 0)) {
                // show message only if w and not file or default filename, or when only starts with w but not w command like white
                try stdout_writer.print("?\n", .{});
            } else {
                // here path is empty or has a value
                if (path.len == 0 and filename != null) path = filename.?;
                const file = try Io.Dir.createFile(Io.Dir.cwd(), io, path, .{ .exclusive = false });
                defer file.close(io);

                var buffer: [MAX_LINE_LEN]u8 = undefined;
                var writer = file.writer(io, &buffer);
                const w = &writer.interface;

                for (1..count_line) |i| {
                    try w.print("{s}\n", .{lines[i]});
                }
                try w.print("{s}", .{lines[count_line]});
                try w.flush();
            }
        } else {
            // it should be line addressing but now it'll just read a number and print that line
            if (fmt.parseInt(u32, line, 10)) |number| {
                if (number > 0 and number <= count_line) {
                    current_line = number;
                    try stdout_writer.print("{s}\n", .{lines[current_line]});
                }
            } else |err| switch (err) {
                else => {
                    try stdout_writer.print("?\n", .{});
                },
            }
        }

        try stdout_writer.flush();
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
