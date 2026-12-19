# Environment variables
export CONFIG="${HOME}/.config"
export XDG_CONFIG_HOME="${CONFIG}"
export GH_USER="aadam-ali"
export REPOS="${HOME}/Repos"
export DOTFILES="${REPOS}/${GH_USER}/dotfiles"
export SCRIPTS="${DOTFILES}/scripts"
export NOTES="${REPOS}/${GH_USER}/notes/notes"
export HISTSIZE=10000
export HISTFILESIZE=10000

# Aliases
if [[ -x "$(command -v nvim)" ]]; then
  export EDITOR=nvim
  alias vi="nvim"
  alias code="nvim"
else
  export EDITOR=vi
  alias vi="vim"
  alias code="vim"
fi
alias ls="ls --color=auto"
alias ll="ls -lhA"
alias grep="grep --color=auto"
alias me="cd ${REPOS}/${GH_USER}"
alias run="docker run -it --rm"
alias k="kubectl"
alias 2.="cd ../.."
alias 3.="cd ../../.."
alias 4.="cd ../../../.."
alias rm="rm -Iv"
alias mv="mv -iv"
alias cp="cp -iv"

# Path
prefix_path() {
  for dir in "$@"; do
    test -d "$dir" || continue
    if [[ ":$PATH:" != *":$dir:"* ]]; then
      export PATH="$dir:$PATH"
    fi
  done
} && export -f prefix_path

suffix_path() {
  for dir in "$@"; do
    test -d "$dir" || continue
    if [[ ":$PATH:" != *":$dir:"* ]]; then
      export PATH="$PATH:$dir"
    fi
  done
} && export -f suffix_path

prefix_path \
  /opt/homebrew/opt/coreutils/libexec/gnubin \
  /opt/homebrew/opt/gnu-sed/libexec/gnubin \
  /opt/homebrew/opt/grep/libexec/gnubin \
  /opt/homebrew/opt/gnu-tar/libexec/gnubin \
  "/usr/local/go/bin" \
  "$HOME/go/bin" \
  "$HOME/.local/bin" \
  "$HOME/bin" \
  "$SCRIPTS"

suffix_path \
  /usr/local/bin \
  /usr/local/sbin \
  /usr/bin \
  /usr/sbin \
  /bin \
  /sbin \
  /usr/games \
  /usr/local/games \
  /snap/bin

# Enable bash completion in interactive shells
if ! shopt -oq posix; then
  if [[ -f "/usr/share/bash-completion/bash_completion" ]]; then
    . /usr/share/bash-completion/bash_completion
  elif [[ -f "/etc/bash_completion" ]]; then
    . /etc/bash_completion
  fi
fi

prompt() {
  # Colours
  bl='\[\e[30m\]' r='\[\e[31m\]' g='\[\e[32m\]' \
    y='\[\e[33m\]' b='\[\e[34m\]' p='\[\e[35m\]' \
    c='\[\e[36m\]' w='\[\e[37m\]' e='\[\e[0m\]' fg='\[\e[39m\]'

  # Bold colours
  bbl='\[\e[1;30m\]' br='\[\e[1;31m\]' bg='\[\e[1;32m\]' \
    by='\[\e[1;33m\]' bb='\[\e[1;34m\]' bp='\[\e[1;35m\]' \
    bc='\[\e[1;36m\]' bw='\[\e[1;37m\]' bfg='\[\e[1;39m\]'

  local branch changes aws_role fbranch venv aws_role_prompt wrap_length length dir

  branch="$(git branch --show-current 2>/dev/null)"
  tag="$(git describe --tags --exact-match 2>/dev/null)"
  commit="$(git rev-parse --short HEAD 2>/dev/null)"
  [[ -z "$branch" && ! -z $tag ]] &&  branch="tag($tag)"
  [[ -z "$branch" && ! -z $commit ]] && branch="commit($commit)"

  changes="$(git status -su 2>/dev/null)"
  aws_role="${AWS_VAULT:-$AWS_PROFILE}"
  user_at_host="$USER@$(hostname)"
  dir="${PWD/$HOME/\~}"

  if [[ "${branch}" ]]; then
    if [[ "${changes}" ]]; then
      fbranch=" (${br}${branch}${e})"
    else
      fbranch=" (${bg}${branch}${e})"
    fi
  fi

  [[ -n "${VIRTUAL_ENV}" ]] && venv="${fg}(${VIRTUAL_ENV##*/})${e} "
  [[ -n "${aws_role}" ]] && aws_role_prompt="${fg} (${aws_role})${e}"

  wrap_length=$((COLUMNS / 3))
  length="${venv}${aws_role}${user_at_host}:${dir}${branch} ~> "

  if [[ ${#length} -lt ${wrap_length} ]]; then
    PS1="${venv}${bg}${user_at_host}${e}::${bb}${dir}${e}${fbranch}${aws_role_prompt} ${bfg}~>${e} "
  else
    PS1="${venv}${bg}${user_at_host}${e}::${bb}${dir}${e}${fbranch}${aws_role_prompt}\n${bfg}~>${e} "
  fi
}

export PROMPT_COMMAND="prompt"

if [[ -x "$(command -v mise)" ]]; then
  eval "$(mise activate bash)"
fi
