{
  environment.variables.DEN_USER = "user-default";
  users.users.testuser = {
    createHome = false;
    home = "/custom-home";
  };
}
