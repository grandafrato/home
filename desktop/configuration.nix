{pkgs, ...}: {
  networking = {
    hostName = "kryton";
    networkmanager.enable = true;
    interfaces.wlp9s0.useDHCP = true;
    firewall.trustedInterfaces = ["virbr0"];
  };

  services.openssh.enable = true;

  hardware.amdgpu.initrd.enable = true;

  boot.zswap = {
    enable = true;
    maxPoolPercent = 50;
    shrinkerEnabled = true;
    compressor = "zstd";
    acceptThresholdPercent = 90;
  };
  systemd.oomd.enable = true;

  services.hardware.openrgb = {
    enable = true;
    motherboard = "amd";
  };

  services.beesd.filesystems.root = {
    spec = "UUID=\"73012e15-252a-43d6-a774-e94572bfeeaf\"";
    hashTableSizeMB = 1024;
    verbosity = "crit";
    extraOptions = [
      "--loadavg-target"
      "5.0"
    ];
  };
}
