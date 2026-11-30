#!/bin/bash
sql-compare() {
    local git_root
    git_root="$(git rev-parse --show-toplevel)" || return

    (
        cd "$git_root" || return

        local appsettings connection_string
        while IFS= read -r appsettings; do
            while IFS= read -r connection_string; do

              dotnet /home/oli/projects/sql-compare/bin/Debug/net8.0/sql-compare.dll \
                --source 'Server=localhost,1433;Database=fjallakofinn;User ID=sa;Password=DevPassword!123;Encrypt=True;TrustServerCertificate=True' \
                --target "$connection_string"
            done < <(
                rg -o '"Connections?String"[[:space:]]*:[[:space:]]*"[^"]+"' "$appsettings" \
                    | sed -E 's/^[^:]+:[[:space:]]*"([^"]+)"$/\1/'
            )
        done < <(rg --files -g 'appsettings.json')
    )
}
