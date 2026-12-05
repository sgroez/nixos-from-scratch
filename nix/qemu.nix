{ pkgs, image }:

pkgs.writeShellApplication {
  name = "nixos-from-scratch-qemu";

  runtimeInputs = [
    pkgs.qemu
  ];

  text = ''
    VARS=$(mktemp)
    trap 'rm -f "$VARS"' EXIT

    cp ${pkgs.OVMF.fd}/FV/OVMF_VARS.fd "$VARS"

    qemu-system-x86_64 \
      -machine q35 \
      -cpu max \
      -m 2048 \
      -smp 2 \
      -drive if=pflash,format=raw,readonly=on,file=${pkgs.OVMF.fd}/FV/OVMF_CODE.fd \
      -drive if=pflash,format=raw,file="$VARS" \
      -drive file=${image}/nixos-from-scratch.img,format=raw,if=virtio,snapshot=on \
      -serial mon:stdio \
      -display none
  '';
}

