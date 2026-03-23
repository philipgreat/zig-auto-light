const std = @import("std");
const net = std.net;

pub const UdpServer = struct {
    socket: std.posix.socket_t,

    pub fn init(port: u16) !UdpServer {
        const address = try net.Address.parseIp("0.0.0.0", port);
        const sock = try std.posix.socket(address.any.family, std.posix.SOCK.DGRAM, 0);
        try std.posix.bind(sock, &address.any, address.getOsSockLen());
        return UdpServer{ .socket = sock };
    }

    pub fn receive(self: UdpServer, buffer: []u8) !struct { len: usize, src: net.Address } {
        // 关键点：增加 align(4) 显式对齐
        var src_addr: std.posix.sockaddr align(4) = undefined; 
        var addr_len: std.posix.socklen_t = @sizeOf(std.posix.sockaddr);
        
        const len = try std.posix.recvfrom(self.socket, buffer, 0, &src_addr, &addr_len);
        
        return .{ 
            .len = len, 
            // 现在的 &src_addr 是 *align(4) 类型了
            .src = net.Address.initPosix(&src_addr) 
        };
    }
};