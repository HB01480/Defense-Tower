const std = @import("std");

const Application = @import("application/application.zig");


pub fn main(process_init: std.process.Init) !void {
    var app = try Application.Application.init(process_init);
    defer app.deinit();

    try app.run();
}
