{ pkgs }:
let
  initrdEnv = pkgs.buildEnv {
    name = "initrd-env";
    paths = with pkgs; [
      busybox
    ];
  };

  initrdModules = pkgs.makeModulesClosure {
    rootModules = [
      # Storage controllers
      "nvme"
      "ahci"
      "sd_mod"
      "sr_mod"
      "virtio_blk"
      "virtio_scsi"
      "virtio_pci"
      "virtio_mmio"
      "usb_storage"
      "uas"
      "xhci_pci"
      "ehci_pci"
      "mmc_block"
      "sdhci_pci"
      # Root filesystems
      "ext4"
      "btrfs"
      "erofs"
      "squashfs"
      "overlay"
      # Network drivers (QEMU virtio/e1000 + common Intel/Realtek Ethernet)
      "virtio_net"
      "e1000"
      "e1000e"
      "igb"
      "r8169"
      "af_packet"
    ];
    kernel = pkgs.linux.modules;
    firmware = pkgs.linux-firmware;
  };
in
pkgs.makeInitrd {
  compressor = "zstd";
  contents = [
    {
      object = "${initrdEnv}/bin";
      symlink = "/bin";
    }
    {
      object = "${initrdEnv}/sbin";
      symlink = "/sbin";
    }
    {
      object = pkgs.callPackage ./init.nix { };
      symlink = "/init";
    }
    {
      object = pkgs.callPackage ./udhcpc.nix { };
      symlink = "/etc/udhcpc.script";
    }
    {
      object = "${initrdModules}/lib/modules";
      symlink = "/lib/modules";
    }
  ];
}
