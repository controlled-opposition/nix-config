let
  user = {
    name = "controlled-opposition";
    email = "207494180+controlled-opposition@users.noreply.github.com";
  };
in
{
  flake.modules.homeManager.vcs = {
    programs.git = {
      enable = true;
      settings = { inherit user; };
    };

    programs.jujutsu = {
      enable = true;
      settings = {
        inherit user;
        snapshot.max-new-file-size = "10MiB";
      };
    };

    programs.jjui.enable = true;
  };
}
