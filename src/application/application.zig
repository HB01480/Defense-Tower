const std = @import("std");
const sdl3 = @import("sdl3");

const resources = @import("../resources.zig");
const Clock = @import("Clock.zig");


pub const Application = struct {
    const sdl3_init_flags: sdl3.InitFlags = .{.video = true, .audio = true};


    allocator: std.mem.Allocator,
    io: std.Io,

    window: sdl3.video.Window,
    renderer: sdl3.render.Renderer,

    clock: Clock,


    pub fn init(process_init: std.process.Init) !@This() {
        var self: @This() = undefined;
        self.allocator = process_init.gpa;
        self.io = process_init.io;

        try sdl3.init(sdl3_init_flags);
        errdefer sdl3.quit(sdl3_init_flags);
        errdefer sdl3.shutdown();

        try sdl3.mixer.init();
        errdefer sdl3.mixer.quit();

        try sdl3.ttf.init();
        errdefer sdl3.ttf.quit();

        self.window = try .init("Defense Tower", 1024, 512, .{.hidden = true});
        errdefer self.window.deinit();

        self.renderer = try .init(self.window, null);
        errdefer self.renderer.deinit();

        try self.renderer.setVSync(.{.on_each_num_refresh = 1});

        self.clock = .init();

        try self.window.show();
        return self;
    }
    pub fn deinit(self: *@This()) void {
        self.renderer.deinit();
        self.window.deinit();

        sdl3.ttf.quit();
        sdl3.mixer.quit();
        sdl3.shutdown();
        sdl3.quit(sdl3_init_flags);
    }

    pub fn run(self: *@This()) !void {
        
        var running = true;
        while (running) {
            // Processing events
            while (sdl3.events.poll()) |event| {
                if (event == .quit or event == .terminating) {
                    running = false;
                }
            }
            // Updating


            try self.renderer.setDrawColor(.{.r = 0, .g = 0, .b = 0, .a = 255});
            try self.renderer.clear();
            // Rendering


            try self.renderer.present();
            self.clock.tick();
        }
    }
};
