# Installed-package discovery helpers (Arch only).
#
# Useful pacman filters:
#   pacman -Qe     explicitly installed
#   pacman -Qen    explicitly installed, official repos only
#   pacman -Qem    explicitly installed, foreign (AUR/manual)
#   pacman -Qent   explicitly installed and not required by another package
#
# SUPER + D (wofi) only lists GUI apps with a .desktop file; CLI tools never
# appear there. Record why a package is installed in docs/packages.md.
if command -v pacman >/dev/null 2>&1; then
  # Browse explicitly installed packages with their pacman details.
  if command -v fzf >/dev/null 2>&1; then
    pkgs() {
      pacman -Qqe | fzf --preview 'pacman -Qi {}'
    }
  fi

  # Last 20 explicit installs, newest at the bottom. Dependencies and upgrades
  # are skipped; the history only reaches back as far as /var/log/pacman.log.
  pkgs-recent() {
    awk 'NR == FNR { explicit[$1]; next }
         /\[ALPM\] installed/ && ($4 in explicit) { print substr($1, 2, 10), $4 }' \
      <(pacman -Qqe) /var/log/pacman.log | tail -20
  }
fi
