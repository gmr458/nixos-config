{ pkgs, ... }:

{
  environment.systemPackages = [
    (pkgs.neovim.override {
      viAlias = false;
      vimAlias = false;

      wrapRc = false;

      withPython3 = false;
      withNodeJs = false;
      withPerl = false;
      withRuby = false;
    })
  ];

  environment.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
