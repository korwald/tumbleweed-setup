function append_dir(dir) {
    if (dir != "" && !seen[dir]++) {
        path = path (path == "" ? "" : ":") dir
    }
}

/^[[:space:]]*(export[[:space:]]+)?PATH[[:space:]]*=/ {
    sub(/^[^=]*=[[:space:]]*/, "")
    sub(/[[:space:]]*#.*/, "")
    gsub(/["']/, "")
    count = split($0, dirs, ":")
    next
}

/^[[:space:]]*(export[[:space:]]+)?HOMEBREW_(PREFIX|CELLAR|REPOSITORY)[[:space:]]*=/ { next }

{ print }

ENDFILE {
    for (i = 1; i <= count; i++) {
        dir = dirs[i]
        sub(/\/+$/, "", dir)
        if (dir ~ /^\// && dir != prefix "/bin" && dir != prefix "/sbin") {
            append_dir(dir)
        }
    }
    n = split("/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin", system_dirs, ":")
    for (i = 1; i <= n; i++) {
        append_dir(system_dirs[i])
    }
    print "PATH=" path ":" prefix "/bin:" prefix "/sbin"
    print "HOMEBREW_PREFIX=" prefix
    print "HOMEBREW_CELLAR=" prefix "/Cellar"
    print "HOMEBREW_REPOSITORY=" prefix "/Homebrew"
}
