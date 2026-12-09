# home.nix

{ config, pkgs, lib, iglass, ... }:

{
  home.username = "thewellington";
  home.homeDirectory = "/Users/thewellington";
  # Home Manager needs a bit of information about you and the paths it should
  # manage.

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.11";

  # The home.packages option allows you to install Nix packages into your
  # environment.
  # Global Node/npm for ad-hoc use. Per-project versions come from each repo's
  # flake devShell (see templates/node-project/flake.nix).
  home.packages = with pkgs; [
    nodejs_22
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # You can also manage environment variables but you will have to manually
  # source
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/davish/etc/profile.d/hm-session-vars.sh
  #
  # if you don't want to manage your shell through Home Manager.
  home.sessionVariables = {
    # EDITOR = "emacs";
    # GPG_TTY must be set per-shell via $(tty); see programs.zsh.initContent.
  };
  programs.discord.enable = true;

  # Only manage gpg.conf — keep using MacGPG2 (/usr/local/bin/gpg) for the agent
  # and YubiKey. programs.gpg.enable would pull nixpkgs gnupg onto PATH.
  home.file.".gnupg/gpg.conf".text = ''
    auto-key-retrieve
    no-emit-version
    default-key 1C1152E3876FC549385EEE6BEC825C914F9FC214
  '';

  programs.git = {
    enable = true;
    lfs.enable = true;
    # YubiKey-backed OpenPGP key (Ed25519 signing subkey C8B3521270F4173D).
    # Applies to every existing clone and every new repo — no per-repo setup.
    signing = {
      key = "1C1152E3876FC549385EEE6BEC825C914F9FC214";
      signByDefault = true;
    };
    settings = {
      user.name = "thewellington";
      user.email = "thewellington@gmail.com";
      core.excludesfile = "~/.gitignore";
      init.defaultBranch = "main";
      github.user = "thewellington";
      # Absolute path required for GUI apps (Tower) that don't load shell PATH
      # where ~/.netlify/helper/bin is added via path.zsh.inc.
      credential.helper = [
        ""
        "/Users/thewellington/.netlify/helper/bin/git-credential-netlify"
        "osxkeychain"
      ];
      include.path = "/Users/thewellington/.netlify/helper/git-config";
      # MacGPG2; keep absolute so GUI git clients find the same binary.
      gpg.program = "/usr/local/bin/gpg";
      tag.gpgSign = true;
    };
  };

  programs.ghostty = {
      enable = true;
      # On macOS, ensure you use the binary package
      package = pkgs.ghostty-bin;

      settings = {
        # iglass Liquid Glass (from flake input). Switch clear ↔ frosted by
        # changing the variant names below, then rebuild and quit/reopen Ghostty.
        theme = "light:iglass-frosted-light,dark:iglass-frosted-dark";
        # theme = "light:iglass-clear-light,dark:iglass-clear-dark";

        # my quick terminal settings
        keybind = [ "global:ctrl+grave_accent=toggle_quick_terminal" ];
        "quick-terminal-position" = "top";
        "quick-terminal-size" = "30%,50%";
        "scrollback-limit" = "10000";
        "font-family" = "Source Code Pro";
        "font-family-bold" = "Source Code Pro Bold";
        "font-family-italic" = "Source Code Pro Italic";
        "font-family-bold-italic" = "Source Code Pro Bold Italic";
        "font-size" = "14";
        "window-padding-x" = "20";
        "window-padding-y" = "20";
        "window-padding-balance" = true;
        "window-height" = "20";
        "window-width" = "75";
        "window-inherit-working-directory" = false;
        "tab-inherit-working-directory" = true;
        "split-inherit-working-directory" = true;

        # Keep shell integration but disable auto-title so our zsh precmd title wins
        "shell-integration-features" = "no-title";

        # macOS specific features
        "macos-titlebar-style" = "tabs"; #ideally set to "tabs"
        "macos-option-as-alt" = true;
        "window-save-state" = "default";
        "window-vsync" = true;
        "window-colorspace" = "display-p3";
        "quick-terminal-screen" = "main";
        "macos-icon" = "official";
        "macos-secure-input-indication" = true;
      };
  };

  # Prebuilt Ghostty themes from github:vukkt/iglass (clear + frosted).
  xdg.configFile = {
    "ghostty/themes/iglass-clear-dark".source =
      "${iglass}/themes/ghostty/themes/iglass-clear-dark";
    "ghostty/themes/iglass-clear-light".source =
      "${iglass}/themes/ghostty/themes/iglass-clear-light";
    "ghostty/themes/iglass-frosted-dark".source =
      "${iglass}/themes/ghostty/themes/iglass-frosted-dark";
    "ghostty/themes/iglass-frosted-light".source =
      "${iglass}/themes/ghostty/themes/iglass-frosted-light";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.starship = {
    enable = true;
    enableZshIntegration = false;
    settings = {
      add_newline = true;
      format = "$username$hostname$directory$nix_shell$git_branch$git_status$cmd_duration$jobs$line_break$character";
      hostname.disabled = false;
      username.disabled = false;
      username.show_always = true;
      nix_shell.symbol = "❄️ ";
      nix_shell.disabled = false;
      nix_shell.heuristic = false;
    };
  };

  programs.vim = {
    enable = true;
    plugins = with pkgs.vimPlugins; [ vim-airline ];
    extraConfig = ''
      set ignorecase
      set smartcase
      set linebreak
      set tabstop=2
      set softtabstop=2
      set shiftwidth=2
      set expandtab
      set number
      set autoindent
      set smartindent
      set mouse=a
      syntax on
      set colorcolumn=80
      set gdefault
      set hlsearch

    '';
  };

  programs.zsh = {
    enable = true;
    initContent = ''
      # ENVIRONMENT VARIABLES
      export CLICOLOR=1
      # Example: directories bold cyan — edit the string to taste (see `man ls`, LSCOLORS)
      # export LSCOLORS=cxfxcxdxbxegedabagacad
      export LSCOLORS=exfxcxdxbxegedabagacad
      # Required so gpg-agent can prompt (pinentry) when signing commits.
      export GPG_TTY=$(tty)

      # STARSHIP
      eval "$(starship init zsh)"

      # NETLIFY
      if [ -f '/Users/thewellington/.netlify/helper/path.zsh.inc' ]; then source '/Users/thewellington/.netlify/helper/path.zsh.inc'; fi

      # GHOSTTY
      set_ghostty_title() {
        local tty_name=$(tty | sed 's|/dev/||')
        echo -ne "\e]0;''${tty_name}\a"
      }

      autoload -Uz add-zsh-hook
      add-zsh-hook precmd set_ghostty_title
    '';
  };

  home.file.".gitignore".text = ''
    # Mac
    .DS_Store
    .DS_Store?
    ._*
    .Spotlight-V100
    .Trashes

    # Windows
    ehthumbs.db
    Thumbs.db

    # General
    log/
    *.log

    # swap files
    ~*
    *.swp

    # BBedit
    *.bbprojectd

    # git
    w-*/ # hide worktrees

    # Netlify
    .netlify

    # Visual Studio Code
    .vscode/
    *.code-workspace

  '';
  # Create proper macOS aliases for Home Manager apps so they appear in
  # Dock, Launchpad, and Spotlight (symlinks from the Nix store don't work).
  home.activation.aliasApps = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    app_folder="${config.home.homeDirectory}/Applications/Home Manager Aliases"
    rm -rf "$app_folder"
    mkdir -p "$app_folder"
    find "${config.home.homeDirectory}/Applications/Home Manager Apps" \
      -maxdepth 1 -type l -exec readlink '{}' + | \
    while read -r src; do
      app_name=$(basename "$src")
      echo "aliasing $app_name" >&2
      ${pkgs.mkalias}/bin/mkalias "$src" "$app_folder/$app_name"
    done
  '';

  home.sessionPath = [
    "${config.home.homeDirectory}/bin"
    "${config.home.homeDirectory}/.local/bin"

  ];

}
