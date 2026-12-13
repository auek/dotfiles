# Installed-package discovery helpers (Arch only): `pkgs --help`.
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

  _pkgs_usage() {
    print -r -- 'Usage: pkgs [-r | -u | -h]
  (no option)         browse explicitly installed packages (needs fzf)
  -r, --recent        last 20 explicit installs, newest last
  -u, --undocumented  explicit packages with no reason in docs/packages.md
                      or ~/.secrets/packages (exit 1 if any)
  -h, --help          show this help'
  }

  # Last 20 explicit installs, newest at the bottom. Dependencies and upgrades
  # are skipped; the history only reaches back as far as /var/log/pacman.log.
  _pkgs_recent() {
    awk 'NR == FNR { explicit[$1]; next }
         /\[ALPM\] installed/ && ($4 in explicit) { print substr($1, 2, 10), $4 }' \
      <(pacman -Qqe) /var/log/pacman.log | tail -20
  }

  # Explicit packages with no reason in the public or private list.
  _pkgs_undocumented() {
    [[ -r $_pkgs_doc ]] || return 0
    local missing
    missing=$(LC_ALL=C comm -23 \
      <(pacman -Qqe | LC_ALL=C sort) \
      <({ grep -oP '^\| `\K[^`]+' "$_pkgs_doc"
          [[ -r $_pkgs_private ]] && cut -d= -f1 "$_pkgs_private"; } | LC_ALL=C sort -u))
    [[ -z $missing ]] && return 0
    print -r -- "$missing"
    return 1
  }

  pkgs() {
    if (( $# > 1 )); then
      _pkgs_usage >&2
      return 2
    fi
    case ${1-} in
      '')
        if ! command -v fzf >/dev/null 2>&1; then
          print -u2 -r -- "pkgs: fzf is required to browse; see pkgs --help"
          return 1
        fi
        pacman -Qqe | fzf --preview 'pacman -Qi {}'
        ;;
      -r|--recent) _pkgs_recent ;;
      -u|--undocumented) _pkgs_undocumented ;;
      -h|--help) _pkgs_usage ;;
      *)
        print -u2 -r -- "pkgs: unknown option: $1"
        _pkgs_usage >&2
        return 2
        ;;
    esac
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
        missing=( ${(f)"$(pkgs --undocumented)"} )
        (( $#missing )) && print -u2 -r -- \
          "pkgs: $#missing without a reason: ${(j:, :)missing} (add to docs/packages.md or ~/.secrets/packages)"
      fi
    fi
    return $rc
  }
fi
