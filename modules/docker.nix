# Docker, rootful — same mode as the old machine.
{ ... }:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };
  # The k1jol user is in the `docker` group (see modules/base.nix).
}
