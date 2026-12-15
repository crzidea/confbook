# .bash_profile
# User specific environment and startup programs

export DOCKER_HOSTNAME=$HOSTNAME

# tmux need alias redefining
alias ll='ls -l'
alias vi='vim'
alias hostip='ping -c 1 `hostname` | head -n 1 | grep -Eo "([0-9]+\.){3}[0-9]+"'
alias docker-ps='docker ps --format "table {{.ID}}\t{{.Image}}\t{{.Status}}"'
alias docker-rm='docker rm --volumes'
alias python='python3'
alias pip='python3 -m pip'


case "$TERM_PROGRAM" in
    vscode|[Aa]ntigravity*|[Cc]odex*)
        TMUX_DO_NOT_ATTACH=1
        ;;
esac

case "$MEMORY_PRESSURE_WATCH" in
    *[Aa]ntigravity*)
        TMUX_DO_NOT_ATTACH=1
        ;;
esac

if [ -n "$ANTIGRAVITY_AGENT" ] \
    || [ -n "$ANTIGRAVITY_CLI_ALIAS" ] \
    || [ -n "$ANTIGRAVITY_EDITOR_APP_ROOT" ] \
    || [ -n "$ANTIGRAVITY_APP_DATA_DIR" ] \
    || [ -n "$ANTIGRAVITY_CONVERSATION_ID" ] \
    || [ -n "$CODEX_CI" ] \
    || [ -n "$CODEX_THREAD_ID" ] \
    || [ -n "$CODEX_SANDBOX" ] \
    || [ -n "$CODEX_SHELL" ] \
    || [ -n "$CODEX_MANAGED_BY_NPM" ] \
    || [ -n "$CODEX_MANAGED_BY_BUN" ] \
    || [ -n "$CODEX_MANAGED_BY_PNPM" ] \
    || [ -n "$CODEX_MANAGED_BY_VITE_PLUS" ] \
    || [ -n "$CODEX_MANAGED_PACKAGE_ROOT" ] \
    || [ -n "$CODEX_REMOTE_PAYLOAD" ]; then
    TMUX_DO_NOT_ATTACH=1
fi

if [ -z "$TMUX_DO_NOT_ATTACH" ] && [ -z "$TMUX" ]; then
    _tmux_pid=$PPID
    _tmux_depth=0
    while [ -n "$_tmux_pid" ] && [ "$_tmux_pid" -gt 1 ] 2>/dev/null && [ "$_tmux_depth" -lt 4 ]; do
        read -r _tmux_next_pid _tmux_comm <<< "$(ps -o ppid=,comm= -p "$_tmux_pid" 2>/dev/null)"
        case " $_tmux_comm " in
            *" agy "*|*"/agy "*|*[Aa]ntigravity*|*[Cc]odex*)
                TMUX_DO_NOT_ATTACH=1
                break
                ;;
        esac
        _tmux_pid=$_tmux_next_pid
        _tmux_depth=$((_tmux_depth + 1))
    done
    unset _tmux_pid _tmux_next_pid _tmux_comm _tmux_depth
fi

if [ "$SHELL" = "/bin/zsh" ]; then
    bindkey -e
fi

if [[ -n "$TMUX" && -z "$TMUX_NEED_SOURCE" ]]; then
  # run in tmux
  # prevent overriding PATH on raspberry pi
  export PATH=$_PATH
  return
else
  # run on ssh starting or in tmux with $TMUX_NEED_SOURCE

  # User specific environment and startup programs
  #export LANG=en_US.UTF-8
  export CLICOLOR=1
  export EDITOR=vim

  unset PREFIX # nvm is not compatible with PREFIX
  export NVM_DIR="$HOME/.nvm"
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

  mkdir -p $HOME/.local
  export PREFIX=$HOME/.local

  # Add PATHs
  export PYENV_ROOT="$HOME/.pyenv"
  command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
  #eval "$(pyenv init -)"

  PATH=./node_modules/.bin:$PREFIX/bin:$HOME/.local-bin:/opt/homebrew/bin:$PATH
  export PATH

  # backup PATH
  export _PATH=$PATH

  tmux ls >/dev/null 2>&1
  TMUX_NO_SESSION=$?
  if [[ 0 -eq $TMUX_NO_SESSION ]]; then
    # session exist
    if [[ -z "$TMUX_DO_NOT_ATTACH" ]]; then
      tmux attach
    fi
    return
  else
    # no session exist

    ssh-add >/dev/null 2>&1
  fi
fi

