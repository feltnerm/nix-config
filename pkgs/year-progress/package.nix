{
  writeShellApplication,
  bc,
  coreutils,
}:
writeShellApplication {
  name = "year-progress";
  runtimeInputs = [
    bc
    coreutils
  ];
  inheritPath = false;
  text = builtins.readFile ./year-progress.sh;
  meta = {
    description = "Draw a progress bar for the current year";
    mainProgram = "year-progress";
  };
}
