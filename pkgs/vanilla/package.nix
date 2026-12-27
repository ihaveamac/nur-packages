# Originally taken from: https://github.com/vanilla-wiiu/vanilla/pull/78/commits/b05ea5de2bffded6abe2ff4994bd3de56db1ff97

{
  stdenv,
  lib,
  fetchFromGitHub,
  makeWrapper,
  cmake,
  pkg-config,
  git,
  openssl,
  gtk4,
  libx11,
  libtiff,
  networkmanager,
  util-linux,
  libnl,
  SDL2,
  SDL2_ttf,
  SDL2_image,
  ffmpeg,
  libxml2,
  libwebp,
  polkit,
  libGL,
  libdrm,
  host-spawn,
  writeScript,
}:
let
  hostap = fetchFromGitHub {
    owner = "vanilla-wiiu";
    repo = "drc-hostap";
    rev = "257096accc39f9c2750a7718ff5751108d15f668";
    hash = "sha256-M0V8y+dkPSM4TY3D9HYTkFCuKp9FVczQ44wDh9qi3GY=";
    leaveDotGit = true;
    passthru = {
      # to allow nix-update to work
      pname = "drc-hostap";
      version = "2.6-unstable-2026-08-24";
      src = hostap;
    };
  };
  polkit-bwrap-workaround = writeScript "polkit-bwrap-workaround" ''
    ${host-spawn}/bin/host-spawn /run/wrappers/bin/pkexec "$@"
  '';
in
stdenv.mkDerivation rec {
  pname = "vanilla";
  version = "continuous-unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "vanilla-wiiu";
    repo = pname;
    rev = "9f205694e2f940278ae335adb370c8b660aa7195";
    hash = "sha256-Ca/6R/1WLD44ArWhnPJ3CcPDyIihe32FUSpW4DgUES8=";
  };

  passthru = { inherit hostap; };

  nativeBuildInputs = [
    cmake
    pkg-config
    git
    makeWrapper
  ];

  buildInputs = [
    openssl
    libx11
    libtiff
    networkmanager
    libnl
    SDL2
    SDL2_ttf
    SDL2_image
    ffmpeg
    libxml2
    libwebp
    polkit
    libGL
    libdrm
  ];

  #patches = [ ./fix-sdl2-include.patch ];

  env.NIX_CFLAGS_COMPILE = "-Wno-format-security";

  postPatch = ''
    substituteInPlace pipe/linux/CMakeLists.txt \
        --replace-fail "https://github.com/vanilla-wiiu/drc-hostap.git" "${hostap}"
    sed -i "s/checkout [0-9a-f]*$/checkout fetchgit/" pipe/linux/CMakeLists.txt
  '';

  postInstall = ''
    mkdir -p $polkit/share/polkit-1/{actions,rules.d}
    cp ${./com.mattkc.vanilla.policy} $polkit/share/polkit-1/actions/com.mattkc.vanilla.policy
    cp ${./com.mattkc.vanilla.rules} $polkit/share/polkit-1/rules.d/com.mattkc.vanilla.rules
    substituteInPlace $polkit/share/polkit-1/actions/com.mattkc.vanilla.policy \
      --replace-fail VANILLA_PIPE_PATH $out/bin/vanilla-pipe

    mkdir $out/share/vanilla/polkit-host-spawn-wrapper
    ln -s ${host-spawn}/bin/host-spawn $out/share/vanilla/polkit-host-spawn-wrapper/pkexec
    #ln -s ${polkit-bwrap-workaround} $out/share/vanilla/polkit-host-spawn-wrapper/pkexec
    wrapProgram $out/bin/vanilla --prefix PATH : $out/share/vanilla/polkit-host-spawn-wrapper
  '';

  outputs = [
    "out"
    "polkit"
  ];

  meta = with lib; {
    description = "A software clone of the Wii U GamePad for Linux";
    homepage = "https://github.com/vanilla-wiiu/vanilla";
    license = licenses.gpl2;
    platforms = platforms.linux;
    mainProgram = "vanilla";
  };
}
