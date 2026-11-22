{
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  cairo,
  pango,
  lib,
  ...
}:
rustPlatform.buildRustPackage rec {
  pname = "ndlm";
  version = "1.1.0";
  src = fetchFromGitHub {
    owner = "ivandimitrov8080";
    repo = "ndlm";
    rev = "d2e7e3b573a69458525879f541fda45348775537";
    hash = "sha256-u5LexHgqgz7s40VrpwKVvQslpMsCnjVuJ4lLiT7yl80=";
  };
  nativeBuildInputs = [
    pkg-config
  ];
  buildInputs = [
    cairo
    pango.dev
  ];
  cargoDeps = rustPlatform.importCargoLock {
    lockFile = src + "/Cargo.lock";
    allowBuiltinFetchGit = true;
  };
  cargoHash = null;
  meta = {
    description = "Not (so) dummy login manager";
    homepage = "https://github.com/ivandimitrov8080/ndlm";
    license = lib.licenses.mit;
    mainProgram = pname;
  };
}
