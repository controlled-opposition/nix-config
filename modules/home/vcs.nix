let
  user = {
    name = "controlled-opposition";
    email = "207494180+controlled-opposition@users.noreply.github.com";
  };
in
{
  programs = {
    git = {
      enable = true;
      settings = { inherit user; };
    };

    jujutsu = {
      enable = true;
      settings = {
        inherit user;
        snapshot.max-new-file-size = "10MiB";
      };
    };

    jjui.enable = true;
  };
}
