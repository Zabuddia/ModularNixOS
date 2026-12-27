{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.claude-desktop.overlays.default ];
  environment.systemPackages = [
    pkgs.claude-desktop
    pkgs.bubblewrap
  ];

  # Force host backend for the cowork-vm-service daemon.
  #
  # Auto-detect would pick KVM (vm.nix exposes /dev/kvm + qemu + vhost-vsock)
  # which requires a rootfs.vhdx that is never downloaded on Linux.
  #
  # Bwrap backend is ruled out because its minimal sandbox mounts /lib64 but
  # not /nix/store, so the /lib64/ld-linux-x86-64.so.2 → nix-ld symlink is
  # dangling inside the container and execvp fails with ENOENT.
  #
  # Host backend runs the claude-code-vm binary directly on the NixOS host
  # where nix-ld resolves the ELF interpreter correctly. No rootfs needed.
  environment.sessionVariables.COWORK_VM_BACKEND = "host";

  # The claude-code-vm workspace binary hardcodes /usr/local/bin/claude as the
  # expected Claude Code CLI path (npm global install convention). On NixOS
  # the user binary lives at ~/.local/bin/claude, so we create the symlink.
  systemd.tmpfiles.rules = [
    "d /usr/local/bin 0755 root root - -"
    "L+ /usr/local/bin/claude - - - - /home/waffleiron/.local/bin/claude"
  ];
}
