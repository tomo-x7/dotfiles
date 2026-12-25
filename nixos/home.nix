{ config, pkgs, inputs, ... }:

{
  home.username = "tomo";
  home.homeDirectory = "/home/tomo";
  home.stateVersion = "26.11";
  home.packages = with pkgs; [
    gimp
    wezterm
    vscode
    pnpm_11
    nodejs_26
    inputs.wl_shimeji.packages.${stdenv.hostPlatform.system}.default
    inputs.wl_shimeji_sway.packages.${stdenv.hostPlatform.system}.default
    sway-contrib.grimshot
  ];
  programs.git = {
    enable = true;
    settings.user = {
      name = "tomo-x7";
      email = "158121497+tomo-x7@users.noreply.github.com";
    };
  };
  
  xdg.configFile = {
    "sway/config".source = ../sway/config;
    "waybar".source = ../waybar;
  };

  programs.waybar = {
    enable = true;
    
  };
  gtk = {
    enable = true;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    cursorTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
  };

  home.sessionVariables = {
    PNPM_HOME = "$HOME/.local/share/pnpm";
  };

  home.sessionPath = [
    "$HOME/.local/share/pnpm/bin"
    "$HOME/.local/share/pnpm"
  ];

  programs.home-manager.enable = true;
  programs.neovim = {
    enable = true;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "image/png"  = "org.gnome.Loupe.desktop";
      "image/jpeg" = "org.gnome.Loupe.desktop";
      "image/webp" = "org.gnome.Loupe.desktop";
      "image/gif"  = "org.gnome.Loupe.desktop";
      "image/bmp"  = "org.gnome.Loupe.desktop";
    };
  };
}
