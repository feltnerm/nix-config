{ writeShellApplication, coreutils }:
writeShellApplication {
  name = "nlsp";
  runtimeInputs = [ coreutils ];
  inheritPath = false;
  text = ''
    tr '\r\n' ' '
  '';
  meta = {
    description = "Replace carriage returns and newlines with spaces";
    mainProgram = "nlsp";
  };
}
