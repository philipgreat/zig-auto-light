const std = @import("std");
const serial = @import("serial.zig");
const udp = @import("udp.zig");

const ALL_ON_CMD = [_]u8{ 0x28, 0x00, 0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x08, 0x00, 0x00, 0x00, 0x80, 0x05, 0x98, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x1F, 0x00, 0x08, 0x12, 0x21, 0x00, 0x00, 0x64, 0x00, 0x64, 0x00, 0x64, 0x00, 0x64, 0x00, 0x64, 0x00, 0xFC, 0x63 };
const ALL_OFF_CMD = [_]u8{ 0x28, 0x00, 0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x08, 0x00, 0x00, 0x00, 0x80, 0x05, 0x98, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x1F, 0x00, 0x08, 0x12, 0x21, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xFE, 0x57 };

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len > 1) {
        // 客户端模式 (发送指令)
        //return runClient(args);
    } else {
        // 服务端模式 (监听 UDP 并控制串口)
        return runServer();
    }
}

fn runServer() !void {
    var port = try serial.Serial.open("/dev/ttyUSB0", 38400);
    defer port.close();

    const server = try udp.UdpServer.init(8899);
    std.debug.print("Zig Gateway listening on 8899...\n", .{});

    var buf: [1500]u8 = undefined;
    while (true) {
        const res = try server.receive(&buf);
        const cmd = buf[0..res.len];
        std.debug.print("Received: {s} from {any}\n", .{ cmd, res.src });

        if (std.mem.eql(u8, cmd, "switchOnAllLights")) {
            try port.write(&ALL_ON_CMD);
        } else if (std.mem.eql(u8, cmd, "switchOffAllLights")) {
            try port.write(&ALL_OFF_CMD);
        }
    }
}

// 在 args 前面加个下划线
fn runClient(_args: [][]u8) !void {
    _ = _args;
    //std.debug.print("Client mode not implemented yet.\n", .{});
}