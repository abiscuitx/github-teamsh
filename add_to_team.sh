#!/usr/bin/env bash
set -u

if [ -z "${users+x}" ]; then users=(); fi

ORG=""  # GitHub organization name
TEAM_SLUG=""  # Team slug
users=( )

failed=()

for arg in "$@"; do
  case "$arg" in
    ORG=*) ORG="${arg#ORG=}" ;; TEAM_SLUG=*) TEAM_SLUG="${arg#TEAM_SLUG=}" ;;
    USERS=*) val="${arg#USERS=}"; val="${val//,/ }"; read -r -a users <<< "$val" ;;
    CSV=*) csv_file="${arg#CSV=}"; if [ -f "$csv_file" ]; then
              idx=$(awk -F',' 'NR==1{for(i=1;i<=NF;i++){gsub(/^[ \t]+|[ \t]+$/,"",$i); if($i=="member_login") print i}}' "$csv_file") || true
              if [ -n "$idx" ]; then mapfile -t users < <(awk -v c=$idx -F',' 'NR>1{gsub(/^[ \t\"']+|[ \t\"']+$/,"",$c); if($c!="") print $c}' "$csv_file") || true
              else mapfile -t users < <(tail -n +2 "$csv_file" | awk -F',' '{gsub(/^[ \t\"']+|[ \t\"']+$/,"",$1); if($1!="") print $1}') || true; fi
            else echo "WARN: CSV file '$csv_file' not found; ignoring CSV argument." >&2; fi ;;
    --help|-h) echo "Usage: $0 [ORG=your-org] [TEAM_SLUG=slug] [USERS=a,b] [CSV=path]" ; exit 0 ;;
    *) ;;
  esac
done

echo "Preparing to add ${#users[@]} users to team '${TEAM_SLUG}' in org '${ORG}'"

# Validate variables and gh auth
if [ -z "${ORG}" ] || [ -z "${TEAM_SLUG}" ]; then
  echo "ERROR: ORG and TEAM_SLUG must be set."
  echo "Set them via environment or args, e.g.:"
  echo "  ORG=your-org TEAM_SLUG=your-team ./add_to_team.sh"
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "gh CLI not found. Please install GitHub CLI: https://cli.github.com/"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "gh CLI not authenticated. Running 'gh auth login' so you can authenticate now..."
  if ! gh auth login; then
    echo "gh auth login failed or was cancelled. Set GH_TOKEN or re-run the script after authenticating."
    exit 1
  fi
fi

if [ "${#users[@]:-0}" -eq 0 ]; then
  echo "No users to add."
else
  for u in "${users[@]}"; do
    echo "\n=== Adding: $u ==="
    if gh api --method PUT "/orgs/${ORG}/teams/${TEAM_SLUG}/memberships/${u}" -f role=member >/dev/null 2>&1; then
      echo "Added $u"
    else
      echo "Failed to add $u"
      failed+=("$u")
    fi
    sleep 0.2
  done
fi

echo "\n=== Complete ==="
if [ ${#failed[@]} -eq 0 ]; then
  echo "All users added successfully."
else
  echo "Failed to add the following users:"
  for f in "${failed[@]}"; do
    echo " - $f"
  done
  echo "You can retry individually, e.g. 'gh api --method PUT \"/orgs/${ORG}/teams/${TEAM_SLUG}/memberships/<user>\" -f role=member'"
fi

echo "\nListing current team members (raw JSON):"
gh api --paginate "/orgs/${ORG}/teams/${TEAM_SLUG}/members" || true
