{ pkgs }:
let
  #dependencies
  stage1 = pkgs.callPackage ../stage1 { };
  partitionType = import ../helpers/partitionType.nix;

  osRelease = pkgs.writeText "os-release" ''
    NAME="NixOS From Scratch"
    ID=nixos
    PRETTY_NAME="NixOS From Scratch"
  '';

  # Bundle kernel + initramfs + cmdline into one EFI executable (no bootloader!)
  uki =
    pkgs.runCommand "BOOTX64.EFI"
      {
        nativeBuildInputs = [ pkgs.systemdUkify ];
      }
      ''
        ukify build \
          --linux=${pkgs.linux}/bzImage \
          --initrd=${stage1}/initrd \
          --uname=4${pkgs.linux.modDirVersion} \
          --os-release=${osRelease} \
          --cmdline="console=tty0 console=ttyS0" \
          --output=$out
      '';

  #options
  name = "ESP";
  type = partitionType "ESP";
  size = 512;
  content =
    pkgs.runCommand "create-partition-esp"
      {
        nativeBuildInputs = [
          pkgs.dosfstools
          pkgs.mtools
        ];
      }
      ''
        # create esp
        truncate -s ${toString size}M $out # expand file size
        mkfs.fat -F 32 -n ESP $out # create filesystem

        mmd -i $out ::/EFI ::/EFI/BOOT
        mcopy -i $out ${uki} ::/EFI/BOOT/BOOTX64.EFI
      '';
in
{
  inherit
    name
    type
    size
    content
    ;
}
