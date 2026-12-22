{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Ivan Pavlychenko";
        email = "ozzmosis94@gmail.com";
      };
      push.autoSetupRemote = true;
      http."https://git.delta.dev/".proxy = "socks5h://192.168.1.239:10808";
    };
  };
}
