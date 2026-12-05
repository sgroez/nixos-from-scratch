seed:
let
  hash = builtins.hashString "sha256" seed;
  p1 = builtins.substring 0 8 hash;
  p2 = builtins.substring 8 4 hash;
  # Set RFC 9562 version nibble to '8' (hash-based UUID)
  p3 = "8" + builtins.substring 13 3 hash;
  # Set RFC 4122/9562 variant nibble to '8', '9', 'a', or 'b'
  variantMap = {
    "0" = "8";
    "1" = "9";
    "2" = "a";
    "3" = "b";
    "4" = "8";
    "5" = "9";
    "6" = "a";
    "7" = "b";
    "8" = "8";
    "9" = "9";
    "a" = "a";
    "b" = "b";
    "c" = "8";
    "d" = "9";
    "e" = "a";
    "f" = "b";
  };
  p4 = variantMap.${builtins.substring 16 1 hash} + builtins.substring 17 3 hash;
  p5 = builtins.substring 20 12 hash;
in
"${p1}-${p2}-${p3}-${p4}-${p5}"
