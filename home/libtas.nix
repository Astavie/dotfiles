{ pkgs, ... }:

{
  home.packages = [ pkgs.unstable.libtas ];
  asta.backup.directories = [
    "libtas/.local/share/libTAS"
    "libtas/.config/libTAS"
    "libtas/.config/unity3d/Team Cherry/Hollow Knight"
  ];

  # add TAS workspace where everything is a floating window
  wayland.windowManager.hyprland.extraConfig = ''
    hl.bind("SUPER + T", hl.dsp.focus({ workspace = "name:tas" }))
    hl.window_rule({
      match = { workspace = "name:tas" },
      float = true,
    })
  '';
}
