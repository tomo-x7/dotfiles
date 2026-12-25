# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:
let
  ageKeyFile = "/var/lib/sops/key.txt";
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "tomo-nix"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager = {
  	enable = true;
    ensureProfiles = {
      environmentFiles = [
        config.sops.secrets."wifi-env".path
      ];
      profiles = {
        "Home-WiFi" = {
          connection = {
            id = "Home-WiFi";
            type = "wifi";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "$WIFI_HOME_SSID";
          };
          wifi-security = {
            key-mgmt = "sae";
            psk = "$WIFI_HOME_PSK";
            pmf = 3;
          };
        };
        "MMA-WiFi" = {
          connection = {
            id = "MMA-WiFi";
            type = "wifi";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "$WIFI_MMA_SSID";
          };
          wifi-security = {
            key-mgmt = "wpa-eap";
          };
          "802-1x" = {
            eap = "peap";
            identity = "$WIFI_MMA_USERNAME";
            phase2-auth = "mschapv2";
            password = "$WIFI_MMA_PASSWORD";
          };
        };
        "UECWireless" = {
          connection = {
            id = "UECWireless";
            type = "wifi";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "UECWireless";
          };
          wifi-security = {
            key-mgmt = "wpa-eap";
          };
          "802-1x" = {
            eap = "peap";
            identity = "$WIFI_UEC_USERNAME";
            phase2-auth = "mschapv2";
            password = "$WIFI_UEC_PASSWORD";
          };
        };
      };
    };
  };

  hardware.bluetooth.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = "jp106";
    #useXkbConfig = true; # use xkb.options in tty.
  };

  # Configure keymap in X11
  services.xserver.xkb.layout = "jp";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.tomo = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" "audio" "input" "bluetooth"]; # Enable ‘sudo’ for the user.
    shell = pkgs.fish;
  };

  environment.systemPackages = with pkgs; [
    wget
    git
    libreoffice
    firefox
    micro
    tree
    home-manager
    fastfetch
    dnsutils
    pavucontrol
    adwaita-icon-theme
    bluez
    bluetui
    avahi
    file-roller
    unzip
    _7zz
    loupe
    grim
    satty
  ];

  programs.fish.enable = true;

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  programs.xfconf.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  i18n.inputMethod.enable = true;
  i18n.inputMethod.type = "fcitx5";
  i18n.inputMethod.fcitx5.waylandFrontend = true;
  i18n.inputMethod.fcitx5.addons = [ pkgs.fcitx5-mozc ];
  i18n.inputMethod.fcitx5.settings.inputMethod = {
    GroupOrder = {
      "0" = "Default";
    };
    "Groups/0" = {
      Name = "Default";
      "Default Layout" = "us";
      DefaultIM = "mozc";
    };
    "Groups/0/Items/0" = {
      Name = "keyboard-us";
      Layout = "";
    };
    "Groups/0/Items/1" = {
      Name = "mozc";
      Layout = "";
    };
  };

  sops = {
  	age.keyFile = ageKeyFile;
  	defaultSopsFile = ./secrets/secrets.yaml;
    secrets = {
      "wifi-env" = {};
    };
  };

  environment.sessionVariables = {
    EDITOR = "micro";  	
  };

  fonts = {
    # 必要最低限の日本語 CJK フォントをインストール
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      font-awesome_4
    ];
  
    # システム全体のフォールバック順序を日本語優先にする
    fontconfig = {
      defaultFonts = {
        serif = [ "Noto Serif CJK JP" "Noto Serif" ];
        sansSerif = [ "Noto Sans CJK JP" "Noto Sans" ];
        monospace = [ "Noto Sans Mono CJK JP" "Noto Sans Mono" ];
      };
    };
  };

  services.tlp = {
    enable = true;
    pd.enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      AMD_CORE_BOOST_ON_AC = 1;
      AMD_CORE_BOOST_ON_BAT = 0;
      RADEON_DPM_PERF_LEVEL_ON_AC = "high";
      RADEON_DPM_PERF_LEVEL_ON_BAT = "low";
      PLATFORM_PROFILE_ON_AC = "performance";
      PLATFORM_PROFILE_ON_BAT = "low-power";
      WIRELESS_POWER_SAVING_ON_AC = 1;
      WIRELESS_POWER_SAVING_ON_BAT = 5;
      SOUND_POWER_SAVE_ON_AC = 0;
      SOUND_POWER_SAVE_ON_BAT = 1;
      USB_AUTOSUSPEND = 1;
      USB_DENYLIST = "0b95:1790";
    };
  };

  programs.nix-ld.enable = true;
  nixpkgs.config.allowUnfree = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
  nix.settings.experimental-features = [ "nix-command" "flakes" ];


  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/53e8bee4-b72f-4227-88a8-ef48ae9ff588";
    fsType = "btrfs";
    options = [ "defaults" "nofail" ];
  };
}
