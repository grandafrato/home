{
  pkgs,
  ...
}: {
  boot.kernelParams = ["thunderbolt.host_reset=0"];
  boot.extraModprobeConfig = "options amdgpu vis_vramlimit=256"; # Small BAR for AMD eGPU

  networking = {
    hostName = "chargeman-ken";
    networkmanager.enable = true;
    interfaces.wlp0s20f3.useDHCP = true;
    firewall.trustedInterfaces = ["virbr0"];
  };

  services.thermald.enable = true;
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_ENERGY_PERF_POLICY_ON_AC = "performance";

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 95;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 20;

      # Optional helps save long term battery health
      START_CHARGE_THRESH_BAT0 = 40; # 40 and below it starts to charge
      STOP_CHARGE_THRESH_BAT0 = 80; # 80 and above it stops charging
    };
  };

  services.hardware.bolt.enable = true;

  services.logind.settings.Login.HandleLidSwitchDocked = "ignore";

  hardware.brillo.enable = true;

  services.beesd.filesystems.root = {
    spec = "UUID=\"bd1f5019-9457-4b95-b8b1-571fcc411d58\"";
    hashTableSizeMB = 2048;
    verbosity = "crit";
    extraOptions = [
      "--loadavg-target"
      "5.0"
    ];
  };

  hardware.graphics.extraPackages = [pkgs.vpl-gpu-rt];

}
