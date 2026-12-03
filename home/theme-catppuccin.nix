{ pkgs, system, ... }:

let
  scale = (builtins.head system.asta.hardware.monitors).scale;
in
{
  home.packages = with pkgs; [
    nerd-fonts.caskaydia-mono
    cascadia-code
  ];

  # hyprland
  wayland.windowManager.hyprland.plugins = [
    pkgs.hyprlandPlugins.hyprfocus
  ];
  wayland.windowManager.hyprland.extraConfig = ''
    hl.config({
      ecosystem = {
        no_update_news = true,
      },
      input = {
        float_switch_override_focus = 0,
        follow_mouse = 2,
      },
      xwayland = {
        force_zero_scaling = true,
      },
      decoration = {
        blur = {
          enabled = true,
          passes = 3,
          size = 8,
        },
        shadow = {
          color = 0x1a000000,
          enabled = true,
          range = 15,
          render_power = 2,
        },
      },
      general = {
        border_size = 0,
      },
      plugin = {
        hyprfocus = {
          animate_floating = true,
          keyboard_focus_animation = "flash",
          mouse_focus_animation = "flash",
        },
      },
    })

    hl.env("XCURSOR_SIZE", "24")
    hl.env("HYPRCURSOR_SIZE", "24")
    hl.env("GDK_SCALE", "${(builtins.toString scale)}")

    hl.animation({
      leaf = "windows",
      enabled = true,
      speed = 1,
      bezier = "default",
      style = "popin",
    })
    hl.animation({
      leaf = "workspaces",
      enabled = true,
      speed = 2,
      bezier = "default",
      style = "slide",
    })
    hl.animation({
      leaf = "fade",
      enabled = false,
      speed = 1,
      bezier = "default",
    })

    hl.layer_rule({
      match = { namespace = "waybar" },
      blur = true,
    })
    hl.layer_rule({
      match = { namespace = "launcher" },
      blur = true,
    })
  '';

  home.file.".config/tofi/config".source = ../res/glassmorphism/tofi;
  home.file.".config/waybar/style.css".source = ../res/catppuccin/waybar.css;
  home.file.".config/discocss/custom.css".source = ../res/catppuccin/discord.css;
  home.file.".config/vesktop/themes/catppuccin.css".source = ../res/catppuccin/discord.css;

  # bitmap fonts
  fonts.fontconfig.enable = true;
  home.file.".local/share/fonts/misc/cozette.bdf".source = ../res/cozette.bdf;
  home.file.".local/share/fonts/misc/cozette_hidpi.bdf".source = ../res/cozette_hidpi.bdf;
  home.file.".local/share/fonts/misc/spleen-5x8.bdf".source = ../res/spleen-5x8.bdf;
  home.file.".local/share/fonts/misc/spleen-6x12.bdf".source = ../res/spleen-6x12.bdf;
  home.file.".local/share/fonts/misc/spleen-8x16.bdf".source = ../res/spleen-8x16.bdf;
  home.file.".local/share/fonts/misc/spleen-12x24.bdf".source = ../res/spleen-12x24.bdf;
  home.file.".local/share/fonts/misc/spleen-16x32.bdf".source = ../res/spleen-16x32.bdf;
  home.file.".local/share/fonts/misc/spleen-32x64.bdf".source = ../res/spleen-32x64.bdf;

  # theme
  programs.helix.settings.theme = "catppuccin";
  home.file.".config/helix/themes/catppuccin.toml".source = ../res/catppuccin/helix.toml;
  home.file.".config/hypr/hyprpaper.conf".text = ''
    wallpaper {
      monitor =
      path = ${../res/glassmorphism/neoncity.jpg}
    }
  '';
  home.file.".config/dunst/dunstrc".source = ../res/catppuccin/dunstrc;
  home.file.".config/rofi/config.rasi".source = ../res/catppuccin/rofi/config.rasi;
  home.file.".local/share/rofi/themes/theme.rasi".source = ../res/catppuccin/rofi/theme.rasi;

  # terminal emulator
  programs.wezterm.extraConfig = ''
    local config = wezterm.config_builder()

    config.dpi = ${builtins.toString (96 * scale * scale)}

    config.font = wezterm.font 'Cascadia Code'
    config.font_size = 10.0

    local editor = os.getenv("EDITOR")

    config.hyperlink_rules = wezterm.default_hyperlink_rules()
    table.insert(config.hyperlink_rules, {
      regex = [[(\b|\/)[^\s:]*\b:\d+(:\d+)?\b]],
      format = "$EDITOR:$0",
    })
    wezterm.on("open-uri", function(window, pane, uri)
      local start, match_end = uri:find("$EDITOR:")
      if start == 1 then
        local file = uri:sub(match_end + 1)
        pane:window():spawn_tab {
          args = {"${pkgs.direnv}/bin/direnv", "exec", ".", editor, file},
        }
        return false
      end
    end)
    config.keys = {
      {
        key = 'e',
        mods = 'SUPER',
        action = wezterm.action.SpawnCommandInNewTab {
          args = {"${pkgs.direnv}/bin/direnv", "exec", ".", editor},
        },
      },
    }

    config.force_reverse_video_cursor = true
    config.force_reverse_video_selection = true
    config.check_for_updates = false

    config.colors = {
      foreground = '#cdd6f4',
      background = '#1e1e2e',

      cursor_border = '#cdd6f4',

      ansi = {
        '#1e1e2e',
        '#eba0ac',
        '#a6e3a1',
        '#f9e2af',
        '#89b4fa',
        '#f5c2e7',
        '#94e2d5',
        '#bac2de',
      },
      brights = {
        '#585b70',
        '#eba0ac',
        '#a6e3a1',
        '#f9e2af',
        '#89b4fa',
        '#f5c2e7',
        '#94e2d5',
        '#a6adc8',
      },
    }

    config.enable_tab_bar = false
    config.window_background_opacity = 0.6

    return config
  '';

  programs.alacritty.settings = {
    window.opacity = 0.8;

    font.normal.family = "Spleen";
    font.size = 8.0;

    font.offset.x = 1;
    font.offset.y = 0;

    cursor.style.shape = "Beam";

    colors = {
      primary.foreground = "#cdd6f4";
      primary.background = "#1e1e2e";

      normal.black   = "#1e1e2e";
      normal.red     = "#eba0ac";
      normal.green   = "#a6e3a1";
      normal.yellow  = "#f9e2af";
      normal.blue    = "#89b4fa";
      normal.magenta = "#f5c2e7";
      normal.cyan    = "#94e2d5";
      normal.white   = "#bac2de";

      bright.black   = "#585b70";
      bright.red     = "#eba0ac";
      bright.green   = "#a6e3a1";
      bright.yellow  = "#f9e2af";
      bright.blue    = "#89b4fa";
      bright.magenta = "#f5c2e7";
      bright.cyan    = "#94e2d5";
      bright.white   = "#a6adc8";
    };
  };

  # cursor
  home.pointerCursor = 
    let 
      getFrom = url: hash: name: {
          enable = true;
          gtk.enable = true;
          x11.enable = true;
          name = name;
          size = 24;
          package = 
            pkgs.runCommand "moveUp" {} ''
              mkdir -p $out/share/icons
              ln -s ${pkgs.fetchzip {
                url = url;
                hash = hash;
              }} $out/share/icons/${name}
          '';
        };
    in
      getFrom 
        "https://github.com/ganwell/dmz-cursors/releases/download/v1.0/dmz-black.tar.xz"
        "sha256-mf60uHFEjWGTk1QZ4AA54g3yJUGipF2ZLNQK7oUGQ4I="
        "DMZ-Black";
}
