# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      <home-manager/nixos>
    ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.derik = import ./derik.nix;
  home-manager.users.cossen = import ./cossen.nix;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Sao_Paulo";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [ ]; # add engines if you need CJK etc.
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = false;

  # GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Stremio's launcher is D-Bus activated; session D-Bus doesn't see home-manager profiles.
  services.dbus.packages = [ pkgs.stremio-linux-shell ];

  environment.gnome.excludePackages = with pkgs; [ epiphany geary gnome-tour totem ];

  # GNOME defaults: no mouse acceleration, window buttons, extensions.
  programs.dconf.profiles.user.databases = [{
    settings = {
      "org/gnome/desktop/peripherals/mouse".accel-profile = "flat";
      "org/gnome/desktop/wm/preferences".button-layout = ":minimize,maximize,close";
      "org/gnome/shell".enabled-extensions = [
        "appindicatorsupport@rgcjonas.gmail.com"
        "clipboard-indicator@tudmotu.com"
        "dash-to-dock@micxgx.gmail.com"
        "ding@rastersoft.com"
        "tilingshell@ferrarodomenico.com"
      ];
      "org/gnome/shell/extensions/dash-to-dock".dock-fixed = true;
    };
  }];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "alt-intl";
  };

  # Configure console keymap
  console.keyMap = "dvorak";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."derik" = {
    isNormalUser = true;
    description = "Derik";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
  };

  users.users."cossen" = {
    isNormalUser = true;
    description = "Cossen";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Daily rebuild after updating all channels (nixos and home-manager).
  system.autoUpgrade = {
    enable = true;
    flags = [ "--upgrade-all" ];
  };

  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    btop
    curl
    gnome-extension-manager
    gnome-tweaks
    gnomeExtensions.appindicator
    gnomeExtensions.clipboard-indicator
    gnomeExtensions.dash-to-dock
    gnomeExtensions.desktop-icons-ng-ding
    gnomeExtensions.tiling-shell
    ghostty
    git
    lm_sensors
    mpv
    spotify
    sublime4
    vim-full
    wget
    wl-clipboard
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

  # OpenGL/Vulkan support — renamed from hardware.opengl.enable
  # hardware.graphics.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Load nvidia driver for Xorg and Wayland
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Modesetting is required for Wayland (nvidia_drm.modeset=1)
    modesetting.enable = true;

    # Helps with suspend/resume and power-state transition bugs —
    # exactly the kind of issue you're hitting on logout/login
    powerManagement.enable = true;

    # Open kernel modules — only for Turing (RTX 20-series) or newer.
    # Set false if your GPU is older.
    open = true;

    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  environment.etc."vimrc".text = ''
    " Leader
    let mapleader = " "
    let maplocalleader = " "

    " Options
    set number
    set tabstop=4
    set shiftwidth=4
    set termguicolors

    " Clipboard (explicit registers, no unnamedplus)
    nnoremap <Leader>y "+y
    vnoremap <Leader>y "+y
    nnoremap <Leader>Y "+Y
    nnoremap <Leader>p "+p
    nnoremap <Leader>P "+P
    vnoremap <Leader>P "_d"+P

    " Clear search highlight
    nnoremap <Esc> :nohlsearch<CR>

    " Highlight yanked text
    augroup highlight_yank
      autocmd!
      autocmd TextYankPost * silent! lua vim.highlight.on_yank()
    augroup END
  '';

  boot.kernelModules = [ "nct6775" ];

  programs.zsh.enable = true;
  programs.nix-ld.enable = true;

  virtualisation.docker.enable = true;
  hardware.nvidia-container-toolkit.enable = true;

  services.mysql = {
    enable = true;
    package = pkgs.mysql84;
    ensureUsers = [{
      name = "derik";
      ensurePermissions = { "*.*" = "ALL PRIVILEGES"; };
    }];
  };
  # Don't start at boot
  systemd.services.mysql.wantedBy = lib.mkForce [ ];

  nixpkgs.config.permittedInsecurePackages = [
    "openssl-1.1.1w" # Required for sublime4
  ];
}
