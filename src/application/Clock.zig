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

    self.dt = calculateDeltaTimeInSeconds(@truncate(now), @truncate(self.last));
    self.last = now;
}

fn calculateDeltaTimeInSeconds(now_time_epoch_ms: u32, last_time_epoch_ms: u32) f32 {
    const epoch_difference_ms = now_time_epoch_ms - last_time_epoch_ms;
    const epoch_difference_ms_f32: f32 = @floatFromInt(epoch_difference_ms);
    const epoch_difference_seconds = epoch_difference_ms_f32 / 1000.0;

    return epoch_difference_seconds;
}
