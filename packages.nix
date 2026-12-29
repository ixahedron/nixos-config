{ pkgs, ... }:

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
    jq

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
    claude-code
  ];
in {
  environment.systemPackages = install;
}
