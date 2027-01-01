{ user, ... }: {
  programs.git = {
    enable = true;
    # "Verified" on GitHub
    signing = {
      format = "ssh";
      key = "~/.ssh/github.pub";
      signByDefault = true;
    };
    settings = {
      user = {
        name = user.fullName;
        email = user.email;
      };
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      gpg.ssh.allowedSignersFile = "/etc/nixos/home/apps/ssh/allowed_signers";
    };
  };

  programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };
}
