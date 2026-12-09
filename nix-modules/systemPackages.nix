
{ config, lib, pkgs, ...}: {

  environment.systemPackages = with pkgs; [

    # gui apps
    # arq # does not work yet 2026-04
    # Rbartender # pulling becuase Bartender is buggy af in version 6
    # bbedit #dies not work yet 2026-04-12
    # brave # seems like this wants to come from the binary
    # discord #also better from the binary
    zed-editor
    zoom-us

 		# cli apps
    awscli2
    # azure-cli # blocked: depends on broken python fabric (invoke>=3)
    cmark-gfm
    cowsay
    exiftool
    gh
    gpp # resume
    # OpenPGP key linting used in the YubiKey/GPG workflow (hokey)
    haskellPackages.hopenpgp-tools
    mas # required by homebrew to install mas items
    mkalias
    multimarkdown
    netlify-cli
    nmap
    pandoc # resume
    vim #required for nix
    # YubiKey CLI: ykman (modern; replaces deprecated yubikey-personalization)
    yubikey-manager
    yubico-piv-tool


  ];
}
