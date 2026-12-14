if [ "$(id -u)" != 0 ] && [ -w /home/linuxbrew/.linuxbrew ] && [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
    if [ -z "${HOMEBREW_PREFIX-}" ]; then
        eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv sh | grep -v '^export PATH=')"
    fi
    case ":$PATH:" in
        *:/home/linuxbrew/.linuxbrew/bin:*) ;;
        *) export PATH="$PATH:/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin" ;;
    esac
fi
