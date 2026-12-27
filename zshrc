# User configuration
OS=$(uname -s)

export SNAP=/snap
export PATH="/usr/local/bin:$SNAP/bin:$HOME/.cargo/bin:$HOME/upspin/bin:$HOME/bin":$PATH:"/usr/bin:/usr/local/sbin:/usr/sbin":$HOME/.local/bin
export MANPATH="/usr/local/man:$MANPATH:$HOME/man"

export PATH="$HOME/.arkade/bin/:$HOME/.pyenv/bin:${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
export PATH="$HOME/go/bin:$PATH"
export PATH="$PATH:$HOME/.pulumi/bin"

export RIPGREP_CONFIG_PATH=$HOME/.ripgreprc

export AWS_EC2_METADATA_DISABLED=true

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv 1>/dev/null 2>&1; then
    eval "$(pyenv init -)"
    eval "$(pyenv virtualenv-init -)"
fi

# Keep the instance role for ordinary SSH sessions.
# Drop it for Cursor agent shells.
if [[ -n "${CURSOR_AGENT:-}" ]]; then
  unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_SECURITY_TOKEN
  unset AWS_PROFILE AWS_DEFAULT_PROFILE
  unset AWS_ROLE_ARN AWS_WEB_IDENTITY_TOKEN_FILE
  unset AWS_CONTAINER_CREDENTIALS_RELATIVE_URI AWS_CONTAINER_CREDENTIALS_FULL_URI
  return 0
fi

if [[ "${CURSOR_KARL:-}" == "true" ]]; then
    [[ -o interactive ]] && echo "cursor karl detected"
    setopt NO_EQUALS
    return 0
fi

if [[ -n "${CURSOR_AGENT:-}" || "${TERM_PROGRAM:-}" == "vscode" ]]; then
    [[ -o interactive ]] && echo "vscode detected"
    setopt NO_EQUALS
  # Cursor (agent or integrated)
  return 0
fi

# Skip slow init when Cursor/VS Code probes the shell (env var set by the editor)
[[ -n "$VSCODE_RESOLVING_ENVIRONMENT" ]] && return

export AWS_EC2_METADATA_DISABLED=false

# History: one file per shell, chosen once at startup.
# Sibling git worktrees share the parent directory name.
# Do not change HISTFILE later; SHARE_HISTORY rewrites the active file.
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FCNTL_LOCK

_zsh_histfile_for_pwd() {
    local dir=$PWD
    local key
    while [[ $dir != / ]]; do
        if [[ -f $dir/.git ]]; then
            key=${${dir:h}:t}
            print -r -- "$HOME/.zsh_history_${key//[^A-Za-z0-9._-]/_}"
            return
        elif [[ -d $dir/.git ]]; then
            key=${dir:t}
            print -r -- "$HOME/.zsh_history_${key//[^A-Za-z0-9._-]/_}"
            return
        fi
        dir=${dir:h}
    done
    print -r -- "$HOME/.zsh_history"
}
HISTFILE="$(_zsh_histfile_for_pwd)"
unset -f _zsh_histfile_for_pwd

export OLLAMA_HOST="karls-macbook-pro.tail54bb.ts.net:11434"

_brew_bin=""
for _brew_candidate in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do
    if [[ -x "$_brew_candidate" ]]; then
        _brew_bin="$_brew_candidate"
        break
    fi
done
if [[ -n "$_brew_bin" ]]; then
    eval "$("$_brew_bin" shellenv)"
fi
unset _brew_bin _brew_candidate

if command -v mise >/dev/null 2>&1; then
    eval "$(command mise activate zsh)"
elif [[ -x $HOME/.local/bin/mise ]]; then
    eval "$($HOME/.local/bin/mise activate zsh)"
fi

if command -v wt >/dev/null 2>&1; then eval "$(command wt config shell init zsh)"; fi

rehash

if [[ -r /proc/version ]] && grep -qE "(orbstack)" /proc/version &> /dev/null ; then
    export OrbStack=1
else
    export OrbStack=
fi

# #### FIG ENV VARIABLES ####
if command -v ghostty >/dev/null 2>&1; then
  alias ssh='ghostty +ssh --'
fi

#### FIG ENV VARIABLES ####
# Please make sure this block is at the start of this file.
[ -s ~/.fig/shell/pre.sh ] && source ~/.fig/shell/pre.sh
#### END FIG ENV VARIABLES ####
# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh
export ZSH_CUSTOM=$HOME/.oh-my-zsh-custom
#

export GOOGLE_APPLICATION_CREDENTIALS=$HOME/.ssh/google-app-auth.json
export GOOGLE_FIREBASE_CREDENTIALS=$HOME/.ssh/google-firebase-auth.json

export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8

# Allow gpg2 to retrieve the password for gpg keys used to verify checkins
export GPG_TTY=$(tty)

get_context_fqdn() {
    local hostname=$(hostname -f)
    local -a parts=("${(s:.:)hostname}")

    if (( ${#parts[@]} == 5 )) && [[ "${parts[4]}" == "cynch-ai" ]]; then
        echo "${parts[3]}.${parts[4]}"
    else
        echo "${parts[1]}"
    fi
}

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
#ZSH_THEME="robbyrussell"
#ZSH_THEME="peepcode"
#ZSH_THEME="powerlevel9k/powerlevel9k"
ZSH_THEME="powerlevel10k/powerlevel10k"
#POWERLEVEL9K_MODE='awesome-patched'
POWERLEVEL9K_MODE='nerdfont-complete'
POWERLEVEL9K_SHORTEN_STRATEGY="truncate_middle"
POWERLEVEL9K_SHORTEN_DIR_LENGTH=1
POWERLEVEL9K_DIR_MAX_LENGTH=6

POWERLEVEL9K_DIR_FOREGROUND='010'
POWERLEVEL9K_DIR_BACKGROUND='017'
POWERLEVEL9K_DIR_DEFAULT_FOREGROUND='010'
POWERLEVEL9K_DIR_DEFAULT_BACKGROUND='017'
POWERLEVEL9K_FOLDER_ICON=""
#POWERLEVEL9K_HOME_SUB_ICON="$(print_icon "HOME_ICON")"

# enable the vcs segment in general
POWERLEVEL9K_SHOW_CHANGESET=false
# # just show the 6 first characters of changeset
# POWERLEVEL9K_CHANGESET_HASH_LENGTH=6

POWERLEVEL9K_CONTEXT_TEMPLATE="%n@$(get_context_fqdn)"
POWERLEVEL9K_KUBECONTEXT_BACKGROUND='004'
#POWERLEVEL9K_VCS_FOREGROUND='000'
POWERLEVEL9K_VCS_BACKGROUND='022'
#POWERLEVEL9K_VCS_MODIFIED_BACKGROUND='028'
POWERLEVEL9K_VCS_MODIFIED_BACKGROUND='106'
#POWERLEVEL9K_VCS_GIT_ICON='\uF408'
#POWERLEVEL9K_VCS_GIT_GITHUB_ICON='\uF408'
POWERLEVEL9K_VCS_GIT_ICON=''
POWERLEVEL9K_VCS_GIT_GITHUB_ICON=''
POWERLEVEL9K_HIDE_BRANCH_ICON=true
POWERLEVEL9K_VCS_UNTRACKED_ICON='\u25CF'
POWERLEVEL9K_VCS_UNSTAGED_ICON='●'
POWERLEVEL9K_VCS_STAGED_ICON='✚'
POWERLEVEL9K_VCS_INCOMING_CHANGES_ICON='↓'
POWERLEVEL9K_VCS_OUTGOING_CHANGES_ICON='↑'
POWERLEVEL9K_VCS_COMMIT_ICON="\uf417"
POWERLEVEL9K_VCS_UNTRACKED_ICON="\uf29c"
POWERLEVEL9K_VCS_STASH_ICON='⍟'
#POWERLEVEL9K_VCS_BRANCH_ICON="\uf287"
POWERLEVEL9K_DIR_DEFAULT_FOREGROUND='010'
POWERLEVEL9K_DIR_DEFAULT_BACKGROUND='017'
POWERLEVEL9K_DIR_HOME_FOREGROUND='010'
POWERLEVEL9K_DIR_HOME_BACKGROUND='017'
POWERLEVEL9K_DIR_HOME_SUBFOLDER_FOREGROUND='010'
POWERLEVEL9K_DIR_HOME_SUBFOLDER_FOREGROUND='010'

POWERLEVEL9K_COMMAND_EXECUTION_TIME_BACKGROUND='245'
POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND='black'

typeset -g POWERLEVEL9K_KUBECONTEXT_SHOW_ON_COMMAND='kubectl|helm|kubens|kubectx|oc|istioctl|kogito|k9s|helmfile|kind'

POWERLEVEL9K_VCS_SHORTEN_LENGTH=12
POWERLEVEL9K_VCS_SHORTEN_MIN_LENGTH=12
POWERLEVEL9K_VCS_SHORTEN_STRATEGY="truncate_middle"
# Use a specific path for disk_usage (e.g. / for root, /home for home, /data for data)
POWERLEVEL9K_DISK_USAGE_PATH="$HOME"

#POWERLEVEL9K_VIRTUALENV_GENERIC_NAMES=()
#POWERLEVEL9K_VIRTUALENV_SHOW_WITH_PYENV=true
POWERLEVEL9K_VIRTUALENV_SHOW_PYTHON_VERSION=false
#POWERLEVEL9K_VIRTUALENV_GENERIC_NAMES=(virtualenv venv .venv env .venv-ci)
#POWERLEVEL9K_VIRTUALENV_CONTENT_EXPANSION=
POWERLEVEL9K_VIRTUALENV_VISUAL_IDENTIFIER_EXPANSION=''
VIRTUAL_ENV_DISABLE_PROMPT=1
#POWERLEVEL9K_VIRTUALENV_LEFT_DELIMITER=
#POWERLEVEL9K_VIRTUALENV_RIGHT_DELIMITER=

# Hide `pyenv` segment if its content has no dots ('.').
#POWERLEVEL9K_PYENV_CONTENT_EXPANSION='${(M)P9K_CONTENT:#*.*}'
#POWERLEVEL9K_PYENV_CONTENT_EXPANSION='${P9K_CONTENT}${${P9K_PYENV_PYTHON_VERSION:#$P9K_CONTENT}:+ $P9K_PYENV_PYTHON_VERSION}'
#POWERLEVEL9K_PYENV_VISUAL_IDENTIFIER_EXPANSION='${${(M)P9K_CONTENT:#*.*}:+${P9K_VISUAL_IDENTIFIER// }}'

#POWERLEVEL9K_RIGHT_SEGMENT_SEPARATOR=$''
#
# Shared Darwin/Linux segment list. Segments hide themselves when they have
# nothing to show (clean tree, no kube context, no venv, no jobs, short commands).
POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(os_icon context vcs dir dir_writable kubecontext)
POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(status virtualenv background_jobs command_execution_time load history disk_usage)

# VI-Mode
# general activation
#bindkey -v
#
# set some nice hotkeys
#bindkey '^P' up-history
#bindkey '^N' down-history
#bindkey '^?' backward-delete-char
#bindkey '^h' backward-delete-char
#bindkey '^w' backward-kill-word
#bindkey '^r' history-incremental-search-backward
# Shift ->
bindkey "^[[1;2C" forward-word
# Shift <-
bindkey "^[[1;2D" backward-word
#
if [[ -o interactive ]]; then
    ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor)
    ZSH_HIGHLIGHT_PATTERNS=('rm -rf *' 'fg=white,bold,bg=red')
fi
#
#
# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
#ZSH_CUSTOM=~/.oh-my-zsh-custom

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
#
# dirhistory needs alt-right alt-left checked
#
ZSH_TMUX_AUTOSTART=true
ZSH_TMUX_UNICODE=true

if [[ "$OrbStack" == "1" ]] ; then
    plugins=(profiles
             dirhistory dirpersist git git-flow git-extras history golang
             colored-man-pages zsh-autosuggestions docker docker-compose zsh-syntax-highlighting)
else
    case "$OS" in
        Darwin*) 
            plugins=(profiles
                    dirhistory dirpersist git git-flow git-extras history golang
                    colored-man-pages zsh-autosuggestions docker docker-compose zsh-syntax-highlighting)
        ;;
        *)
            plugins=(profiles
                    dirhistory dirpersist git git-flow git-extras history golang
                    colored-man-pages zsh-autosuggestions docker docker-compose zsh-syntax-highlighting)
        ;;
    esac
fi

if [[ -o interactive ]]; then
    autoload -U +X compinit && compinit
    autoload -U +X bashcompinit && bashcompinit
fi

if [[ -n "$CURSOR_AGENT" ]]; then
elif command -v zoxide >/dev/null 2>&1; then
    eval "$(command zoxide init zsh)"
else
    for _zoxide_bin in /opt/homebrew/bin/zoxide /usr/local/bin/zoxide "$HOME/.local/bin/zoxide"; do
        if [[ -x "$_zoxide_bin" ]]; then
            eval "$("$_zoxide_bin" init zsh)"
            break
        fi
    done
    unset _zoxide_bin
fi

zstyle ':completion:*' rehash true

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

LOCALRC=~/.zsh.rc.local
GLOBALRC=~/.zsh.rc

# Scan the rc directories for files to be run during shell initilization supressing
# errors and messages due to their being no files
#
setopt +o nomatch
startfiles=`\ls -1 $GLOBALRC/* | xargs -n 1 basename 2> /dev/null || true`
if [[ -d "$LOCALRC" ]]
then
startfiles+=`\ls -1 $LOCALRC/* 2>/dev/null| xargs -n 1 basename 2>/dev/null || true`
fi

__zsh_rc_ifs=$IFS
IFS=$'\n' sorted=($(sort <<<"${startfiles[*]}" | uniq))
IFS=$__zsh_rc_ifs
unset __zsh_rc_ifs
setopt -o nomatch

for i in `echo $sorted`
do
        if [[ -e $LOCALRC/$i ]]
        then
                source $LOCALRC/$i
        fi
        if [[ -e $GLOBALRC/$i ]]
        then
                source $GLOBALRC/$i
        fi
done

# Non-interactive shells, including the zsh -c that less uses for LESSOPEN,
# need the environment above and must not print or load interactive UI.
if [[ ! -o interactive ]]; then
    return 0
fi

# macOS GUI/login shells often start in /. dirpersist then returns to OLDPWD, which is /.
if [[ -o interactive && "$OS" == Darwin && "$PWD" == / && -d "$HOME" ]]; then
  builtin cd -- "$HOME"
fi

if [[ -n "$CURSOR_AGENT" ]]; then
      PS1='\u@\h \W \$ '   # simpler prompt
else
if [[ -o interactive ]]; then
    source $ZSH/oh-my-zsh.sh
fi
fi

# Override disk_usage to use POWERLEVEL9K_DISK_USAGE_PATH when set
if (( $+POWERLEVEL9K_DISK_USAGE_PATH )); then
  function _p9k_prompt_disk_usage_init() {
    typeset -g _p9k__disk_usage_pct=
    typeset -g _p9k__disk_usage_normal=
    typeset -g _p9k__disk_usage_warning=
    typeset -g _p9k__disk_usage_critical=
    local disk_usage_path="${(q)POWERLEVEL9K_DISK_USAGE_PATH}"
    _p9k__async_segments_compute+="_p9k_worker_invoke disk_usage \"_p9k_prompt_disk_usage_compute $disk_usage_path\""
  }
fi

export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
# export SSH_KEY_PATH="~/.ssh/dsa_id"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
#. /usr/lib/python2.7/site-packages/powerline/bindings/zsh/powerline.zsh
#
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Allow paths to be used to cd avoiding the need to enter 'cd[space]'
setopt AUTO_CD

if [[ -o interactive ]] && command -v eza >/dev/null 2>&1; then
    chpwd() eza -gaF
fi

# Only respecxt explicit exit commands for the shell termination
setopt IGNORE_EOF

# If Windows
if [[ "$UbuntuWindows" == "1" ]] ; then
  unsetopt BG_NICE
fi

if [[ "$UbuntuLinux" == "1" ]] ; then
    type kubectl > /dev/null
    if [[ $? -eq 0 ]] ;  then
        shell_type=${SHELL##*/}
        source <(kubectl completion $shell_type)
    fi
fi

if [[ "$UbuntuLinux" == "1" ]] ; then
    type fly > /dev/null
    if [[ $? -eq 0 ]] ;  then
        shell_type=${SHELL##*/}
        source <(fly completion --shell $shell_type)
    fi
fi

if [[ "$UbuntuLinux" == "1" ]] ; then
    type eksctl > /dev/null
    if [[ $? -eq 0 ]] ;  then
        shell_type=${SHELL##*/}
        source <(eksctl completion $shell_type)
    fi
fi

if [[ "$UbuntuLinux" == "1" ]] ; then
    type nerdctl > /dev/null
    if [[ $? -eq 0 ]] ;  then
        shell_type=${SHELL##*/}
        source <(nerdctl completion $shell_type)
    fi
fi
 
if [[ -n "$CURSOR_AGENT" ]]; then
else
    if [[ -o interactive ]] && command -v direnv >/dev/null 2>&1; then
        eval "$(direnv hook zsh)"
    fi
fi

# Remove an oh-my-zsh alias to allow the go lang based grv git client to be used
unalias grv 2>/dev/null


# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
_conda_root=""
for _conda_candidate in "$HOME/anaconda3" "$HOME/miniconda3" "$HOME/miniforge3"; do
    if [[ -x "$_conda_candidate/bin/conda" ]]; then
        _conda_root="$_conda_candidate"
        break
    fi
done
if [[ -n "$_conda_root" ]]; then
    __conda_setup="$("$_conda_root/bin/conda" 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$__conda_setup"
    else
        if [ -f "$_conda_root/etc/profile.d/conda.sh" ]; then
            . "$_conda_root/etc/profile.d/conda.sh"
        else
            export PATH="$_conda_root/bin:$PATH"
        fi
    fi
    unset __conda_setup
fi
unset _conda_root _conda_candidate
# <<< conda initialize <<<


#### FIG ENV VARIABLES ####
# Please make sure this block is at the end of this file.
[ -s ~/.fig/fig.sh ] && source ~/.fig/fig.sh
#### END FIG ENV VARIABLES ####

#export NVM_DIR="$HOME/.nvm"
#[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
#[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

if [[ -d "$HOME/.ops" ]]; then
# OPS config
export OPS_DIR="$HOME/.ops"
export PATH="$HOME/.ops/bin:$PATH"
source "$HOME/.ops/scripts/bash_completion.sh"
autoload bashcompinit
fi

if [[ -n "${CMUX_WORKDIR:-}" && -d "$CMUX_WORKDIR" ]]; then
  cd -- "$CMUX_WORKDIR"
fi

export JQ_COLORS="1;37:0;39:0;39:0;39:0;32:1;39:1;39"

# BEGIN OAKEN shell hook (managed by oaken install)
export OAKEN_BIN=$HOME/.local/bin/oaken
if command -v oaken >/dev/null 2>&1; then eval "$(command oaken config shell init "${SHELL##*/}")"; fi
if command -v oaken >/dev/null 2>&1; then source <(command oaken completion zsh); fi
# END OAKEN shell hook
# BEGIN AWS-AUDIT shell hook (managed by aws-audit install)
export AWS_AUDIT_BIN=$HOME/.local/bin/aws-audit
if [[ -x "$AWS_AUDIT_BIN" ]]; then
    source <("$AWS_AUDIT_BIN" completion zsh)
elif command -v aws-audit >/dev/null 2>&1; then
    source <(command aws-audit completion zsh)
fi
# END AWS-AUDIT shell hook

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
#if whence -p pyenv > /dev/null 2>&1; then
#export PYENV_ROOT="$HOME/.pyenv"
#[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
#eval "$(pyenv init - zsh)"
#fi

