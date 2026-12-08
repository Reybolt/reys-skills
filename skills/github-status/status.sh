#!/usr/bin/env bash
# Sets, clears or shows the GitHub user status of the logged-in gh account.
#
#   status.sh busy [--for 90m|2h|1d] [--until HH:MM|"YYYY-MM-DD HH:MM"] [--message TEXT] [--emoji :code:] [--dry-run]
#   status.sh clear
#   status.sh show
#
# --until takes local time; a bare HH:MM that has passed today means tomorrow.
# Needs the gh CLI, logged in with the `user` scope. Runs on macOS and Linux.
set -euo pipefail

FORMAT='.data | (.viewer // .changeUserStatus).status
  | if . == null then "No status set"
    else "\(.emoji // "") \(.message // "")"
      + (if .indicatesLimitedAvailability then " [busy]" else "" end)
      + (if .expiresAt then " until \(.expiresAt | fromdateiso8601 | strflocaltime("%a %d %b %H:%M %Z"))" else " (no expiry)" end)
    end'
FIELDS='status{message emoji indicatesLimitedAvailability expiresAt}'

# GNU date (Linux) and BSD date (macOS) take different flags for the same conversions.
if date -d @0 +%s >/dev/null 2>&1; then
  GNU_DATE=1
else
  GNU_DATE=""
fi

die() {
  echo "github-status: $1" >&2
  exit 1
}

graphql() {
  local output
  if ! output=$(gh api graphql "$@" --jq "$FORMAT" 2>&1); then
    if [[ $output == *scope* || $output == *INSUFFICIENT_SCOPES* ]]; then
      die "the gh token needs the 'user' scope. Ask the user to run: gh auth refresh -h github.com -s user"
    fi
    die "$output"
  fi
  echo "$output"
}

# Epoch seconds of a local "YYYY-MM-DD HH:MM".
local_epoch() {
  if [[ -n $GNU_DATE ]]; then
    date -d "$1" +%s 2>/dev/null
  else
    date -j -f "%Y-%m-%d %H:%M:%S" "$1:00" +%s 2>/dev/null
  fi
}

tomorrow() {
  if [[ -n $GNU_DATE ]]; then
    date -d tomorrow +%Y-%m-%d
  else
    date -v+1d +%Y-%m-%d
  fi
}

utc() {
  if [[ -n $GNU_DATE ]]; then
    date -u -d "@$1" +%Y-%m-%dT%H:%M:%SZ
  else
    date -u -r "$1" +%Y-%m-%dT%H:%M:%SZ
  fi
}

expiry_after() {
  [[ $1 =~ ^([0-9]+)([mhd])$ ]] || die "--for must look like 90m, 2h or 1d"
  local seconds
  case ${BASH_REMATCH[2]} in
    m) seconds=60 ;;
    h) seconds=3600 ;;
    d) seconds=86400 ;;
  esac
  utc $(($(date +%s) + BASH_REMATCH[1] * seconds))
}

expiry_at() {
  local now epoch
  now=$(date +%s)
  if [[ $1 =~ ^[0-9]{1,2}:[0-9]{2}$ ]]; then
    epoch=$(local_epoch "$(date +%Y-%m-%d) $1") || die "--until time must be valid"
    if ((epoch <= now)); then
      # That time has passed today, so the status runs until it comes round tomorrow.
      epoch=$(local_epoch "$(tomorrow) $1")
    fi
  elif [[ $1 =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}\ [0-9]{1,2}:[0-9]{2}$ ]]; then
    epoch=$(local_epoch "$1") || die "--until date and time must be valid"
    ((epoch > now)) || die "--until must be in the future"
  else
    die '--until must be HH:MM or "YYYY-MM-DD HH:MM"'
  fi
  utc "$epoch"
}

command=${1:-show}
shift || true

case $command in
  show)
    graphql -f query="{viewer{$FIELDS}}"
    ;;
  clear)
    graphql -f query="mutation{changeUserStatus(input:{}){$FIELDS}}"
    ;;
  busy)
    message=Busy
    emoji=":no_entry:"
    expires=""
    dry_run=""
    while (($#)); do
      option=$1
      shift
      if [[ $option == --dry-run ]]; then
        dry_run=1
        continue
      fi
      (($#)) || die "$option needs a value"
      value=$1
      shift
      # Each assignment stands alone so that a failed conversion ends the script.
      case $option in
        --for)
          expires=$(expiry_after "$value")
          ;;
        --until)
          expires=$(expiry_at "$value")
          ;;
        --message)
          message=$value
          ;;
        --emoji)
          emoji=$value
          ;;
        *)
          die "unknown option $option"
          ;;
      esac
    done
    if [[ -n $dry_run ]]; then
      echo "would set: $emoji $message [busy] expiresAt=${expires:-none}"
      exit 0
    fi
    arguments=(-f m="$message" -f e="$emoji")
    if [[ -n $expires ]]; then
      arguments+=(-f x="$expires")
    fi
    graphql "${arguments[@]}" -f query="mutation(\$m:String,\$e:String,\$x:DateTime){changeUserStatus(input:{message:\$m,emoji:\$e,limitedAvailability:true,expiresAt:\$x}){$FIELDS}}"
    ;;
  *)
    die "unknown command $command (use busy, clear or show)"
    ;;
esac
