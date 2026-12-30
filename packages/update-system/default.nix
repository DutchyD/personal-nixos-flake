{
  lib,
  writeShellApplication,
  coreutils,
  git,
  nh,
  flakePath,
  forkPath,
}:

writeShellApplication {
  name = "update-system";
  runtimeInputs = [
    coreutils
    git
    nh
  ];
  text = ''
    FLAKE_PATH=${lib.escapeShellArg flakePath}
    FORK_PATH=${lib.escapeShellArg forkPath}
  ''
  + builtins.readFile ./update-system.sh;
}
