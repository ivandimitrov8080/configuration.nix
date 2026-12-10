{
  writers,
  lib,
  haskellPackages,
  rofi,
  xdg-utils,
  ...
}:
writers.writeNuBin "rofrecently" {
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      haskellPackages.frecently
      rofi
      xdg-utils
    ]}"
  ];
} (builtins.readFile ./main.nu)
