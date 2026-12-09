{pkgs, ...}: {
  users.users."exec" = {
    isNormalUser = true;
    description = "exec";
    extraGroups = ["networkmanager" "wheel" "docker"];
    packages = with pkgs; [
      croc
      fastfetch
      ripgrep
      gitFull
      vim
      cloudflared
    ];
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
       "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBPjbkLhA0aakn7hYg/S3G4k23OF0o+XIoixXOFvZpkzm1iil7cKSi1Xl+jpcMglu0tsjIehlImciHT8n9tZM4YOtiXo3mUIuZg7YmREZv6Um1n98Q7217SaXz1rRPxAYQg== skykanin@emma"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBIgYUNbgUiLAC6k+RgviJvi3DNyaGgENYmwE+Z/x+Zv meta@arch"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKdHdHNiznomJyPFm5jXWn9DLXsxMoqc2HOetlhus0JS myServer"
    ];
  };

  local.nix.settings.extra-trusted-users = ["exec"];
}
