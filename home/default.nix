# User-level environment, managed by home-manager.
{ pkgs, ... }:

{
  imports = [
    ./hyprland.nix
  ];

  home.username = "k1jol";
  home.homeDirectory = "/home/k1jol";
  # Set ONCE at first activation; never change afterwards.
  home.stateVersion = "26.05";

  # Let home-manager manage itself.
  programs.home-manager.enable = true;

  # Git — same identity as the old machine, SSH-signed commits.
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Shults Bogdan";
        email = "kzk19@mail.ru";
      };
      alias = { co = "checkout"; };
      gpg.format = "ssh";
    };
    signing = {
      key = "~/.ssh/git_k1jol.pub";
      signByDefault = true;
    };
  };

  # Bash — trimmed-down version of the old .bashrc.
  programs.bash = {
    enable = true;
    historyControl = [ "ignorespace" "erasedups" ];
    historySize = 1000;
    historyFileSize = 2000;
    shellAliases = {
      ls = "ls --color=auto";
      grep = "grep --color=auto";
    };
  };

  # App-specific configs are intentionally absent for now (VM experiment
  # phase). Add a module under home/ and import it above when needed.
}
