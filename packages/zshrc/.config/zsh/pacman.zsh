# Installed-package discovery helpers (Arch only).
#
# Useful pacman filters:
#   pacman -Qe     explicitly installed
#   pacman -Qen    explicitly installed, official repos only
#   pacman -Qem    explicitly installed, foreign (AUR/manual)
#   pacman -Qent   explicitly installed and not required by another package
#
# SUPER + D (wofi) only lists GUI apps with a .desktop file; CLI tools never
# appear there. Record why a package is installed in docs/packages.md, or in
# ~/.secrets/packages (name=reason lines) to keep it out of the public repo.
if command -v pacman >/dev/null 2>&1; then
  # Resolve the repository from this file so existing Stow links work.
  _pkgs_doc=${${(%):-%x}:A:h:h:h:h:h}/docs/packages.md
  _pkgs_private=$HOME/.secrets/packages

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

  # Explicit packages with no reason in the public or private list.
  pkgs-undocumented() {
    [[ -r $_pkgs_doc ]] || return 0
    LC_ALL=C comm -23 \
      <(pacman -Qqe | LC_ALL=C sort) \
      <({ grep -oP '^\| `\K[^`]+' "$_pkgs_doc"
          [[ -r $_pkgs_private ]] && cut -d= -f1 "$_pkgs_private"; } | LC_ALL=C sort -u)
  }

  # After a successful `sudo pacman -S/-U`, remind about packages without a
  # reason. Silent when everything is documented; the exit status is sudo's.
  sudo() {
    command sudo "$@"
    local rc=$? arg install=0
    if [[ $1 == pacman ]] && (( rc == 0 )); then
      for arg in "$@"; do [[ $arg == -[SU]* ]] && install=1; done
      if (( install )); then
        local -a missing
        missing=( ${(f)"$(pkgs-undocumented)"} )
        (( $#missing )) && print -u2 -r -- \
          "pkgs: $#missing without a reason: ${(j:, :)missing} (add to docs/packages.md or ~/.secrets/packages)"
      fi
    fi
    return $rc
  }
fi
