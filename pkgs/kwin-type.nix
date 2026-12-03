{
  fetchgit,
  stdenv,
  dbus,
  libei,
  pkg-config,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "kwin-type";
  version = "0.2";
  src = fetchgit {
    url = "https://git.zx2c4.com/kwin-type";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LxJlIVJAIZONicxnnnOeNemnaccwuPbgrGKV1Poq7aQ=";
  };
  makeFlags = [ "PREFIX=${placeholder "out"}" ];
  nativeBuildInputs = [
    pkg-config
  ];
  buildInputs = [
    dbus
    libei
  ];
})
