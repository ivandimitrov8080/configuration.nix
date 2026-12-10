_final: prev:
let
  inherit (prev) callPackage;
  hasNixvim = prev ? nixvim;
in
{
  screenshot = callPackage ./screenshot { };
  faenza = callPackage ./faenza { };
  volume = callPackage ./volume { };
  ndlm = callPackage ./ndlm { };
  english-words = callPackage ./english-words { };
  askpass = callPackage ./askpass { };
  rofrecently = callPackage ./rofrecently { };
  notmuch-ics-import = callPackage ./notmuch-ics-import { };
  scenefx = prev.scenefx.overrideAttrs (_old: {
    patches = ./scenefx.patch;
  });
  wlroots_0_20 = prev.wlroots_0_20.overrideAttrs (_old: {
    patches = ./wlroots.patch;
  });
  wpaperd = prev.wpaperd.overrideAttrs (_old: {
    patches = ./wpaperd.patch;
  });
}
// (prev.lib.optionalAttrs hasNixvim {
  nixvim = callPackage ./nixvim { inherit (prev) nixvim; };
})
