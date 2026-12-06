# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
   git
   zsh-syntax-highlighting
   zsh-completions
   zsh-autosuggestions
#   zsh-history-substring-search
 )

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
# peco
function peco-select-history() {
local tac
if which tac > /dev/null; then
tac="tac"
else
tac="tail -r"
fi
BUFFER=$(\history -n 1 | \
eval $tac | \
peco --query "$LBUFFER")
CURSOR=$#BUFFER
zle clear-screen
}
zle -N peco-select-history
bindkey '^r' peco-select-history

# マシン固有のローカル設定（パスの定義など）を読み込む
if [[ -f ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi

if [[ -n "$PROCON_BASE_DIR" ]]; then
  alias newACC='(){acc new $1;cd $1}'
  alias newACC_JAVA='(){acc new $1 --template java;cd $1}'
  alias newACC_rust='source $PROCON_BASE_DIR/Library/commands/newACC_rust.sh $1'
  alias rcc='python3 $PROCON_BASE_DIR/Library/commands/rust_build_problem.py'
  alias moveNextProb='source $PROCON_BASE_DIR/Library/commands/cdNextProbrem.sh'
  alias ojt='oj t -m ignore-spaces-and-newlines'

  # Java 競技プログラミング用コマンド (AtCoder Java 24 互換チェック + ac-library-java 対応)
  javac24() {
    local cp="."
    [[ -n "$JAVA_ACL_JAR" && -f "$JAVA_ACL_JAR" ]] && cp=".:$JAVA_ACL_JAR"
    javac --release 24 -encoding UTF-8 -cp "$cp" "${@:-Main.java}"
  }
  java24() {
    local target="${1:-Main}"
    local cls="${target%.java}"
    [[ $# -gt 0 ]] && shift
    local cp="."
    [[ -n "$JAVA_ACL_JAR" && -f "$JAVA_ACL_JAR" ]] && cp=".:$JAVA_ACL_JAR"
    java -Xss256m -cp "$cp" "$cls" "$@"
  }
  ojtj() {
    local cp="."
    [[ -n "$JAVA_ACL_JAR" && -f "$JAVA_ACL_JAR" ]] && cp=".:$JAVA_ACL_JAR"
    oj t -c "java -Xss256m -cp $cp Main" -m ignore-spaces-and-newlines "$@"
  }
  jinit() {
    local tmpl="$HOME/Library/Preferences/atcoder-cli-nodejs/java/Main.java"
    [[ ! -f "$tmpl" ]] && tmpl="$PROCON_BASE_DIR/Library/java/Main.java"
    if [[ -f "Main.java" && "$1" != "-f" ]]; then
      echo "Main.java already exists. Use 'jinit -f' to overwrite."
      return 1
    fi
    cp "$tmpl" ./Main.java
  }
fi

if [[ -n "$ACL_BASE_DIR" ]]; then
    alias g++23='g++ -std=c++23 -I $ACL_BASE_DIR'
    alias g++23D='g++ -std=c++23 -D DEBUG_MODE -I $ACL_BASE_DIR'
fi

alias mkdircd='(){mkdir $1;cd $1}'
alias vscode='code'


# Added by Antigravity
export PATH="$HOME/.antigravity/antigravity/bin:$PATH"
export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"

OS_NAME="$(uname)"
if [ "$OS_NAME" = "Linux" ]; then
  alias pbcopy='xclip -selection clipboard'
  alias pbpaste='xclip -selection clipboard -o'
  alias wezterm='WAYLAND_DISPLAY="" wezterm'
  # Created by `pipx`
  export PATH="$HOME/.local/bin:$PATH"
  # npm global
  export PATH="$HOME/.npm-global/bin:$PATH"
  source "$HOME/.cargo/env"
elif [ "$OS_NAME" = "Darwin" ]; then
  # Mac用の設定をここに記述します
  # Homebrew 版 rustc より rustup (~/.cargo/bin) を優先する
  typeset -U path
  path=("$HOME/.cargo/bin" $path)
  if [[ -d "/opt/homebrew/opt/openjdk@25" ]]; then
    export JAVA_HOME="/opt/homebrew/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home"
    path=("/opt/homebrew/opt/openjdk@25/bin" $path)
  fi
fi

eval "$(zoxide init zsh)"
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
