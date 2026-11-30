var DOTNET_CLI_TELEMETRY_OPTOUT 1

# Run `dotnet ef <args>` from git root (CubeShop/ if present), in a subshell
_ef() {
    local git_root
    git_root="$(git rev-parse --show-toplevel)" || return
    (
        cd "$git_root" || return
        [ -d CubeShop ] && { cd CubeShop || return; }
        dotnet ef "$@"
    )
}

efupdate() { _ef database update "$@"; }

efmigrate() {
    [ -n "$1" ] || { echo "usage: efmigrate <MigrationName>" >&2; return 1; }
    _ef migrations add "$@"
}

# Non-zero exit if model has changes not yet in a migration (EF Core 8+)
efpending() {
    local out
    out="$(_ef migrations has-pending-model-changes "$@" 2>&1)"
    case "$out" in
        *"No changes have been made"*)
            printf '\e[1;42;30m ✔ CLEAN \e[0m \e[32mno model changes, nothing to migrate\e[0m\n' ;;
        *"Changes have been made"*)
            printf '\e[1;43;30m ▲ PENDING \e[0m \e[33mmodel changed, run efmigrate <Name>\e[0m\n'
            return 1 ;;
        *)
            printf '\e[1;41;97m ✖ ERROR \e[0m \e[31mcheck failed\e[0m\n%s\n' "$out" >&2
            return 2 ;;
    esac
}
