{
  inputs,
  ...
}:
{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.umbriel.nixosModules.default
  ];

  programs = {
    noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };

    umbriel.enable = true;

    xwayland.enable = true;
  };

  services.displayManager.noctalia-greeter.enable = false;

  services.displayManager.sddm.enable = true;

  services.displayManager.defaultSession = "umbriel";

}
