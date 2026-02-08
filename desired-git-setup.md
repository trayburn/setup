```powershell
  # one letter shortcuts for the win
  git config --global alias.a 'add -A'
  git config --global alias.b 'branch'
  git config --global alias.c 'checkout'
  git config --global alias.cb 'checkout -b'
  git config --global alias.f 'fetch'
  git config --global alias.l 'log --pretty=oneline --abbrev-commit'
  git config --global alias.r 'rebase --interactive HEAD~10'
  git config --global alias.s '-p status'

  # primary workflow related aliases
  git config --global alias.pr 'pull --rebase'
  git config --global alias.pom 'push origin main'
  git config --global alias.pos 'push origin source'
  git config --global alias.rc 'rebase --continue'
  git config --global alias.ra 'rebase --abort'
  git config --global alias.ss '-p status -s'

  # log related aliases
  git config --global alias.lg "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative"
  git config --global alias.lga "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative --all"
  git config --global alias.ll "log --pretty=oneline --abbrev-commit --max-count=15"
  git config --global alias.lc "log --stat --summary"

  # Colorization
  git config --global color.branch "auto"
  git config --global color.diff "auto"
  git config --global color.status "auto"
  git config --global color.branch.current "yellow reverse"
  git config --global color.branch.local "yellow"
  git config --global color.branch.remote "green"
  git config --global color.diff.meta "yellow bold"
  git config --global color.diff.frag "magenta bold"
  git config --global color.diff.old "red bold"
  git config --global color.diff.new "green bold"
  git config --global color.status.added "yellow"
  git config --global color.status.changed "green"
  git config --global color.status.untracked "cyan"

  # Other inherited aliases
  git config --global alias.branches 'branch -rav'
  git config --global alias.remotes 'remote -v show'
  git config --global alias.stats 'diff --stat'

  ```