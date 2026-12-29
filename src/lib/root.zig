//! By convention, root.zig is the root source file when making a package.
const std = @import("std");
pub const prim = @import("primitives.zig");
const Io = std.Io;
const Reader = Io.Reader;

const testing = std.testing;
/// This is a documentation comment to explain the `printAnotherMessage` function below.
///
/// Accepting an `Io.Writer` instance is a handy way to write reusable code.
pub fn printAnotherMessage(writer: *Io.Writer) Io.Writer.Error!void {
    try writer.print("Run `zig build test` to run the tests.\n", .{});
}

pub fn add(a: i32, b: i32) i32 {
    return a + b;
}

test "basic add functionality" {
    try std.testing.expect(add(3, 7) == 10);
}

test "takeDelimiterExclusive" {
    var r: Reader = .fixed("😀");

    //     try testing.expectEqualStrings("ab", try r.takeDelimiterExclusive('\n'));
    //     try testing.expectEqualStrings("", try r.takeDelimiterExclusive('\n'));
    //     try testing.expectEqualStrings("", try r.takeDelimiterExclusive('\n'));
    //     try testing.expectEqualStrings("\n", try r.take(1));
    //
    //     try testing.expectEqualStrings("", try r.takeDelimiterExclusive('\n'));
    try testing.expectEqualStrings("😀", try r.takeDelimiterExclusive('\n'));
}

test "all" {
    _ = prim;
}
