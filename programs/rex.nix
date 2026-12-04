{ rex, ... }:
{
  imports = [ rex.homeManagerModules.default ];
  programs.rex.enable = true;
}
