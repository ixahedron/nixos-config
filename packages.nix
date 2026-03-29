{ ... }:
{ pkgs, ... }:
# List packages installed in system profile. To search by name, run:
# $ nix search wget
let
  install = with pkgs; [
    gitFull
    git-absorb
    vim-full
    screen
    tmux
    escrotum
    direnv

    htop
    mosh
    autossh
    acpi
    httpie
    iptables
    ncurses
    sshfs-fuse
    wget
    curl

    unrar
    unzip
    zip

    linuxConsoleTools
    gnumake
    binutils-unwrapped
    psmisc
    lm_sensors
    tcpdump
    strace
    traceroute
    nmap
    openssl

    gnupg
    pinentry-all

    gcc

    ghc
    zlib

    pciutils
    clinfo
    patchelf

    vscode.fhs

  ];
in {

  environment.systemPackages = install;
}
