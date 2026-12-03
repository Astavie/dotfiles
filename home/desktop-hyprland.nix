{ pkgs, inputs, lib, system, config, ... }:

let
  platform = pkgs.stdenv.hostPlatform.system;
  scale = (builtins.head system.asta.hardware.monitors).scale;
in
{
  home.packages = with pkgs; [
    hyprpaper                # wallpaper
    tofi                     # app launcher
    grim slurp wl-clipboard  # screenshots
    wf-recorder vlc          # recording
  ];

  programs.wezterm = {
    enable = true;
    package = inputs.wezterm.packages.${platform}.default.overrideAttrs (final: prev: {
      patches = [(
        pkgs.fetchpatch {
          url = "https://patch-diff.githubusercontent.com/raw/wez/wezterm/pull/4093.patch";
          hash = "sha256-kk1OuP8Vh6gs9+vk8CNcrRMXqyCvU2qs41OG9uJAAFk=";
        }
      )];
    });
  };

  asta.autorun = [
    "hyprpaper"
    "waybar"
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    package = pkgs.unstable.hyprland;
    configType = "lua";

    extraConfig = let
      monitors = builtins.map (monitor: ''
        hl.monitor({
          output = "${monitor.portname}",
          mode = "${builtins.toString monitor.width}x${builtins.toString monitor.height}@${builtins.toString monitor.refreshRate}",
          position = "${builtins.toString monitor.x}x${builtins.toString monitor.y}",
          scale = "${builtins.toString monitor.scale}",
          transform = ${builtins.toString monitor.transform}
        })
      '') system.asta.hardware.monitors;
      autostart = builtins.map (cmd: "  hl.exec_cmd(\"${cmd}\")\n") config.asta.autorun;
    in ''
      ${lib.concatStrings monitors}

      hl.on("hyprland.start", function()
      ${lib.concatStrings autostart}end)

      hl.config({
        ecosystem = {
          no_update_news = true,
        },
        input = {
          follow_mouse = 2,
        },
        xwayland = {
          force_zero_scaling = true,
        },
      })

      hl.env("XCURSOR_SIZE", "24")
      hl.env("HYPRCURSOR_SIZE", "24")
      hl.env("GDK_SCALE", "${(builtins.toString scale)}")

      local mod = "SUPER"
      local term = "wezterm"

      hl.bind(mod .. " + SHIFT + Q", hl.dsp.exit())

      hl.bind(mod .. " + Space", hl.dsp.exec_cmd("tofi-drun --drun-launch=true"))
      hl.bind(mod .. " + return", hl.dsp.exec_cmd(term))
      hl.bind(mod .. " + Y", hl.dsp.exec_cmd(term .. " -e fish -C yazi"))

      hl.bind(mod .. " + P", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mod .. " + P", hl.dsp.window.pin())
      hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
      hl.bind(mod .. " + Q", hl.dsp.window.close())

      -- screenshot / recording
      hl.bind(mod .. " + SHIFT + P", hl.dsp.exec_cmd("grim -g \"$(slurp)\" -t png - | wl-copy  -t image/png"))
      hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd("${pkgs.writeShellScript "record.sh" ''
          pkill --euid "$USER" --signal SIGINT wf-recorder && exit
          Coords=$(slurp) || exit
          rm -f "/home/$USER/new.mp4"
          wf-recorder -audio=easyeffects_sink.monitor -g "$Coords" -f "/home/$USER/new.mp4" || exit
          vlc "/home/$USER/new.mp4"
        ''}"))
      hl.bind(mod .. " + SHIFT + A", hl.dsp.exec_cmd("${pkgs.writeShellScript "audio.sh" ''
          pkill --euid "$USER" --signal SIGINT pw-cat && exit
          rm -f "/home/$USER/new.wav"
          pw-cat --record --target=85 "/home/$USER/new.wav"
          vlc "/home/$USER/new.wav"
        ''}"))

      -- window movement
      hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
      hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
      hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
      hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
      hl.bind(mod .. " + M", hl.dsp.focus({ monitor = "+1" }))

      hl.bind(mod .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
      hl.bind(mod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }))
      hl.bind(mod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }))
      hl.bind(mod .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
      hl.bind(mod .. " + SHIFT + M", hl.dsp.window.move({ monitor = "+1" }))

      hl.bind(mod .. " + comma", hl.dsp.focus({ workspace = "m-1" }))
      hl.bind(mod .. " + period", hl.dsp.focus({ workspace = "m+1" }))
      hl.bind(mod .. " + SHIFT + comma", hl.dsp.window.move({ workspace = "m-1" }))
      hl.bind(mod .. " + SHIFT + period", hl.dsp.window.move({ workspace = "m+1" }))
      hl.bind(mod .. " + N", hl.dsp.focus({ workspace = "emptym" }))
      hl.bind(mod .. " + SHIFT + N", hl.dsp.window.move({ workspace = "emptym" }))

      hl.bind(mod .. " + mouse:272", hl.dsp.window.drag())
      hl.bind(mod .. " + mouse:273", hl.dsp.window.resize())
    '';
  };

  programs.waybar = {
    enable = true;
    package = pkgs.unstable.waybar;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 24;
        output = builtins.map (monitor: monitor.portname) system.asta.hardware.monitors;
        modules-left = [ "hyprland/workspaces" ];
        modules-center = [ "hyprland/window" ];
        modules-right =
          [ "tray" "wireplumber" "memory" "cpu" "temperature" ] ++
          lib.optionals (system.asta.hardware.laptop) [ "battery" ] ++
          [ "clock" "custom/power" ];     
        "hyprland/workspaces" = {
          format = "{id} {windows} ";
          format-window-separator = " ";
          window-rewrite-default = "";
          window-rewrite = {
            "title<.*youtube.*>" = "󰗃";
            "title<.*github.*>" = "󰊤";
            "title<.*reddit.*>" = "󰑍";
            "zen" = "";
            "title<hx .*>" = "󰅩";
            "steam" = "";
            "vesktop" = "";
            "vlc" = "󰕼";
            "kdenlive" = "";
            "gimp" = "";
            "obs" = "󱜠";
            "prismlauncher" = "󰍳";
            "title<Minecraft .*>" = "󰍳";
          };
        };
        memory = {
          format = " {icon}";
          format-icons = ["   " "▏  " "▎  " "▍  " "▌  " "▋  " "▊  " "▉  " "█  " "█▏ " "█▍ " "█▌ " "█▋ " "█▊ " "█▉ " "██ " "██▏" "██▎" "██▍" "██▌"];
          tooltip-format = "{used:0.1f}GiB / {total:0.1f}GiB";
        };
        cpu = {
          format = " {icon}";
          format-icons = ["   " "▏  " "▎  " "▍  " "▌  " "▋  " "▊  " "▉  " "█  " "█▏ " "█▍ " "█▌ " "█▋ " "█▊ " "█▉ " "██ " "██▏" "██▎" "██▍" "██▌"];
        };
        temperature = {
          format = "{icon}";
          format-icons = ["   " " ▏  " " ▎  " " ▍  " " ▌  " " ▋  " " ▊  " " ▉  " " █  " " █▏ " " █▍ " " █▌ " " █▋ " " █▊ " " █▉ " " ██ " " ██▏" " ██▎" " ██▍" " ██▌"];
        };
        wireplumber = {
          format = "{icon}";
          format-icons = ["󰸈    " "󰕿 ▏  " "󰕿 ▎  " "󰕿 ▍  " "󰕿 ▌  " "󰕿 ▋  " "󰕿 ▊  " "󰕿 ▉  " "󰕿 █  " "󰕿 █▏ " "󰖀 █▍ " "󰖀 █▌ " "󰖀 █▋ " "󰖀 █▊ " "󰖀 █▉ " "󰕾 ██ " "󰕾 ██▏" "󰕾 ██▎" "󰕾 ██▍" "󰕾 ██▌"];
          format-muted = "󰸈    ";
          tooltip = true;
          tooltip-format = "{volume}%";
          scroll-step = 5;
          on-click = "pavucontrol";
        };
        battery = {
          format = "{icon}";
          format-icons = ["󰂎    " "󰂎 ▏  " "󰂎 ▎  " "󰂎 ▍  " "󰂎 ▌  " "󱊡 ▋  " "󱊡 ▊  " "󱊡 ▉  " "󱊡 █  " "󱊡 █▏ " "󱊢 █▍ " "󱊢 █▌ " "󱊢 █▋ " "󱊢 █▊ " "󱊢 █▉ " "󱊣 ██ " "󱊣 ██▏" "󱊣 ██▎" "󱊣 ██▍" "󱊣 ██▌"];
        };
        clock = {
          format = "{:%H:%M}";
          format-alt = "{:%A, %B %d, %Y (%R)}";
          tooltip-format = "<tt><small>{calendar}</small></tt>"; 
          calendar = {
            mode = "month";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span color='#ffead3'><b>{}</b></span>";
              days = "<span color='#ecc6d9'><b>{}</b></span>";
              weeks = "<span color='#99ffdd'><b>W{}</b></span>";
              weekdays = "<span color='#ffcc66'><b>{}</b></span>";
              today = "<span color='#ff6699'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-click-forward = "tz_up";
            on-click-backward = "tz_down";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };
        "custom/power" = {
          format = " 󰤄 ";
          tooltip = false;
          on-click = "systemctl suspend";
        };
      };
    };
  };
}
