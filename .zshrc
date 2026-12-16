# ~/.zshrc — loader only. The config lives in ~/dotfiles-pv/zsh (private repo),
# one file per topic; os/macos.zsh or os/linux.zsh is picked by DOTFILES_OS.
export DOTFILES_ZSH=${DOTFILES_ZSH:-$HOME/dotfiles-pv/zsh}

_dot() {
  if [[ -r $DOTFILES_ZSH/$1.zsh ]]; then
    source $DOTFILES_ZSH/$1.zsh
  else
    print -u2 "zshrc: $DOTFILES_ZSH/$1.zsh nao encontrado"
  fi
}

# Before oh-my-zsh: OS, OS-specific PATH/fpath, PATH, env
_dot os
_dot os/$DOTFILES_OS
_dot path
[[ -r $HOME/dotfiles-pv/vars ]] && source $HOME/dotfiles-pv/vars

# oh-my-zsh (runs the only compinit). Missing on a fresh machine: plain compinit.
export ZSH=${ZSH:-$HOME/.oh-my-zsh}
if [[ -r $ZSH/oh-my-zsh.sh ]]; then
  plugins=(git)
  for _p in zsh-syntax-highlighting zsh-autosuggestions; do
    [[ -d ${ZSH_CUSTOM:-$ZSH/custom}/plugins/$_p ]] && plugins+=($_p)
  done
  unset _p
  source $ZSH/oh-my-zsh.sh
else
  print -u2 "zshrc: oh-my-zsh nao encontrado em $ZSH (sem plugins e sem tema)"
  autoload -Uz compinit && compinit -i
fi

# After oh-my-zsh, so these win over plugin aliases
for _m in git nav tools node interactive; do _dot $_m; done
unset _m; unfunction _dot

# Prompt
(( $+commands[starship] )) && eval "$(starship init zsh)"
