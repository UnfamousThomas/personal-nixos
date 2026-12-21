{
  flake.modules.nixos.desktop-audio = {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
      # wireplumber.enable defaults to services.pipewire.enable; its bundled
      # monitor.bluez rules give Bluetooth A2DP/codec support automatically
      # once hardware.bluetooth.enable is also on.
      wireplumber.extraConfig."51-bluez-fixed-volume" = {
        # AVRCP hardware-volume sync briefly reports 0 on (re)connect, which
        # WirePlumber then saves as the device's volume - silent Bluetooth
        # output after reboot/reconnect until manually raised. Decoupling
        # software volume from the device's own reported level avoids that.
        "monitor.bluez.properties" = {
          "bluez5.enable-hw-volume" = false;
        };
      };
      wireplumber.extraConfig."51-bluez-no-hfp" = {
        # Headphones (e.g. WH-1000XM5) that advertise both A2DP and HFP/HSP
        # randomly have something probe the Hands-Free Voice gateway, which
        # kills the active A2DP media transport and forces a reconnect (an
        # audible "disconnect" chirp). A dedicated mic (Elgato Wave 3) is
        # already used for input, so the Bluetooth voice/mic profile isn't
        # needed - dropping it from the advertised roles stops the
        # disruption entirely.
        "monitor.bluez.properties" = {
          "bluez5.roles" = [
            "a2dp_sink"
            "a2dp_source"
            "bap_sink"
            "bap_source"
          ];
        };
      };
    };
  };
}
