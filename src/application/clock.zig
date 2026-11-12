const sdl3 = @import("sdl3");


dt: f32,
last: u64,


pub fn init() @This() {
    return .{
        .dt = 0.0,
        .last = sdl3.timer.getMillisecondsSinceInit()
    };
}

pub fn tick(self: *@This()) void {
    const now = sdl3.timer.getMillisecondsSinceInit();

    self.dt = @as(f32, @floatFromInt(@as(u32, @truncate(now - self.last)))) / 1000.0;
    self.last = now;
}
