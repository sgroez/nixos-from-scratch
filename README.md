# Documentation

## Structure v1
- flake exposes all build targets for different system architectures
- create image using list of partition
(name, label, partuuid, size, location, filesystem type and source)
- split different partitions into smaller pieces by function / module 


## Topics
###TODO
- copy kernel modules (drivers to /lib/modules in rootfs)
- root fs
- udev daemon

##OPTIONAL
- bootloader configuration
- init system (pid 1) configuration
- initramfs (avoid custom kernel, and enable disk encryption etc.)

###DONE
- image partitioning
- initrd
