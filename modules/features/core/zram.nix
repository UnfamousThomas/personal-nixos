{
  flake.modules.nixos.core-zram = {
    zramSwap.enable = true;

    # systemd-oomd defaults (90% swap, 60% memory pressure sustained 30s)
    # are tuned for servers with real swap disks. On a zram-only desktop,
    # waiting a full 30s at 60% full-pressure before killing anything is
    # what a "frozen" system feels like. React sooner so a spike gets one
    # process killed instead of the whole session stalling.
    systemd.oomd.settings.OOM = {
      DefaultMemoryPressureLimit = "50%";
      DefaultMemoryPressureDurationSec = "10s";
    };
  };
}
