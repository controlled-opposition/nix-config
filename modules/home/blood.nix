{ localPackages, ... }:
{
  home = {
    packages = [ localPackages.blood-bin ];

    file = {
      ".agents/skills/blood".source = "${localPackages.blood-bin}/share/skill";
      ".claude/skills/blood".source = "${localPackages.blood-bin}/share/skill";
      ".pi/agent/skills/blood".source = "${localPackages.blood-bin}/share/skill";
    };
  };
}
