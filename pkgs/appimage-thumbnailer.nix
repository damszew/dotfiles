{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
}:
rustPlatform.buildRustPackage rec {
  pname = "appimage-thumbnailer";
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "kem-a";
    repo = "appimage-thumbnailer";
    rev = "v${version}";
    hash = "sha256-dbJhIP2SMRLjr3M+hfvjptS8qlj7hE/aY8l4Wm9vImw=";
  };

  cargoHash = "sha256-0yUSctFqxCPuu+mu7WzWNUz9/SHbTqvlzZd/sr5+rCg=";

  nativeBuildInputs = [pkg-config];
  buildInputs = [zstd];

  # Tests need AppImage fixtures that aren't worth chasing here.
  doCheck = false;

  postInstall = ''
    install -d $out/share/thumbnailers
    sed -e "s|@EXEC_PATH@|$out/bin/appimage-thumbnailer|" \
        -e "s|@TRYEXEC_PATH@|$out/bin/appimage-thumbnailer|" \
        appimage-thumbnailer.thumbnailer.in > $out/share/thumbnailers/appimage-thumbnailer.thumbnailer
  '';

  meta = {
    description = "freedesktop.org thumbnailer for AppImages";
    homepage = "https://github.com/kem-a/appimage-thumbnailer";
    license = lib.licenses.mit;
    mainProgram = "appimage-thumbnailer";
    platforms = lib.platforms.linux;
  };
}
