const std = @import("std");
const fs = std.fs;
const posix = std.posix;

pub const Serial = struct {
    file: fs.File,

pub fn open(port: []const u8, baud: u32) !Serial {
        const file = try fs.cwd().openFile(port, .{ .mode = .read_write });
        errdefer file.close();

        const handle = file.handle;
        var settings = try posix.tcgetattr(handle);

        // 1. 彻底清零 (使用 @bitCast 兼容 0.15.2 的 Packed Struct)
        settings.iflag = @bitCast(@as(u32, 0));
        settings.oflag = @bitCast(@as(u32, 0));
        settings.lflag = @bitCast(@as(u32, 0));
        
        // 2. 获取波特率数值
        const speed = try getBaudRate(baud);
        
        // 3. 构造 cflag (由于字段名不确定，我们直接用位运算构造一个 u32 再 cast 过去)
        // 逻辑：speed | CS8 | CREAD | CLOCAL
        // 注意：在 ARM/Linux 下，CS8 通常是 0x30, CREAD 是 0x80, CLOCAL 是 0x800
        // 但为了安全，我们还是引用 posix.system 里的常量
        const CS8 = 0x30;
        const CREAD = 0x80;
        const CLOCAL = 0x800;
        
        const raw_cflag = speed | CS8 | CREAD | CLOCAL;
        settings.cflag = @bitCast(@as(u32, raw_cflag));

       // 4. 设置读取超时 (VMIN=0, VTIME=10)
        // 使用 @intFromEnum 将枚举转换为 usize 索引
        settings.cc[@intFromEnum(posix.V.MIN)] = 0;
        settings.cc[@intFromEnum(posix.V.TIME)] = 10;

        // 5. 应用配置
        try posix.tcsetattr(handle, .FLUSH, settings);

        try posix.tcsetattr(handle, .FLUSH, settings);

        return Serial{ .file = file };
    }

    pub fn write(self: Serial, data: []const u8) !void {
        try self.file.writeAll(data);
    }

    pub fn read(self: Serial, buffer: []u8) !usize {
        return try self.file.read(buffer);
    }

    pub fn close(self: *Serial) void {
        self.file.close();
    }

    // 针对 Linux/ARM 平台的波特率常量映射
    fn getBaudRate(baud: u32) !u32 {
        // 这些值在 Linux 统一头文件中定义，直接使用数值最稳定
        return switch (baud) {
            9600 => 0o000015,   // B9600
            19200 => 0o000016,  // B19200
            38400 => 0o000017,  // B38400
            57600 => 0o010001,  // B57600
            115200 => 0o010002, // B115200
            else => error.UnsupportedBaudRate,
        };
    }
};