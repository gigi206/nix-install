#!/usr/bin/env bash
set -euo pipefail

NIX_DIR="${NIX_DIR:-$HOME/.nix}"
BIN_DIR="${NIX_USER_CHROOT_BIN_DIR:-$HOME/.local/bin}"

download() {
    if command -v curl &>/dev/null; then
        curl -fsSL "$1"
    elif command -v wget &>/dev/null; then
        wget -qO- "$1"
    else
        echo -e "${RED}[ERROR]${NC} curl ou wget est requis." >&2
        exit 1
    fi
}

download_file() {
    if command -v curl &>/dev/null; then
        curl -fSL -o "$1" "$2"
    elif command -v wget &>/dev/null; then
        wget -qO "$1" "$2"
    else
        echo -e "${RED}[ERROR]${NC} curl ou wget est requis." >&2
        exit 1
    fi
}

NIX_USER_CHROOT_VERSION="${NIX_USER_CHROOT_VERSION:-$(download https://api.github.com/repos/nix-community/nix-user-chroot/releases/latest | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')}"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

check_user_namespaces() {
    if ! unshare --user --pid echo "" 2>/dev/null; then
        error "Les user namespaces non privilégiés ne sont pas disponibles. Activez-les ou utilisez un autre méthode."
    fi
    info "User namespaces disponibles."
}

detect_arch() {
    local arch
    arch="$(uname -m)"
    case "$arch" in
        x86_64)  echo "x86_64-unknown-linux-musl" ;;
        aarch64) echo "aarch64-unknown-linux-musl" ;;
        i686|i386) echo "i686-unknown-linux-musl" ;;
        *) error "Architecture non supportée: $arch" ;;
    esac
}

install_nix_user_chroot() {
    local target
    target="$(detect_arch)"
    local bin_name="nix-user-chroot-bin-${NIX_USER_CHROOT_VERSION}-${target}"
    local url="https://github.com/nix-community/nix-user-chroot/releases/download/${NIX_USER_CHROOT_VERSION}/${bin_name}"

    mkdir -p "$BIN_DIR"

    if command -v nix-user-chroot &>/dev/null; then
        warn "nix-user-chroot déjà installé, mise à jour..."
    fi

    info "Téléchargement de nix-user-chroot ${NIX_USER_CHROOT_VERSION} (${target})..."
    download_file "${BIN_DIR}/nix-user-chroot" "$url"
    chmod +x "${BIN_DIR}/nix-user-chroot"

    if ! echo "$PATH" | grep -q "$BIN_DIR"; then
        warn "Ajoutez $BIN_DIR à votre PATH :"
        warn "  echo 'export PATH=\"$BIN_DIR:\$PATH\"' >> ~/.bashrc && source ~/.bashrc"
    fi

    info "nix-user-chroot installé: ${BIN_DIR}/nix-user-chroot"
}

install_nix() {
    if [ -d "${NIX_DIR}/store" ]; then
        warn "Nix semble déjà installé dans ${NIX_DIR}."
        read -rp "Réinstaller ? [y/N] " choice
        [[ "$choice" =~ ^[Yy]$ ]] || { info "Installation annulée."; return; }
    fi

    mkdir -m 0755 -p "$NIX_DIR"

    info "Installation de Nix dans ${NIX_DIR}..."
    "${BIN_DIR}/nix-user-chroot" "$NIX_DIR" bash -c "$(command -v curl &>/dev/null && echo "curl -L" || echo "wget -qO-") https://nixos.org/nix/install | bash"

    info "Nix installé avec succès."
    info ""
    info "Pour entrer dans l'environnement Nix :"
    info "  nix-user-chroot $NIX_DIR bash -l"
}

main() {
    info "=== Installation de Nix sans root via nix-user-chroot ==="
    info ""

    check_user_namespaces
    install_nix_user_chroot
    install_nix

    info ""
    info "=== Terminé ==="
}

main "$@"
