{ writeShellApplication }:
writeShellApplication {
  name = "chuckscii";
  text = builtins.readFile ./chuckscii.sh;
  inheritPath = false;
  meta = {
    description = "Print an ASCII portrait";
    mainProgram = "chuckscii";
  };
}
