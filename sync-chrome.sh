#!/bin/sh
#
# Fetches the Slimefun5 shared tokens.css/site.css/header.html/footer.html
# and splices the header/footer partials into the HTML files passed as
# arguments, replacing whatever sits between these marker pairs:
#
#   <!-- sf:header -->   ...   <!-- sf:header:end -->
#   <!-- sf:footer -->   ...   <!-- sf:footer:end -->
#
# The markers themselves are kept; only the region between them is replaced.
# Running this script twice in a row on the same input produces a
# byte-identical result. A file with neither marker pair is reported on
# stderr and left byte-for-byte untouched.
#
# Usage:
#   sync-chrome.sh [-d css_dir] file.html [file.html ...]
#
# Options:
#   -d DIR   Directory to write tokens.css and site.css into (default: .).
#            Also settable via the SF_WEB_CSS_DIR environment variable;
#            -d takes precedence over the environment variable.
#
# Requires: curl, awk, grep, mktemp.

set -e

RAW_BASE="https://raw.githubusercontent.com/Slimefun5/web/main"
CSS_DIR="${SF_WEB_CSS_DIR:-.}"

usage() {
  echo "Usage: $0 [-d css_dir] file.html [file.html ...]" >&2
  exit 1
}

while getopts "d:h" opt; do
  case "$opt" in
    d) CSS_DIR="$OPTARG" ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))

[ "$#" -ge 1 ] || usage

WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

mkdir -p "$CSS_DIR"

fetch() {
  curl -sfL "$1" -o "$2"
}

fetch "$RAW_BASE/tokens.css" "$CSS_DIR/tokens.css"
fetch "$RAW_BASE/site.css" "$CSS_DIR/site.css"
fetch "$RAW_BASE/header.html" "$WORK_DIR/header.html"
fetch "$RAW_BASE/footer.html" "$WORK_DIR/footer.html"

# awk's index()/getline read the partial verbatim, so replacement text
# never passes through a sed/awk substitution pattern - & \ / need no escaping.
splice_region() {
  file="$1"
  start_marker="$2"
  end_marker="$3"
  partial="$4"

  if ! grep -qF "$start_marker" "$file" || ! grep -qF "$end_marker" "$file"; then
    echo "warning: $file has no $start_marker / $end_marker markers, leaving it untouched" >&2
    return 0
  fi

  tmp=$(mktemp)
  awk -v start="$start_marker" -v end="$end_marker" -v partial="$partial" '
    index($0, start) > 0 && !in_region {
      print $0
      while ((getline line < partial) > 0) print line
      close(partial)
      in_region = 1
      next
    }
    in_region {
      if (index($0, end) > 0) {
        print $0
        in_region = 0
      }
      next
    }
    { print $0 }
  ' "$file" > "$tmp"
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

for file in "$@"; do
  splice_region "$file" "<!-- sf:header -->" "<!-- sf:header:end -->" "$WORK_DIR/header.html"
  splice_region "$file" "<!-- sf:footer -->" "<!-- sf:footer:end -->" "$WORK_DIR/footer.html"
done
