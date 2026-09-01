{ ... }:
{
  flake.homeManagerModules.git =
    { ... }:
    {
      programs.git = {
        enable = true;
        settings.user.name = "Peter Chen";
        settings.user.email = "pchen423@gatech.edu";
        #settings.user.name = "Peeda";
        #settings.user.email = "107806301+Peeda@users.noreply.github.com";
      };
      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = true;
      };
    };
}
