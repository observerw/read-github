#!/usr/bin/env bash

set -euo pipefail

die() {
  printf '%s\n' "$*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Missing required command: $1"
}

uri_encode_path() {
  local raw="${1:-}"
  local out=""
  local segment

  [[ -z "$raw" ]] && return 0

  need_cmd jq

  IFS='/' read -r -a __segments <<<"$raw"
  for segment in "${__segments[@]}"; do
    if [[ -n "$out" ]]; then
      out+="/"
    fi
    out+="$(jq -rn --arg v "$segment" '$v|@uri')"
  done

  printf '%s' "$out"
}

strip_leading_slash() {
  local value="${1:-}"
  value="${value#/}"
  printf '%s' "$value"
}

parse_repo_input() {
  local input="${1:-}"
  local rest path_parts=()

  REPO=""
  URL_REF=""
  URL_PATH=""

  if [[ "$input" =~ ^https?://github\.com/([^/]+)/([^/]+)(/.*)?$ ]]; then
    REPO="${BASH_REMATCH[1]}/${BASH_REMATCH[2]%.git}"
    rest="${BASH_REMATCH[3]:-}"
    rest="${rest#/}"

    if [[ -n "$rest" ]]; then
      IFS='/' read -r -a __parts <<<"$rest"
      if [[ "${#__parts[@]}" -ge 2 ]] && [[ "${__parts[0]}" == "tree" || "${__parts[0]}" == "blob" ]]; then
        URL_REF="${__parts[1]}"
        if [[ "${#__parts[@]}" -gt 2 ]]; then
          path_parts=("${__parts[@]:2}")
          URL_PATH="$(IFS=/; printf '%s' "${path_parts[*]}")"
        fi
      fi
    fi
    return 0
  fi

  if [[ "$input" =~ ^[^/]+/[^/]+$ ]]; then
    REPO="$input"
    return 0
  fi

  die "Expected OWNER/REPO or a GitHub URL, got: $input"
}

resolve_endpoint() {
  local repo="$1"
  local path="${2:-}"
  local encoded_path

  if [[ -z "$path" ]]; then
    printf 'repos/%s/contents' "$repo"
    return 0
  fi

  encoded_path="$(uri_encode_path "$path")"
  printf 'repos/%s/contents/%s' "$repo" "$encoded_path"
}
