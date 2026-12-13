{
  writeShellApplication,
  fortune,
  cowsay,
}:
writeShellApplication {
  name = "greet";
  runtimeInputs = [
    fortune
    cowsay
  ];
  inheritPath = false;
  text = "fortune | cowsay -W 80";
  meta = {
    description = "Print a fortune with cowsay";
    mainProgram = "greet";
  };
}
