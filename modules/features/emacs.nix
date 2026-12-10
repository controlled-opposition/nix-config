{
  flake.modules.homeManager.emacs = {
    programs.emacs.enable = true;
    services.emacs.enable = true;
  };
}
