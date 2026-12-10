{
  writers,
  lib,
  rofrecently,
  ...
}:
writers.writeNuBin "askpass" {
  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      rofrecently
    ]}"
  ];
} (builtins.readFile ./main.nu)
