{ config, pkgs, ... }:

let
  # Tokyo Night Color Palette
  tn = {
    bg = "#1a1b26";
    bg_dark = "#16161e";
    fg = "#c0caf5";
    blue = "#7aa2f7";
    cyan = "#7dcfff";
    magenta = "#bb9af7";
    red = "#f7768e";
    yellow = "#e0af68";
    green = "#9ece6a";
    comment = "#565f89";
  };
in
{
  home.username = "alban";
  home.homeDirectory = "/home/alban";
  home.stateVersion = "23.11";

  home.packages = with pkgs; [
    feh
    rofi
    picom
    lxappearance
    terminator    # Replaced Kitty with Terminator for older GPUs
  ];

  # Inject Tokyo Night Theme into Terminator
  xdg.configFile."terminator/config".text = ''
    [global_config]
      title_hide_sizetext = True
    [keybindings]
    [profiles]
      [[default]]
        background_color = "${tn.bg}"
        background_darkness = 0.9
        background_type = transparent
        cursor_color = "${tn.fg}"
        font = JetBrainsMono Nerd Font 11
        foreground_color = "${tn.fg}"
        show_titlebar = False
        palette = "#15161e:${tn.red}:${tn.green}:${tn.yellow}:${tn.blue}:${tn.magenta}:${tn.cyan}:#a9b1d6:#414868:${tn.red}:${tn.green}:${tn.yellow}:${tn.blue}:${tn.magenta}:${tn.cyan}:${tn.fg}"
        use_system_font = False
  '';

 # Kitty Terminal
 #programs.kitty = {
     #enable = true;
     #theme = "Tokyo Night";
     #font = {
       #name = "JetBrainsMono Nerd Font";
       #size = 12;
     #};
     #settings = {
       #background_opacity = "0.9";
       #window_padding_width = 10;
     #};
    #};




  # i3 Window Manager
  xsession.windowManager.i3 = {
    enable = true;
    config = {
      modifier = "Mod4"; # Windows key
      terminal = "terminator"; # Using Terminator now
      #terminal = "kitty"; # disabled for old configs

      fonts = { names = [ "JetBrainsMono Nerd Font" ]; size = 11.0; };

      gaps = { inner = 8; outer = 2; };
      window.border = 2;
      window.titlebar = false;

      colors = {
        focused = { border = tn.blue; background = tn.blue; text = tn.bg; indicator = tn.cyan; childBorder = tn.blue; };
        focusedInactive = { border = tn.bg_dark; background = tn.bg_dark; text = tn.fg; indicator = tn.bg_dark; childBorder = tn.bg_dark; };
        unfocused = { border = tn.bg_dark; background = tn.bg_dark; text = tn.comment; indicator = tn.bg_dark; childBorder = tn.bg_dark; };
        urgent = { border = tn.red; background = tn.red; text = tn.bg; indicator = tn.red; childBorder = tn.red; };
      };

      startup = [
        { command = "systemctl --user restart picom"; always = true; notification = false; }
        { command = "feh --bg-fill ~/Pictures/wallpaper.jpg"; always = true; notification = false; }
      ];

      bars = [{
        position = "bottom";
        statusCommand = "${pkgs.i3status-rust}/bin/i3status-rs ~/.config/i3status-rust/config-default.toml";
        fonts = { names = [ "JetBrainsMono Nerd Font" ]; size = 11.0; };
        colors = {
          background = tn.bg_dark; statusline = tn.fg; separator = tn.comment;
          focusedWorkspace = { border = tn.blue; background = tn.blue; text = tn.bg; };
          activeWorkspace = { border = tn.comment; background = tn.comment; text = tn.fg; };
          inactiveWorkspace = { border = tn.bg_dark; background = tn.bg_dark; text = tn.comment; };
          urgentWorkspace = { border = tn.red; background = tn.red; text = tn.bg; };
        };
      }];
    };
  };

  # Bar
  programs.i3status-rust = {
    enable = true;
    bars.default = {
      theme = "tokyo-night";
      icons = "awesome6";
      blocks = [
        { block = "cpu"; interval = 1; format = " $icon $barchart "; }
        { block = "memory"; format = " $icon $mem_used "; }
        { block = "time"; interval = 60; format = " $icon $timestamp.datetime(f:'%a %d %b %R') "; }
      ];
    };
  };

  # Rofi
  programs.rofi = {
    enable = true;
    theme = builtins.toFile "tokyonight.rasi" ''
      * { bg: #1a1b26; bg-alt: #16161e; fg: #c0caf5; blue: #7aa2f7; background-color: @bg; text-color: @fg; }
      window { border: 2px; border-color: @blue; border-radius: 8px; padding: 15px; width: 40%; }
      element { padding: 8px; border-radius: 4px; }
      element selected { background-color: @blue; text-color: @bg; }
    '';
  };

  # Picom (Optimized for older computers)
  services.picom = {
    enable = true;
    backend = "xrender"; # Safest for Intel GMA 4500MHD
    #vSync = true; # disabled for old configs
    #backend = "glx"; # disabled for old configs
    vSync = false;       # Disable vsync to save CPU cycles
    settings = {
      corner-radius = 8; # Keep rounded corners, but disable heavy blur
      # blur = { method = "dual_kawase"; strength = 5; }; # disabled for old configs
    };
  };

  programs.home-manager.enable = true;
}
