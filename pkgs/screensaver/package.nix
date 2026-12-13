{
  writeShellApplication,
  fastfetch,
  fortune,
  cowsay,
  ncurses,
  coreutils,
}:
writeShellApplication {
  name = "screensaver";
  runtimeInputs = [
    fastfetch
    fortune
    cowsay
    ncurses # clear
    coreutils # sleep
  ];
  inheritPath = false;
  text = builtins.readFile ./screensaver.sh;
  meta = {
    description = "Display system information and fortunes in a terminal loop";
    mainProgram = "screensaver";
  };
}
