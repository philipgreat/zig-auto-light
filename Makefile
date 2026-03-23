all:
	#zig build -Dtarget=arm-linux-musleabi -Doptimize=ReleaseSmall
	zig build -Dtarget=arm-linux-musleabihf -Doptimize=ReleaseSmall
	ls -l zig-out/bin
	file zig-out/bin/lights
