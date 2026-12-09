#!/usr/bin/env bash
#
# ╔══════════════════════════════════════════════════════════════╗
# ║        DEVKIT - Auto Install Bahan Ngoding (dev tools)       ║
# ║        Linux + macOS (Intel/M1) | Powered by restugbk        ║
# ╚══════════════════════════════════════════════════════════════╝
#
# Install toolchain ngoding sekali klik: build tools, Git, GitHub CLI,
# Node.js, PHP + Composer, Python, Docker, Webinoly.
#
# Linux : sudo bash devkit.sh        (apt/dnf/yum/zypper/pacman/apk)
# macOS : bash devkit.sh             (Homebrew, JANGAN pakai sudo)
# Windows: pakai WSL (jalanin di Ubuntu WSL), atau devkit.ps1 (native)
#
# github: https://github.com/restugbk

# ────────────────────────────────────────────────────────────────
if [ -t 1 ]; then
    C_RESET='\033[0m'; C_BOLD='\033[1m'
    C_RED='\033[0;31m'; C_GREEN='\033[0;32m'; C_YELLOW='\033[0;33m'
    C_BLUE='\033[0;34m'; C_CYAN='\033[0;36m'; C_GRAY='\033[0;90m'
    C_MAGENTA='\033[0;35m'; C_BCYAN='\033[1;36m'; C_BBLUE='\033[1;34m'
    C_BGREEN='\033[1;32m'; C_BYELLOW='\033[1;33m'; C_BMAGENTA='\033[1;35m'
else
    C_RESET=''; C_BOLD=''; C_RED=''; C_GREEN=''; C_YELLOW=''
    C_BLUE=''; C_CYAN=''; C_GRAY=''; C_MAGENTA=''; C_BCYAN=''
    C_BBLUE=''; C_BGREEN=''; C_BYELLOW=''; C_BMAGENTA=''
fi

info()  { echo -e "${C_CYAN}  ›${C_RESET} $1"; }
ok()    { echo -e "${C_GREEN}  ✓${C_RESET} $1"; }
warn()  { echo -e "${C_YELLOW}  ⚠${C_RESET} $1"; }
err()   { echo -e "${C_RED}  ✗${C_RESET} $1"; }
title() { echo -e "\n${C_BOLD}${C_BBLUE}▌ $1${C_RESET}\n"; }

OS_KIND=""; OS_NAME=""; PKG=""; ARCH=""
NODE_MAJOR="22"   # default Node.js LTS

has() { command -v "$1" >/dev/null 2>&1; }

detect_os() {
    ARCH="$(uname -m)"
    if [ "$(uname -s)" = "Darwin" ]; then
        OS_KIND="mac"; PKG="brew"
        OS_NAME="macOS $(sw_vers -productVersion 2>/dev/null)"
        return
    fi
    OS_KIND="linux"
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        OS_NAME="${PRETTY_NAME:-$NAME}"
    else
        OS_NAME="$(uname -s)"
    fi
    if   command -v apt-get >/dev/null 2>&1; then PKG="apt"
    elif command -v dnf     >/dev/null 2>&1; then PKG="dnf"
    elif command -v yum     >/dev/null 2>&1; then PKG="yum"
    elif command -v zypper  >/dev/null 2>&1; then PKG="zypper"
    elif command -v pacman  >/dev/null 2>&1; then PKG="pacman"
    elif command -v apk     >/dev/null 2>&1; then PKG="apk"
    else PKG="unknown"; fi
}

require_root() {
    if [ "$OS_KIND" = "mac" ]; then
        if [ "$(id -u)" -eq 0 ]; then
            err "Di macOS JANGAN pakai sudo — Homebrew nolak dijalanin sebagai root."
            echo -e "     Jalanin: ${C_BOLD}bash $0${C_RESET}"
            exit 1
        fi
        return 0
    fi
    if [ "$(id -u)" -ne 0 ]; then
        err "Script harus dijalankan sebagai root / sudo."
        echo -e "     Pakai: ${C_BOLD}sudo bash $0${C_RESET}"
        exit 1
    fi
}

pause() { echo ""; read -rp "$(echo -e "${C_GRAY}  Tekan ENTER buat balik ke menu...${C_RESET}")" _; }
confirm() { read -rp "$(echo -e "${C_YELLOW}  ? ${1:-Lanjut?} (y/n): ${C_RESET}")" a; [[ "$a" =~ ^[yY]([eE][sS])?$ ]]; }

# Pastiin Homebrew ada (macOS)
ensure_brew() {
    has brew && return 0
    [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
    [ -x /usr/local/bin/brew ]    && eval "$(/usr/local/bin/brew shellenv)"
    if ! has brew; then
        info "Homebrew belum ada, install dari brew.sh (resmi)..."
        NONINTERACTIVE=1 /bin/bash -c \
            "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
            || { err "Gagal install Homebrew."; return 1; }
        if [ "$ARCH" = "arm64" ]; then eval "$(/opt/homebrew/bin/brew shellenv)"
        else eval "$(/usr/local/bin/brew shellenv)"; fi
    fi
    has brew || { err "brew gak kebaca di PATH."; return 1; }
}

pkg_update() {
    case "$PKG" in
        apt)    apt-get update -y >/dev/null 2>&1 ;;
        dnf)    dnf -y makecache >/dev/null 2>&1 || true ;;
        yum)    yum -y makecache >/dev/null 2>&1 || true ;;
        zypper) zypper --non-interactive refresh >/dev/null 2>&1 || true ;;
        pacman) pacman -Sy --noconfirm >/dev/null 2>&1 || true ;;
        apk)    apk update >/dev/null 2>&1 || true ;;
        brew)   brew update >/dev/null 2>&1 || true ;;
    esac
}

pkg_install() {
    local p="$*"
    case "$PKG" in
        apt)    DEBIAN_FRONTEND=noninteractive apt-get install -y $p ;;
        dnf)    dnf -y install $p ;;
        yum)    yum -y install $p ;;
        zypper) zypper --non-interactive install $p ;;
        pacman) pacman -S --noconfirm --needed $p ;;
        apk)    apk add --no-cache $p ;;
        brew)   brew install $p ;;
        *)      return 1 ;;
    esac
}

install_base() {
    title "INSTALL BASE TOOLS"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        info "Pastikan Xcode Command Line Tools (compiler)..."
        xcode-select -p >/dev/null 2>&1 || xcode-select --install 2>/dev/null
        brew install git wget >/dev/null 2>&1
        has git && ok "git: $(git --version | awk '{print $3}')" || err "git gagal"
        pause; return
    fi
    pkg_update
    info "Install compiler & utilitas dasar..."
    case "$PKG" in
        apt)    pkg_install build-essential git curl wget unzip zip ca-certificates gnupg ;;
        dnf|yum) $PKG -y groupinstall "Development Tools" >/dev/null 2>&1; pkg_install git curl wget unzip zip ca-certificates gcc gcc-c++ make ;;
        zypper) zypper --non-interactive install -t pattern devel_basis >/dev/null 2>&1; pkg_install git curl wget unzip zip gcc gcc-c++ make ;;
        pacman) pkg_install base-devel git curl wget unzip zip ;;
        apk)    pkg_install build-base git curl wget unzip zip ca-certificates ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    has git && ok "git: $(git --version | awk '{print $3}')" || err "git gagal"
    pause
}

install_node() {
    title "INSTALL NODE.JS + NPM"
    local major
    read -rp "$(echo -e "  ${C_CYAN}Versi Node.js major (enter = ${NODE_MAJOR}): ${C_RESET}")" major
    [ -z "$major" ] && major="$NODE_MAJOR"
    [[ "$major" =~ ^[0-9]+$ ]] || { err "Versi harus angka."; pause; return; }

    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        info "Install Node.js ${major} via Homebrew..."
        if brew install "node@${major}" >/dev/null 2>&1; then
            brew link --overwrite --force "node@${major}" >/dev/null 2>&1
        else
            brew install node >/dev/null 2>&1
        fi
        has node && ok "Node.js: $(node -v)"; has npm && ok "npm: $(npm -v)"
        has corepack && corepack enable >/dev/null 2>&1 && ok "corepack aktif (yarn & pnpm siap)"
        pause; return
    fi

    has curl || pkg_install curl >/dev/null 2>&1
    case "$PKG" in
        apt)
            info "Setup repo NodeSource (Node ${major}.x)..."
            curl -fsSL "https://deb.nodesource.com/setup_${major}.x" | bash - >/dev/null 2>&1
            pkg_install nodejs ;;
        dnf|yum)
            info "Setup repo NodeSource (Node ${major}.x)..."
            curl -fsSL "https://rpm.nodesource.com/setup_${major}.x" | bash - >/dev/null 2>&1
            pkg_install nodejs ;;
        zypper) pkg_install "nodejs${major}" npm || pkg_install nodejs npm ;;
        pacman) pkg_install nodejs npm ;;
        apk)    pkg_install nodejs npm ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    if has node; then
        ok "Node.js: $(node -v)"; has npm && ok "npm: $(npm -v)"
        has corepack && corepack enable >/dev/null 2>&1 && ok "corepack aktif (yarn & pnpm siap: 'corepack prepare')"
    else
        err "Node.js gagal keinstall."
    fi
    pause
}

install_php() {
    title "INSTALL PHP + EKSTENSI + COMPOSER"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        info "Install PHP + Composer via Homebrew..."
        brew install php composer >/dev/null 2>&1
        has php && ok "PHP: $(php -v 2>/dev/null | head -n1 | awk '{print $2}')" || err "PHP gagal"
        has composer && ok "Composer: $(composer --version 2>/dev/null | awk '{print $3}')"
        pause; return
    fi
    pkg_update
    info "Install PHP + ekstensi umum..."
    case "$PKG" in
        apt)    pkg_install php php-cli php-common php-curl php-mbstring php-xml php-zip php-gd php-bcmath php-mysql php-intl ;;
        dnf|yum) pkg_install php php-cli php-common php-mbstring php-xml php-gd php-bcmath php-mysqlnd php-intl php-json ;;
        zypper) pkg_install php8 php8-cli php8-mbstring php8-curl php8-zip php8-gd || pkg_install php php-cli ;;
        pacman) pkg_install php php-gd ;;
        apk)    pkg_install php php-cli php-mbstring php-curl php-xml php-zip php-gd php-bcmath php-phar php-openssl ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    if ! has php; then err "PHP gagal keinstall."; pause; return; fi
    ok "PHP: $(php -v 2>/dev/null | head -n1 | awk '{print $2}')"

    info "Install Composer (resmi getcomposer.org)..."
    local tmp="/tmp/composer-setup.$$.php"
    if curl -fsSL https://getcomposer.org/installer -o "$tmp"; then
        if php "$tmp" --install-dir=/usr/local/bin --filename=composer >/dev/null 2>&1; then
            ok "Composer: $(composer --version 2>/dev/null | awk '{print $3}')"
        else
            err "Composer gagal (cek ekstensi php-phar/openssl)."
        fi
        rm -f "$tmp"
    else
        err "Gagal download Composer installer."
    fi
    pause
}

install_python() {
    title "INSTALL PYTHON 3 + PIP"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        brew install python >/dev/null 2>&1
        has python3 && ok "Python: $(python3 --version 2>&1 | awk '{print $2}')" || err "Python gagal"
        has pip3 && ok "pip: $(pip3 --version 2>/dev/null | awk '{print $2}')"
        pause; return
    fi
    pkg_update
    case "$PKG" in
        apt)    pkg_install python3 python3-pip python3-venv python3-dev ;;
        dnf|yum) pkg_install python3 python3-pip python3-devel ;;
        zypper) pkg_install python3 python3-pip python3-devel ;;
        pacman) pkg_install python python-pip ;;
        apk)    pkg_install python3 py3-pip python3-dev ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    has python3 && ok "Python: $(python3 --version 2>&1 | awk '{print $2}')" || err "Python gagal"
    has pip3 && ok "pip: $(pip3 --version 2>/dev/null | awk '{print $2}')"
    pause
}

install_gh() {
    title "INSTALL GITHUB CLI (gh)"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        brew install gh >/dev/null 2>&1
        has gh && ok "gh: $(gh --version 2>/dev/null | head -n1 | awk '{print $3}')" || err "gh gagal"
        pause; return
    fi
    case "$PKG" in
        apt)
            has curl || pkg_install curl >/dev/null 2>&1
            install -m 0755 -d /etc/apt/keyrings
            curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
                | tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null 2>&1
            chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
            echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
                > /etc/apt/sources.list.d/github-cli.list
            apt-get update -y >/dev/null 2>&1
            pkg_install gh ;;
        dnf)    dnf -y install 'dnf-command(config-manager)' >/dev/null 2>&1
                dnf config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo >/dev/null 2>&1
                pkg_install gh ;;
        yum)    yum-config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo >/dev/null 2>&1
                pkg_install gh ;;
        zypper) pkg_install gh ;;
        pacman) pkg_install github-cli ;;
        apk)    pkg_install github-cli ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    has gh && ok "gh: $(gh --version 2>/dev/null | head -n1 | awk '{print $3}')" || err "gh gagal keinstall"
    pause
}

install_docker() {
    title "INSTALL DOCKER + COMPOSE"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        warn "Di macOS, Docker = Docker Desktop (aplikasi GUI)."
        if brew install --cask docker >/dev/null 2>&1; then
            ok "Docker Desktop terpasang — buka app ${C_BOLD}Docker${C_RESET} dulu biar daemon jalan."
        else
            err "Docker Desktop gagal (mungkin udah ada)."
        fi
        pause; return
    fi
    if has docker; then warn "Docker udah ada: $(docker --version 2>/dev/null)"; pause; return; fi
    info "Install via get.docker.com (resmi, multi-distro)..."
    if curl -fsSL https://get.docker.com | sh; then
        command -v systemctl >/dev/null 2>&1 && { systemctl enable docker >/dev/null 2>&1; systemctl start docker >/dev/null 2>&1; }
        ok "Docker: $(docker --version 2>/dev/null)"
        warn "Buat manajemen Docker lengkap (versi, rootless, monitoring), pakai tool docker-manager."
    else
        err "Docker gagal keinstall."
    fi
    pause
}

go_arch() { case "$ARCH" in x86_64|amd64) echo amd64 ;; aarch64|arm64) echo arm64 ;; armv7l|armhf) echo armv6l ;; *) echo amd64 ;; esac; }

install_go() {
    title "INSTALL GO (GOLANG)"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        brew install go >/dev/null 2>&1
        has go && ok "Go: $(go version | awk '{print $3}')" || err "Go gagal"
        pause; return
    fi
    has curl || pkg_install curl >/dev/null 2>&1
    local ver garch
    ver="$(curl -fsSL 'https://go.dev/VERSION?m=text' 2>/dev/null | head -n1)"
    [ -z "$ver" ] && { err "Gagal ambil versi Go terbaru dari go.dev."; pause; return; }
    garch="$(go_arch)"
    info "Download ${ver} (${garch}) dari go.dev (resmi, latest)..."
    if curl -fsSL "https://go.dev/dl/${ver}.linux-${garch}.tar.gz" -o /tmp/go.tgz; then
        rm -rf /usr/local/go && tar -C /usr/local -xzf /tmp/go.tgz && rm -f /tmp/go.tgz
        echo 'export PATH=$PATH:/usr/local/go/bin' > /etc/profile.d/go.sh
        export PATH=$PATH:/usr/local/go/bin
        has go && ok "Go: $(go version | awk '{print $3}') ${C_GRAY}(buka shell baru biar PATH kebaca)${C_RESET}" || err "Go gagal"
    else
        err "Gagal download Go dari go.dev."
    fi
    pause
}

install_rust() {
    title "INSTALL RUST (rustup)"
    has curl || pkg_install curl >/dev/null 2>&1
    info "Install via rustup (resmi sh.rustup.rs)..."
    if curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y >/dev/null 2>&1; then
        # shellcheck disable=SC1090
        [ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
        if has rustc; then ok "Rust: $(rustc --version | awk '{print $2}') ${C_GRAY}(source \$HOME/.cargo/env / shell baru)${C_RESET}"
        else ok "rustup terpasang ${C_GRAY}(buka shell baru buat 'cargo')${C_RESET}"; fi
    else
        err "Rust gagal keinstall."
    fi
    pause
}

install_java() {
    title "INSTALL JAVA (JDK)"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        brew install openjdk >/dev/null 2>&1
        warn "macOS: symlink kalau perlu: sudo ln -sfn \$(brew --prefix openjdk)/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk.jdk"
        has java && ok "Java: $(java -version 2>&1 | head -n1)" || warn "Buka shell baru buat 'java'."
        pause; return
    fi
    pkg_update
    case "$PKG" in
        apt)    pkg_install default-jdk ;;
        dnf|yum) pkg_install java-21-openjdk-devel || pkg_install java-openjdk-devel ;;
        zypper) pkg_install java-21-openjdk-devel || pkg_install java-openjdk-devel ;;
        pacman) pkg_install jdk-openjdk ;;
        apk)    pkg_install openjdk21 || pkg_install openjdk ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    has java && ok "Java: $(java -version 2>&1 | head -n1)" || err "Java gagal"
    pause
}

install_mysql() {
    title "INSTALL MYSQL / MARIADB SERVER"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        brew install mysql >/dev/null 2>&1; brew services start mysql >/dev/null 2>&1
        has mysql && ok "MySQL: $(mysql --version | awk '{print $3}')" || err "gagal"
        pause; return
    fi
    pkg_update
    case "$PKG" in
        apt)    pkg_install default-mysql-server || pkg_install mysql-server || pkg_install mariadb-server ;;
        dnf|yum) pkg_install mariadb-server ;;
        zypper) pkg_install mariadb ;;
        pacman) pkg_install mariadb; [ -d /var/lib/mysql/mysql ] || mariadb-install-db --user=mysql --basedir=/usr --datadir=/var/lib/mysql >/dev/null 2>&1 ;;
        apk)    pkg_install mariadb mariadb-client; [ -d /var/lib/mysql/mysql ] || mariadb-install-db >/dev/null 2>&1 ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    if command -v systemctl >/dev/null 2>&1; then
        systemctl enable --now mariadb >/dev/null 2>&1 || systemctl enable --now mysql >/dev/null 2>&1 || systemctl enable --now mysqld >/dev/null 2>&1
    fi
    if has mysql || has mariadb; then
        ok "Database server (MySQL/MariaDB) terpasang."
        warn "Amanin dulu: jalanin ${C_BOLD}mysql_secure_installation${C_RESET}"
    else err "Gagal keinstall."; fi
    pause
}

install_pg() {
    title "INSTALL POSTGRESQL"
    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        brew install postgresql >/dev/null 2>&1; brew services start postgresql >/dev/null 2>&1
        has psql && ok "psql: $(psql --version | awk '{print $3}')" || err "gagal"
        pause; return
    fi
    pkg_update
    case "$PKG" in
        apt)    pkg_install postgresql postgresql-contrib ;;
        dnf|yum) pkg_install postgresql-server postgresql-contrib
                 [ -d /var/lib/pgsql/data/base ] || postgresql-setup --initdb >/dev/null 2>&1 || postgresql-setup initdb >/dev/null 2>&1 ;;
        zypper) pkg_install postgresql-server ;;
        pacman) pkg_install postgresql
                 [ -d /var/lib/postgres/data/base ] || su - postgres -c "initdb --locale en_US.UTF-8 -D /var/lib/postgres/data" >/dev/null 2>&1 ;;
        apk)    pkg_install postgresql postgresql-contrib ;;
        *)      err "Distro gak didukung."; pause; return ;;
    esac
    command -v systemctl >/dev/null 2>&1 && systemctl enable --now postgresql >/dev/null 2>&1
    has psql && ok "PostgreSQL: $(psql --version | awk '{print $3}')" || err "Gagal / mungkin perlu init manual."
    pause
}

install_webinoly() {
    title "INSTALL WEBINOLY (LEMP STACK)"
    if [ "$PKG" != "apt" ]; then
        err "Webinoly cuma support Ubuntu/Debian (Linux). Platform/pkg kamu '$PKG' — gak didukung."
        pause; return
    fi
    warn "Webinoly ini buat SERVER HOSTING — bakal install Nginx + PHP + MySQL."
    warn "Jangan dijalanin bareng webserver lain yang udah ada (bisa bentrok port 80/443)."
    confirm "Lanjut install Webinoly (full LEMP stack)?" || { info "Dibatalkan."; pause; return; }
    has wget || pkg_install wget >/dev/null 2>&1
    info "Download & jalanin installer resmi Webinoly..."
    if wget -qO /tmp/weby qrok.es/wy; then
        bash /tmp/weby 3
        rm -f /tmp/weby
        if has nginx; then
            ok "Webinoly + stack terpasang."
            echo -e "   ${C_GRAY}Pakai: ${C_BOLD}sudo webinoly${C_RESET}${C_GRAY} / ${C_BOLD}sudo site domain.com -wp${C_RESET}${C_GRAY} (bikin site WordPress).${C_RESET}"
        else
            warn "Install selesai tapi nginx gak kedetek — cek output di atas."
        fi
    else
        err "Gagal download installer Webinoly (qrok.es/wy). Cek koneksi."
    fi
    pause
}

install_all() {
    title "INSTALL FULL DEV STACK"
    confirm "Install SEMUA dev stack (base, Node, PHP+Composer, Python, gh, Docker)?" || { info "Dibatalkan."; pause; return; }

    if [ "$PKG" = "brew" ]; then
        ensure_brew || { pause; return; }
        xcode-select -p >/dev/null 2>&1 || xcode-select --install 2>/dev/null
        info "Install via Homebrew..."
        brew install git wget node php composer python gh >/dev/null 2>&1
        brew install --cask docker >/dev/null 2>&1
        has git && ok "git $(git --version|awk '{print $3}')"
        has node && ok "Node $(node -v)"
        has php && ok "PHP $(php -v|head -1|awk '{print $2}')"
        has composer && ok "Composer $(composer --version|awk '{print $3}')"
        has python3 && ok "Python $(python3 --version 2>&1|awk '{print $2}')"
        has gh && ok "gh $(gh --version|head -1|awk '{print $3}')"
        echo ""; ok "Full stack (Homebrew) selesai. Docker = buka app Docker Desktop."
        pause; return
    fi

    install_base_silent; install_node_silent; install_php_silent
    install_python_silent; install_gh_silent; install_docker_silent
    echo ""; ok "Full stack selesai. Cek versi di menu [9]."
    pause
}
# versi 'silent' (tanpa prompt/pause) buat dipakai install_all di Linux
install_base_silent()   { pkg_update; case "$PKG" in apt) pkg_install build-essential git curl wget unzip zip ca-certificates gnupg >/dev/null 2>&1 ;; dnf|yum) $PKG -y groupinstall "Development Tools" >/dev/null 2>&1; pkg_install git curl wget unzip zip gcc gcc-c++ make >/dev/null 2>&1 ;; pacman) pkg_install base-devel git curl wget unzip zip >/dev/null 2>&1 ;; apk) pkg_install build-base git curl wget unzip zip >/dev/null 2>&1 ;; zypper) pkg_install git curl wget unzip zip gcc make >/dev/null 2>&1 ;; esac; has git && ok "base + git" || warn "base sebagian gagal"; }
install_node_silent()   { has curl || pkg_install curl >/dev/null 2>&1; case "$PKG" in apt) curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - >/dev/null 2>&1; pkg_install nodejs >/dev/null 2>&1 ;; dnf|yum) curl -fsSL "https://rpm.nodesource.com/setup_${NODE_MAJOR}.x" | bash - >/dev/null 2>&1; pkg_install nodejs >/dev/null 2>&1 ;; *) pkg_install nodejs npm >/dev/null 2>&1 ;; esac; has node && ok "Node.js $(node -v)" || warn "Node gagal"; }
install_php_silent()    { case "$PKG" in apt) pkg_install php php-cli php-curl php-mbstring php-xml php-zip php-gd php-bcmath php-mysql >/dev/null 2>&1 ;; dnf|yum) pkg_install php php-cli php-mbstring php-xml php-gd php-bcmath php-mysqlnd >/dev/null 2>&1 ;; apk) pkg_install php php-cli php-phar php-openssl php-mbstring >/dev/null 2>&1 ;; *) pkg_install php >/dev/null 2>&1 ;; esac; if has php; then curl -fsSL https://getcomposer.org/installer -o /tmp/cs.php 2>/dev/null && php /tmp/cs.php --install-dir=/usr/local/bin --filename=composer >/dev/null 2>&1; rm -f /tmp/cs.php; has composer && ok "PHP $(php -v|head -1|awk '{print $2}') + Composer" || ok "PHP $(php -v|head -1|awk '{print $2}')"; else warn "PHP gagal"; fi; }
install_python_silent() { case "$PKG" in apt) pkg_install python3 python3-pip python3-venv >/dev/null 2>&1 ;; pacman) pkg_install python python-pip >/dev/null 2>&1 ;; apk) pkg_install python3 py3-pip >/dev/null 2>&1 ;; *) pkg_install python3 python3-pip >/dev/null 2>&1 ;; esac; has python3 && ok "Python $(python3 --version 2>&1|awk '{print $2}')" || warn "Python gagal"; }
install_gh_silent()     { if [ "$PKG" = "apt" ]; then install -m 0755 -d /etc/apt/keyrings; curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null 2>&1; chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg; echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list; apt-get update -y >/dev/null 2>&1; pkg_install gh >/dev/null 2>&1; else case "$PKG" in pacman) pkg_install github-cli >/dev/null 2>&1 ;; *) pkg_install gh >/dev/null 2>&1 ;; esac; fi; has gh && ok "GitHub CLI $(gh --version 2>/dev/null|head -1|awk '{print $3}')" || warn "gh gagal"; }
install_docker_silent() { has docker && { ok "Docker udah ada"; return; }; curl -fsSL https://get.docker.com | sh >/dev/null 2>&1; command -v systemctl >/dev/null 2>&1 && { systemctl enable docker >/dev/null 2>&1; systemctl start docker >/dev/null 2>&1; }; has docker && ok "Docker $(docker --version 2>/dev/null|awk '{print $3}'|tr -d ,)" || warn "Docker gagal"; }

do_check() {
    title "CEK VERSI TOOL TERINSTALL"
    local rows=(
        "git|$(has git && git --version 2>/dev/null | awk '{print $3}')"
        "node|$(has node && node -v 2>/dev/null)"
        "npm|$(has npm && npm -v 2>/dev/null)"
        "php|$(has php && php -v 2>/dev/null | head -n1 | awk '{print $2}')"
        "composer|$(has composer && composer --version 2>/dev/null | awk '{print $3}')"
        "python3|$(has python3 && python3 --version 2>&1 | awk '{print $2}')"
        "pip3|$(has pip3 && pip3 --version 2>/dev/null | awk '{print $2}')"
        "gh|$(has gh && gh --version 2>/dev/null | head -n1 | awk '{print $3}')"
        "docker|$(has docker && docker --version 2>/dev/null | awk '{print $3}' | tr -d ,)"
        "go|$(has go && go version 2>/dev/null | awk '{print $3}')"
        "rustc|$(has rustc && rustc --version 2>/dev/null | awk '{print $2}')"
        "java|$(has java && java -version 2>&1 | head -n1 | awk -F\" '{print $2}')"
        "mysql|$(has mysql && mysql --version 2>/dev/null | awk '{print $3}' | tr -d ,)"
        "psql|$(has psql && psql --version 2>/dev/null | awk '{print $3}')"
    )
    for r in "${rows[@]}"; do
        local name="${r%%|*}" ver="${r#*|}"
        if [ -n "$ver" ]; then
            printf "   ${C_BGREEN}●${C_RESET} %-10s ${C_GRAY}%s${C_RESET}\n" "$name" "$ver"
        else
            printf "   ${C_RED}○${C_RESET} %-10s ${C_GRAY}belum ada${C_RESET}\n" "$name"
        fi
    done
    pause
}

do_git_config() {
    title "KONFIGURASI GIT"
    if ! has git; then err "Git belum keinstall (menu [1] dulu)."; pause; return; fi
    local name email
    read -rp "$(echo -e "  ${C_CYAN}Nama (user.name): ${C_RESET}")" name
    read -rp "$(echo -e "  ${C_CYAN}Email (user.email): ${C_RESET}")" email
    [ -n "$name" ]  && git config --global user.name "$name"
    [ -n "$email" ] && git config --global user.email "$email"
    git config --global init.defaultBranch main
    ok "Git dikonfigurasi:"
    echo -e "   ${C_GRAY}user.name  = $(git config --global user.name)${C_RESET}"
    echo -e "   ${C_GRAY}user.email = $(git config --global user.email)${C_RESET}"
    pause
}

print_header() {
    clear 2>/dev/null
    echo ""
    echo -e "${C_BCYAN}   ██████╗ ███████╗██╗   ██╗██╗  ██╗██╗████████╗${C_RESET}"
    echo -e "${C_BCYAN}   ██╔══██╗██╔════╝██║   ██║██║ ██╔╝██║╚══██╔══╝${C_RESET}"
    echo -e "${C_BBLUE}   ██║  ██║█████╗  ██║   ██║█████╔╝ ██║   ██║   ${C_RESET}"
    echo -e "${C_BBLUE}   ██║  ██║██╔══╝  ╚██╗ ██╔╝██╔═██╗ ██║   ██║   ${C_RESET}"
    echo -e "${C_BMAGENTA}   ██████╔╝███████╗ ╚████╔╝ ██║  ██╗██║   ██║   ${C_RESET}"
    echo -e "${C_BMAGENTA}   ╚═════╝ ╚══════╝  ╚═══╝  ╚═╝  ╚═╝╚═╝   ╚═╝   ${C_RESET}"
    echo ""
    echo -e "   ${C_BOLD}${C_BGREEN}DEVKIT AUTO INSTALLER${C_RESET} ${C_GRAY}|${C_RESET} ${C_BYELLOW}POWERED BY${C_RESET} ${C_BOLD}${C_BMAGENTA}RESTUGBK${C_RESET}"
    echo -e "   ${C_YELLOW}Github :${C_RESET} ${C_BBLUE}https://github.com/restugbk${C_RESET}"
    echo -e "   ${C_CYAN}════════════════════════════════════════════════${C_RESET}"
    echo ""
    echo -e "   ${C_YELLOW}OS  ${C_RESET} ${C_GRAY}:${C_RESET} ${C_BOLD}${OS_NAME}${C_RESET}"
    echo -e "   ${C_YELLOW}Pkg ${C_RESET} ${C_GRAY}:${C_RESET} ${C_BOLD}${PKG}${C_RESET} ${C_GRAY}·${C_RESET} ${C_BOLD}${ARCH}${C_RESET}"
    echo ""
}

print_menu() {
    echo -e "   ${C_CYAN}── INSTALL ───────────────────────────────────────${C_RESET}"
    echo -e "   ${C_BGREEN}[1]${C_RESET} Base tools ${C_GRAY}(compiler, git, curl, wget, zip)${C_RESET}"
    echo -e "   ${C_BGREEN}[2]${C_RESET} Node.js + npm ${C_GRAY}(+ corepack: yarn/pnpm)${C_RESET}"
    echo -e "   ${C_BGREEN}[3]${C_RESET} PHP + ekstensi + Composer"
    echo -e "   ${C_BGREEN}[4]${C_RESET} Python 3 + pip"
    echo -e "   ${C_BGREEN}[5]${C_RESET} GitHub CLI ${C_GRAY}(gh)${C_RESET}"
    echo -e "   ${C_BGREEN}[6]${C_RESET} Docker ${C_GRAY}(+ compose / Desktop di mac)${C_RESET}"
    echo -e "   ${C_CYAN}── BAHASA & DATABASE ─────────────────────────────${C_RESET}"
    echo -e "   ${C_BGREEN}[7]${C_RESET}  Go ${C_GRAY}(latest, go.dev)${C_RESET}"
    echo -e "   ${C_BGREEN}[8]${C_RESET}  Rust ${C_GRAY}(rustup)${C_RESET}"
    echo -e "   ${C_BGREEN}[9]${C_RESET}  Java / JDK"
    echo -e "   ${C_BGREEN}[10]${C_RESET} MySQL / MariaDB server"
    echo -e "   ${C_BGREEN}[11]${C_RESET} PostgreSQL server"
    echo -e "   ${C_CYAN}── HOSTING ───────────────────────────────────────${C_RESET}"
    echo -e "   ${C_BGREEN}[12]${C_RESET} Webinoly ${C_GRAY}(LEMP — Ubuntu/Debian aja)${C_RESET}"
    echo -e "   ${C_CYAN}── BULK & LAIN ───────────────────────────────────${C_RESET}"
    echo -e "   ${C_BYELLOW}[13]${C_RESET} Install dev stack inti ${C_GRAY}(1-6)${C_RESET}"
    echo -e "   ${C_BCYAN}[14]${C_RESET} Cek versi tool terinstall"
    echo -e "   ${C_BCYAN}[15]${C_RESET} Konfigurasi Git ${C_GRAY}(nama & email)${C_RESET}"
    echo -e "   ${C_CYAN}──────────────────────────────────────────────────${C_RESET}"
    echo -e "   ${C_BYELLOW}[0]${C_RESET}  Keluar"
    echo ""
}

main() {
    detect_os
    require_root
    while true; do
        print_header
        print_menu
        read -rp "$(echo -e "  ${C_CYAN}Pilih menu [0-15]: ${C_RESET}")" choice
        case "$choice" in
            1)  install_base ;;
            2)  install_node ;;
            3)  install_php ;;
            4)  install_python ;;
            5)  install_gh ;;
            6)  install_docker ;;
            7)  install_go ;;
            8)  install_rust ;;
            9)  install_java ;;
            10) install_mysql ;;
            11) install_pg ;;
            12) install_webinoly ;;
            13) install_all ;;
            14) do_check ;;
            15) do_git_config ;;
            0)  echo -e "\n  ${C_GREEN}Sampai jumpa, bro!${C_RESET}\n"; exit 0 ;;
            *)  err "Pilihan gak valid: '$choice'"; sleep 1 ;;
        esac
    done
}

main "$@"
