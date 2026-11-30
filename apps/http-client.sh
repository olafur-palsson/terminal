## AWS

req() {
    node ~/projects/http-client-tui/dist/cli.js
}

# Prefix https://localhost:5001 if URL has no scheme
_http_url() {
    local url=$1
    [[ $url =~ ^[a-zA-Z][a-zA-Z0-9+.-]*:// ]] && { echo "$url"; return; }
    echo "https://localhost:5001/${url#/}"
}

# Skip cert check (-k) for localhost only
_http_insecure() {
    [[ $1 =~ ^https://(localhost|127\.0\.0\.1)(:|/|$) ]] && echo -k
}

# POST clipboard contents to a URL
ppost() {
    local body url
    body=$(wl-paste) || return 1
    read -rp "URL: " url
    [[ -z $url ]] && return 1
    url=$(_http_url "$url")
    curl -sS $(_http_insecure "$url") -X POST -H "Content-Type: application/json" --data-binary "$body" "$url"
}

# GET with clipboard JSON object + args as query params: gget key=val
gget() {
    local url p args=()
    read -rp "URL: " url
    [[ -z $url ]] && return 1
    url=$(_http_url "$url")
    while IFS= read -r p; do
        args+=(--data-urlencode "$p")
    done < <(wl-paste 2>/dev/null | jq -r 'to_entries[] | "\(.key)=\(.value)"')
    for p in "$@"; do args+=(--data-urlencode "$p"); done
    curl -sS $(_http_insecure "$url") -G "${args[@]}" "$url"
}
