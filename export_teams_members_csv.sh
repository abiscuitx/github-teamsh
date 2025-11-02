#!/usr/bin/env bash
set -euo pipefail

ORG="" # set your GitHub organization here (or pass via environment or args)
OUT_DIR="." # default output directory
OUT_FILE="$OUT_DIR/teams_members.csv"

for arg in "$@"; do
  case "$arg" in
    ORG=*) ORG="${arg#ORG=}" ;; OUT_DIR=*) OUT_DIR="${arg#OUT_DIR=}" ;; OUT_FILE=*) OUT_FILE="${arg#OUT_FILE=}" ;;
    --help|-h) echo "Usage: $0 [ORG=your-org] [OUT_DIR=.]" ; exit 0 ;;
    *) ;;
  esac
done

OUT_FILE="${OUT_FILE:-$OUT_DIR/teams_members.csv}"

if [ -z "${ORG}" ]; then
  echo "ERROR: ORG is empty. Set ORG in the script or pass it as an environment/arg, e.g."
  echo "  ORG=your-org ./export_teams_members_csv.sh"
  exit 1
fi

# small helper to escape CSV fields
csv_escape() {
  local s
  s="$1"
  # double any existing double-quotes safely using sed
  s="$(printf '%s' "$s" | sed 's/"/""/g')"
  printf '%s' "$s"
}

# header
printf '%s\n' "team_slug,team_name,member_login,member_url" > "$OUT_FILE"

# verify gh exists and authenticated
if ! command -v gh >/dev/null 2>&1; then
  echo "gh CLI not found. Install it first: https://cli.github.com/"
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "gh CLI not authenticated. Running 'gh auth login' so you can authenticate now..."
  if ! gh auth login; then
    echo "gh auth login failed or was cancelled. Set GH_TOKEN or re-run the script after authenticating."
    exit 1
  fi
fi

# iterate teams
# produce lines: slug\tname
teams=$(gh api --paginate "/orgs/${ORG}/teams" --jq '.[] | "\(.slug)\t\(.name)"' | sed -E 's/^"(.*)"$/\1/')

if [ -z "$teams" ]; then
  echo "No teams found for org ${ORG} or API returned empty."
  exit 1
fi

while IFS=$'\t' read -r slug name; do
  # get members for this team
  members=$(gh api --paginate "/orgs/${ORG}/teams/${slug}/members" --jq '.[] | "\(.login)\t\(.html_url)"' | sed -E 's/^"(.*)"$/\1/') || true

  if [ -z "$members" ]; then
    # no members -> still record team with empty member
    printf '%s,"%s",%s,%s\n' "$slug" "$(csv_escape "$name")" "" "" >> "$OUT_FILE"
  else
    while IFS=$'\t' read -r login url; do
      printf '%s,"%s",%s,%s\n' "$slug" "$(csv_escape "$name")" "$login" "$url" >> "$OUT_FILE"
    done <<< "$members"
  fi

done <<< "$teams"

echo "CSV generated: $OUT_FILE"
