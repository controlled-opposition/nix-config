let
  user = {
    name = "controlled-opposition";
    email = "207494180+controlled-opposition@users.noreply.github.com";
  };
in
{
  programs = {
    git = {
      enable = true;
      settings = {
        inherit user;
        init.defaultBranch = "main";
        branch.sort = "-committerdate";
        tag.sort = "version:refname";
        column.ui = "auto";
        commit.verbose = true;
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          mnemonicPrefix = true;
          renames = true;
        };
        push = {
          autoSetupRemote = true;
          followTags = true;
        };
        fetch = {
          prune = true;
          pruneTags = true;
          all = true;
        };
        pull.rebase = true;
        rebase = {
          autoSquash = true;
          autoStash = true;
          updateRefs = true;
        };
        merge.conflictStyle = "zdiff3";
        rerere = {
          enabled = true;
          autoupdate = true;
        };
        help.autocorrect = "prompt";
        alias = {
          s = "status -sb";
          d = "diff";
          ds = "diff --staged";
          l = "log --oneline --graph --decorate -20";
          la = "log --oneline --graph --decorate --all -20";
          last = "log -1 HEAD --stat";
          sw = "switch";
          swc = "switch -c";
          br = "branch -vv";
          cm = "commit -m";
          amend = "commit --amend --no-edit";
          fixup = "commit --fixup";
          undo = "reset --soft HEAD~1";
          unstage = "restore --staged";
          pf = "push --force-with-lease";
        };
      };
    };

    jujutsu = {
      enable = true;
      settings = {
        inherit user;
        snapshot.max-new-file-size = "10MiB";
      };
    };

  };
}
