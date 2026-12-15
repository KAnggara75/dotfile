# -------------------------------------
# OH-MY-ZSH & INTERACTIVE CONFIGURATION
# -------------------------------------
export ZSH="$HOME/.oh-my-zsh"
[[ -z "$TMUX" ]] && export TERM="xterm-256color"

ZSH_THEME="agnoster"
DISABLE_UPDATE_PROMPT="true"
plugins=(git shrink-path mvn zsh-autosuggestions zsh-syntax-highlighting you-should-use zsh-bat)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=cyan'

source "$ZSH/oh-my-zsh.sh"

# -------------------------------------
# CUSTOM FUNCTIONAL ALIASES
# -------------------------------------
# Helper for alias with arguments (zsh function style)
add() { git add "$@"; }
diff() { git diff "$@"; }
gcmm() { git commit -m "$*"; }
gcms() { git commit -S -m "$*"; }
gcma() { git commit --amend -S -m "$*"; }
gcld() { git clone --depth=1 "$1"; }
fpa() { flutter pub add "$1"; }
fcr() { flutter create "$1"; }
nv() { nvim "$@"; }
new() { touch "$@"; }
artisan() { php artisan "$@"; }

# Aliases
alias gitsetup='/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/KAnggara75/dotfile/main/gitsetup.sh)"'
alias upv='/bin/bash -c "$(curl -fsSL https://gist.githubusercontent.com/KAnggara75/e7f3d7f7c114c1348fec3b2c22f7041e/raw/c9cface5d79fd565c6aa8d147146aa57ff78454c/GitVersion.sh)"'

# lsd alias
alias ls='lsd --group-directories-first'
alias la='ls -lah'
alias ll='ls --git -l'
alias lt='ls -a --tree -I .git -I node_modules'

# Git quick
alias gcu="git checkout uat"
alias gcr="git checkout release"
alias gv='echo v$(gitversion | jq -r ".MajorMinorPatch")'
alias gpt="git push --follow-tags"
alias gtag='git tag v$(gitversion | jq -r ".MajorMinorPatch") && git push origin v$(gitversion | jq -r ".MajorMinorPatch")'
alias ghpage="git add . && git status && git commit -m 'Some descriptive commit message' && git push origin master && git checkout gh-pages && git rebase master && git push origin gh-pages && git checkout master"

# Flutter
alias frn="flutter run"
alias fcl="flutter clean"
alias fpg="flutter pub get"
alias fcrun="fcl && fpg && frn"

# Node
alias pnpx="pnpm exec"
alias psu="pnpm self-update"
alias pmg="pnpm prisma generate"

# mySQL
alias stopsql="brew services stop mysql"
alias startsql="brew services start mysql"

# Python
alias pip="pip3"

# Browser
alias swbr="$HOME/dotfile/script/swbr.sh"

# ZSH
alias reload="source ~/.zshrc && source ~/.zshenv && clear -x"
alias zshconfig="rscode ~/.zshenv ~/.zshrc ~/.zshrc.secret"
alias ohmyzsh="rscode ~/.oh-my-zsh"
alias tmuxconfig="rscode ~/.tmux.conf"

# TMUX
alias ide='tmux split-window -v -p 30 && tmux split-window -h -p 66 && tmux split-window -h -p 50'

# Misc
alias clear="clear -x"
alias c="clear -x"
alias st="stree ."
alias cod="rscode ."
alias code="rscode"
alias rmnm="rm -rf node_modules"
alias iphone="open -a simulator"

# Laravel
alias migrate="php artisan migrate"
alias val="valet link && valet open"
alias mfs="php artisan migrate:fresh --seed"

# Web Framework
alias ci4="composer create-project codeigniter4/appstarter --no-dev $1"

# Java Spring Maven
alias sbsit="mvn-color spring-boot:run -Dspring-boot.run.profiles=sit"
alias sbstg="mvn-color spring-boot:run -Dspring-boot.run.profiles=stg"
alias sbprd="mvn-color spring-boot:run -Dspring-boot.run.profiles=prd"
alias sbdev="mvn-color spring-boot:run -Dspring-boot.run.profiles=dev"
alias qdev="mvn clean && mvn quarkus:dev -Dquarkus.live-reload.enabled=false -Dio.netty.noUnsafe=true"
alias mcp="mvn clean package -DskipTests"
alias mcc="mvn clean compile -DskipTests"

# Redis CLI

# Change Directory & Work Navigation (DRY Helper)
_gw() {
	local target_path="$1"
	cd "$HOME/work/$target_path" || return
	if [[ "$2" == "-c" ]]; then
		if command -v agy >/dev/null 2>&1; then
			agy -c
		elif [ -x "$HOME/.local/bin/agy" ]; then
			"$HOME/.local/bin/agy" -c
		elif [ -x "$HOME/dev/bin/agy" ]; then
			"$HOME/dev/bin/agy" -c
		else
			echo "_gw: agy binary not found in PATH or ~/.local/bin/agy" >&2
			return 1
		fi
	fi
}

alias agyc="agy -c"

alias dev="cd $HOME/dev"
alias wp="cd $HOME/work"
alias yt="cd $HOME/YouTube"
alias dot="cd $HOME/dotfile"

# Work Projects (Navigation & Antigravity)
alias jira="_gw local/jira"
alias jiraa="_gw local/jira -c"

alias mock="_gw ifg/podmans/configs/smocker"
alias mocka="_gw ifg/podmans/configs/smocker -c"
alias mgt="_gw ka/KAnggara75/MockGate"
alias mgta="_gw ka/KAnggara75/MockGate -c"
alias revi="_gw local/reviewer -c"

alias sele="_gw ifg/selenium"
alias selena="_gw ifg/selenium -c"

alias aodb="_gw ifg/aodb -c"
alias aops="_gw ifg/aops"
alias podmans="_gw ifg/podmans"

alias corpo="_gw ifg/aops/corpo"
alias corpoa="_gw ifg/aops/corpo -c"

alias major="_gw ifg/aops/major"
alias wid="_gw ifg/aops/withdrawal"
alias ifg="_gw ifg -c"
alias majora="_gw ifg/aops/major -c"
alias wida="_gw ifg/aops/withdrawal -c"
alias kafkaui="_gw ifg/kafkaui -c"
alias pman="_gw ifg/postman -c"

alias anuitas="_gw ifg/aops/anuitas"
alias wrapperps="_gw ifg/aops/wrapperps"

alias ifpo="_gw ifg/ifpo"
alias pms="_gw ifg/ifpo/pms"
alias pps="_gw ifg/ifpo/pps"
alias pss="_gw ifg/ifpo/pss"
alias ifde="_gw ifg/ifde"
alias ifkd="_gw ifg/ifkd"
alias ifka="_gw ifg/ifka"

alias kcc="_gw ka/KAnggara/scc"
alias ply="_gw local/playground"
alias pwa="_gw ka/PakaiWA"
alias ka="_gw ka/KAnggara"
alias ids="_gw ka/IDScript"
alias 75="_gw ka/KAnggara75"
alias eday="_gw ka/KAnggara75/eday"

alias tms="_gw ifg/timesheet -c"
alias locala="_gw local -c"
alias aloc="locala"
alias tmstool="$HOME/work/ifg/timesheet/run.sh"
alias today="$HOME/work/ifg/timesheet/today.sh"
alias syncimg="$HOME/work/ifg/timesheet/sync-images.sh"
alias gendocx="$HOME/work/ifg/timesheet/generate-docx.sh"

# JetBrains Apps
alias ws='open -na "WebStorm.app" --args nosplash "$@"'
alias goland='open -na "GoLand.app" --args nosplash "$@"'
alias idea='$HOME/dotfile/setup/idea.sh'

# Podman
unalias p 2>/dev/null

_p_exec() {
    local conn="$1"
    local resolved_ip="$2"
    shift 2
    local out res
    out=$(command podman --connection "$conn" "$@" 2>&1)
    res=$?
    if [[ $res -ne 0 && ( "$out" == *"host key mismatch"* || "$out" == *"key mismatch"* ) ]]; then
        if [[ -n "$resolved_ip" ]]; then
            ssh-keygen -R "[$resolved_ip]:8487" -f ~/.ssh/known_hosts &>/dev/null
            ssh -F /dev/null -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -i ~/.ssh/ProgrammerMode -p 8487 "k@$resolved_ip" "true" &>/dev/null
        fi
        command podman --connection "$conn" "$@"
        return $?
    fi
    echo "$out"
    return $res
}

p() {
    # Jika dieksekusi langsung di mesin Linux / WSL (seperti di vivo), jalankan podman lokal secara native
    if [[ "$(uname)" == "Linux" ]]; then
        command podman "$@"
        return $?
    fi

    # Deteksi jalur aktif secara instan (1 detik timeout)
    # Go ssh_config parser pada Podman tidak mengevaluasi 'Match ... exec', sehingga target IP diset langsung
    local target_ip=""
    if nc -z -G 1 192.168.18.10 8487 &>/dev/null; then
        target_ip="192.168.18.10"
    elif nc -z -G 1 100.76.97.96 8487 &>/dev/null; then
        target_ip="100.76.97.96"
    else
        echo "❌ Remote host 'vivo' tidak dapat dijangkau pada port 8487 (LAN/Tailscale offline)." >&2
        return 1
    fi

    local expected_uri="ssh://k@${target_ip}:8487/run/user/1000/podman/podman.sock"
    local current_uri
    current_uri=$(command podman system connection list --format '{{if eq .Name "vivo"}}{{.URI}}{{end}}' 2>/dev/null)

    if [[ "$current_uri" != "$expected_uri" ]]; then
        command podman system connection rm vivo &>/dev/null || true
        command podman system connection add --identity ~/.ssh/ProgrammerMode --default vivo "$expected_uri" &>/dev/null
    fi

    _p_exec vivo "$target_ip" "$@"
}

alias h='helm'
alias hl='helm list'

# Kubernetes
alias k='kubectl'
alias kga="k get all"
alias kgp='k get pod'
alias kgpa='k get pod -A -o wide'
alias kgs='k get svc'
alias kgsa='k get svc -A'
alias kgn='k get ns'
alias kgi='k get ingress -A -o wide'
alias kpf='k port-forward'
alias kge="k events"
alias ktest="k apply --dry-run=client -f"

kcfg() {
    export KUBECONFIG="$HOME/work/ifg/kubeconfig/$1.yaml"
}

kk() {
    local cfg="$1"
    shift
    KUBECONFIG="$HOME/work/ifg/kubeconfig/${cfg}.yaml" kubectl "$@"
}

kls() {
    find "$HOME/work/ifg/kubeconfig" -name "*.yaml" -exec basename {} .yaml \;
}


# -------------------------------------
# OS SPECIFIC ALIAS & ENV
# -------------------------------------
case "$(uname -s | tr '[:upper:]' '[:lower:]')" in
darwin)
	alias docker="p"
	alias kifg="/usr/bin/ssh-add --apple-use-keychain ~/.ssh/IFG"
	alias pmod="/usr/bin/ssh-add --apple-use-keychain ~/.ssh/ProgrammerMode"
	alias kaad="/usr/bin/ssh-add --apple-use-keychain ~/.ssh/KAnggara"
	alias sadd="/usr/bin/ssh-add --apple-use-keychain ~/.ssh/KAnggara75"
	alias dnsclear="sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder"
	alias chdns="networksetup -getdnsservers Wi-Fi"
	alias pgtun="autossh -M 0 -N psql"
	alias jdk='export JAVA_HOME=$(/usr/libexec/java_home -v 21); export PATH=$JAVA_HOME/bin:$PATH'
	alias jdk17='export JAVA_HOME=$(/usr/libexec/java_home -v 17); export PATH=$JAVA_HOME/bin:$PATH'
	alias jdk21='export JAVA_HOME=$(/usr/libexec/java_home -v 21); export PATH=$JAVA_HOME/bin:$PATH'
	alias jdk23='export JAVA_HOME=$(/usr/libexec/java_home -v 23); export PATH=$JAVA_HOME/bin:$PATH'
	alias posql="psql -h 127.0.0.1 -p 5432 -U postgresql -d \$1"

	# Bun completion (Mac)
	[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

	# Docker completion (Mac)
	fpath=("$HOME/.docker/completions" $fpath)
	;;
linux)
	alias kaad="/usr/bin/ssh-add ~/.ssh/KAnggara"
	alias sadd="/usr/bin/ssh-add ~/.ssh/KAnggara75"
	alias nnginx="sudo certbot --nginx -d \$1"
	;;
esac

# -------------------------------------
# NVM LAZY LOAD (Saves 500-600ms on shell startup)
# -------------------------------------
if [ -d "$NVM_DIR" ]; then
	load_nvm() {
		unset -f nvm load_nvm
		[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
		[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
	}
	nvm() { load_nvm; nvm "$@"; }
fi

# -------------------------------------
# LOCAL & SENSITIVE CONFIGURATION
# -------------------------------------
# Load private envs/tokens from ignored secret files if present
[[ -f "$HOME/.zshrc.secret" ]] && source "$HOME/.zshrc.secret"
[[ -f "${ZDOTDIR:-$HOME}/dotfile/.zshrc.secret" ]] && source "${ZDOTDIR:-$HOME}/dotfile/.zshrc.secret"

# Antigravity PATH
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
[ -d "$HOME/.antigravity-ide/antigravity-ide/bin" ] && export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"

# -------------------------------------
# PROMPT CONFIG
# -------------------------------------
setopt prompt_subst
prompt_context() {}
prompt_dir() {
	if [[ -z "$SSH_CLIENT" && -z "$SSH_TTY" ]]; then
		prompt_segment red white "$(shrink_path -f)"
	else
		prompt_segment blue white "$(shrink_path -f)"
	fi
}

# -------------------------------------
# AUTO TMUX
# -------------------------------------
if [[ -o interactive ]] && [ -t 0 ] && [ -z "$TMUX" ] && [ -z "$SSH_CLIENT" ] && [ -z "$SSH_TTY" ]; then
	if [ "${TERM_PROGRAM:-}" != "WarpTerminal" ] && command -v tmux >/dev/null 2>&1; then
		exec tmux new-session -A -s KA
	fi
fi
