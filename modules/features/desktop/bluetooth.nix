{
  # hardware.bluetooth.enable itself comes from Noctalia's
  # recommendedServices (desktop-noctalia); this adds a full pairing/trust
  # GUI+tray, since Noctalia's own widget is quick-toggle only.
  flake.modules.nixos.desktop-bluetooth = {
    services.blueman.enable = true;

    # The TP-Link USB Bluetooth dongle (idVendor=2357, idProduct=0604) gets
    # USB-autosuspended on idle by default; the kernel suspending/resuming it
    # mid-stream causes an audible glitch on connected headphones (sounds
    # like a disconnect) without actually dropping the Bluetooth link.
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="2357", ATTR{idProduct}=="0604", TEST=="power/control", ATTR{power/control}="on"
    '';
  };
}
