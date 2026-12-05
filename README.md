# Documentation

## Structure v1
- flake exposes all build targets for different system architectures
- create image using list of partition
(name, size, filesystem type and content)
- split different partitions into smaller pieces by function / module 


## Topics
### TODO

### OPTIONAL
- bootloader configuration
- udev daemon

### DONE
- image partitioning
- initramfs (avoid custom kernel, and maybe enable disk encryption etc.)
