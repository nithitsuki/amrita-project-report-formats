#!/usr/bin/env bash
# One-shot installer for the Amrita report demo.
# Installs Git and Typst when missing, clones the template, compiles it and opens it.
# Works on Linux and macOS.

set -u

COURSE_DEMO=0
for arg in "$@"; do
  case "$arg" in
    --course) COURSE_DEMO=1 ;;
    -h|--help) printf 'Usage: %s [--course]\n' "$0"; exit 0 ;;
  esac
done

REPO_URL="${REPO_URL:-https://github.com/nithitsuki/amrita-project-report-formats.git}"
DEST="${REPO_DIR:-$HOME/amrita-report-demo}"

say() { printf '%s\n' "$*"; }
warn() { printf '\n%s\n' "$*" >&2; }

fetch_file() {
  # $1 = URL, $2 = destination
  if command -v curl >/dev/null 2>&1; then
    curl -fL "$1" -o "$2" && return 0
  fi
  if command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1" && return 0
  fi
  return 1
}

open_path() {
  [ "${DEMO_NO_OPEN:-0}" = "1" ] && return 0
  case "$(uname -s)" in
    Darwin)
      open "$1" >/dev/null 2>&1 || true
      ;;
    Linux)
      if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$1" >/dev/null 2>&1 &
      else
        say "Open this yourself: $1"
      fi
      ;;
    *)
      say "Open this yourself: $1"
      ;;
  esac
}

# ---------------------------------------------------------------------------
# Git
# ---------------------------------------------------------------------------
find_git() {
  command -v git >/dev/null 2>&1
}

install_git() {
  say "Git was not found. Trying to install it..."
  sudo_cmd=""
  if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1; then
    sudo_cmd="sudo"
  fi

  if command -v pacman >/dev/null 2>&1; then
    $sudo_cmd pacman -S --noconfirm --needed git
  elif command -v apt-get >/dev/null 2>&1; then
    $sudo_cmd apt-get update -qq && $sudo_cmd apt-get install -y git
  elif command -v dnf >/dev/null 2>&1; then
    $sudo_cmd dnf install -y git
  elif command -v zypper >/dev/null 2>&1; then
    $sudo_cmd zypper --non-interactive install git
  elif command -v apk >/dev/null 2>&1; then
    $sudo_cmd apk add git
  elif [ "$(uname -s)" = "Darwin" ]; then
    if command -v brew >/dev/null 2>&1; then
      brew install git
    else
      xcode-select --install >/dev/null 2>&1 || true
    fi
  else
    return 1
  fi

  hash -r 2>/dev/null || true
  find_git
}

# ---------------------------------------------------------------------------
# Typst
# ---------------------------------------------------------------------------
find_typst() {
  if command -v typst >/dev/null 2>&1; then
    TYPST=$(command -v typst)
    return 0
  fi
  for candidate in "$HOME/.local/bin/typst" /opt/homebrew/bin/typst /usr/local/bin/typst; do
    if [ -x "$candidate" ]; then
      TYPST="$candidate"
      PATH="$(dirname "$candidate"):$PATH"
      export PATH
      return 0
    fi
  done
  return 1
}

install_typst_binary() {
  os=$(uname -s)
  arch=$(uname -m)
  case "$os:$arch" in
    Linux:x86_64|Linux:amd64)  asset="typst-x86_64-unknown-linux-musl.tar.xz" ;;
    Linux:aarch64|Linux:arm64) asset="typst-aarch64-unknown-linux-musl.tar.xz" ;;
    Darwin:x86_64)             asset="typst-x86_64-apple-darwin.tar.xz" ;;
    Darwin:arm64)              asset="typst-aarch64-apple-darwin.tar.xz" ;;
    *) return 1 ;;
  esac
  command -v tar >/dev/null 2>&1 || return 1

  tmp=$(mktemp -d 2>/dev/null) || return 1
  url="https://github.com/typst/typst/releases/latest/download/$asset"
  say "Downloading Typst from $url"
  if ! fetch_file "$url" "$tmp/typst.tar.xz"; then
    rm -rf "$tmp"
    return 1
  fi
  if ! tar -xf "$tmp/typst.tar.xz" -C "$tmp"; then
    rm -rf "$tmp"
    return 1
  fi
  src=$(find "$tmp" -type f -name typst 2>/dev/null | head -n 1)
  if [ -z "$src" ]; then
    rm -rf "$tmp"
    return 1
  fi
  mkdir -p "$HOME/.local/bin" || { rm -rf "$tmp"; return 1; }
  cp "$src" "$HOME/.local/bin/typst" || { rm -rf "$tmp"; return 1; }
  chmod +x "$HOME/.local/bin/typst" || { rm -rf "$tmp"; return 1; }
  rm -rf "$tmp"
  PATH="$HOME/.local/bin:$PATH"
  export PATH
  hash -r 2>/dev/null || true
  find_typst
}

install_typst() {
  say "Typst was not found. Trying to install it..."
  case "$(uname -s)" in
    Darwin)
      if command -v brew >/dev/null 2>&1; then
        brew install typst && find_typst && return 0
      fi
      ;;
    Linux)
      sudo_cmd=""
      if [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null 2>&1; then
        sudo_cmd="sudo"
      fi
      if command -v pacman >/dev/null 2>&1; then
        $sudo_cmd pacman -S --noconfirm --needed typst && find_typst && return 0
      elif command -v snap >/dev/null 2>&1; then
        $sudo_cmd snap install typst && find_typst && return 0
      fi
      ;;
  esac
  install_typst_binary
}

# ---------------------------------------------------------------------------
# Get the repository
# ---------------------------------------------------------------------------
get_repo() {
  if find_git; then
    if [ -d "$DEST/.git" ]; then
      say "Updating $DEST..."
      git -C "$DEST" pull --ff-only >/dev/null 2>&1 || true
      return 0
    fi
    if [ -e "$DEST" ] && [ ! -d "$DEST/.git" ] && [ -f "$DEST/typst/report-template.typ" ]; then
      say "Using existing template at $DEST."
      return 0
    fi
    say "Cloning $REPO_URL..."
    if git clone --depth 1 "$REPO_URL" "$DEST"; then
      return 0
    fi
  fi

  # No Git, or cloning failed: fall back to the repository archive.
  warn "Git is unavailable or cloning failed. Downloading the repository archive instead."
  archive="${REPO_URL%.git}/archive/refs/heads/main.tar.gz"
  tmp=$(mktemp -d 2>/dev/null) || return 1
  if ! fetch_file "$archive" "$tmp/repo.tar.gz"; then
    rm -rf "$tmp"
    return 1
  fi
  if ! tar -xzf "$tmp/repo.tar.gz" -C "$tmp"; then
    rm -rf "$tmp"
    return 1
  fi
  src=$(find "$tmp" -maxdepth 1 -type d -name '*-main' | head -n 1)
  if [ -z "$src" ]; then
    rm -rf "$tmp"
    return 1
  fi
  mkdir -p "$DEST" || { rm -rf "$tmp"; return 1; }
  cp -R "$src/." "$DEST/" || { rm -rf "$tmp"; return 1; }
  rm -rf "$tmp"
}

# ---------------------------------------------------------------------------
# Run
# ---------------------------------------------------------------------------
if ! find_git; then
  install_git || true
fi

if ! get_repo; then
  warn "Could not download the template."
  warn "Check your network connection and that the repository is public:"
  warn "  $REPO_URL"
  exit 1
fi

if [ ! -f "$DEST/typst/report-template.typ" ] || [ ! -f "$DEST/typst/amrita_logo.png" ] || [ ! -f "$DEST/typst/course-report.typ" ] || [ ! -f "$DEST/typst/amrita_logo_full.png" ]; then
  warn "The template files are missing from $DEST."
  exit 1
fi

if [ "$COURSE_DEMO" = "1" ]; then
  DEMO="$DEST/demo-course"
  TEMPLATE="$DEST/typst/course-report.typ"
  LOGO_NAME="amrita_logo_full.png"
else
  DEMO="$DEST/demo"
  TEMPLATE="$DEST/typst/report-template.typ"
  LOGO_NAME="amrita_logo.png"
fi

mkdir -p "$DEMO" || exit 1
if [ ! -f "$DEMO/report.typ" ]; then
  cp "$TEMPLATE" "$DEMO/report.typ" || exit 1
fi
if [ ! -f "$DEMO/$LOGO_NAME" ]; then
  cp "$DEST/typst/$LOGO_NAME" "$DEMO/$LOGO_NAME" || exit 1
fi
say "Demo folder: $DEMO"

if ! find_typst; then
  if ! install_typst; then
    warn "Typst is not installed, and automatic installation did not work."
    warn "Install it manually from https://github.com/typst/typst#installation"
    warn "Then run: cd \"$DEST\" && ./scripts/bootstrap.sh"
    open_path "$DEMO"
    exit 1
  fi
fi
say "Using Typst: $TYPST ($("$TYPST" --version 2>/dev/null || echo 'unknown version'))"

say "Compiling report.typ..."
if ! "$TYPST" compile "$DEMO/report.typ" "$DEMO/report.pdf"; then
  warn "Typst is installed, but the demo failed to compile."
  warn "Run it manually: cd \"$DEMO\" && \"$TYPST\" compile report.typ"
  open_path "$DEMO"
  exit 1
fi

say "PDF: $DEMO/report.pdf"
say "Edit: $DEMO/report.typ"
say "If the PDF did not open automatically, open it from the demo folder."

open_path "$DEMO"
open_path "$DEMO/report.pdf"
