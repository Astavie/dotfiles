{ pkgs, ... }:

{
  programs.nix-ld.libraries = with pkgs; [
    # common requirement for several games
    stdenv.cc.cc.lib

    # from https://github.com/NixOS/nixpkgs/blob/nixos-23.05/pkgs/games/steam/fhsenv.nix#L72-L79
    libxcomposite
    libxtst
    libxrandr
    libxext
    libx11
    libxfixes
    libGL
    libva

    # from https://github.com/NixOS/nixpkgs/blob/nixos-23.05/pkgs/games/steam/fhsenv.nix#L124-L136
    fontconfig
    freetype
    libxt
    libxmu
    libogg
    libvorbis
    SDL
    SDL2_image
    glew_1_10
    libdrm
    libidn
    tbb
    zlib

    # and some extras from me
    libxcursor
    libxkbcommon
    libpulseaudio
    ffmpeg

    # these were additionally needed for headless chromium
    glib
    nspr
    nss
    atk
    dbus
    libxdamage
    libgbm
    expat
    libxcb
    alsa-lib

    # these were additionally needed for chromium
    cups
    cairo
    pango
  ];
}
