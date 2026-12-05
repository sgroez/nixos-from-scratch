{ pkgs }:
let
  #dependencies
  inherit (pkgs) lib;
  uuidgen = import ./helpers/uuidgen.nix;
  mibToSectors = import ./helpers/mibToSectors.nix;

  rawPartitions = [
    (pkgs.callPackage ./esp { })
  ];

  partitionLayout =
    lib.foldl'
      (
        acc: part:
        let
          uuid = part.uuid or (uuidgen "nixos-from-scratch:${part.name}");
          start = acc.nextStart;
          size = part.size; # in MiB
        in
        {
          nextStart = start + size;
          items = acc.items ++ [
            (
              part
              // {
                inherit start size uuid;
              }
            )
          ];
        }
      )
      {
        nextStart = 1;
        items = [ ];
      }
      rawPartitions;

  partitions = partitionLayout.items;

  #overall disk size = end of the last partition + 1 MiB for the backup GPT header at the end
  diskSizeMib = partitionLayout.nextStart + 1;
  diskPath = "nixos-from-scratch.img";
in
pkgs.runCommand "create-image"
  {
    nativeBuildInputs = [
      pkgs.util-linux
    ];
  }
  ''
    mkdir -p $out

    # create disk with dynamic size
    truncate -s ${toString diskSizeMib}M ${diskPath}

    # create dynamic partition table
    sfdisk ${diskPath} <<EOF
    label: gpt
    unit: sectors

    ${lib.concatMapStringsSep "\n" (
      p:
      "start=${toString (mibToSectors p.start)}, size=${toString (mibToSectors p.size)}, type=${p.type}, uuid=${p.uuid}, name=${p.name}"
    ) partitions}
    EOF

    # dynamically write each partition image into its calculated offset
    ${lib.concatMapStringsSep "\n" (
      p: "dd if=${p.content} of=${diskPath} bs=1M seek=${toString p.start} conv=notrunc"
    ) partitions}

    mv ${diskPath} "$out/nixos-from-scratch.img"
  ''
