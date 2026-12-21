case $- in
    *i*)
        if [ "$(id -u)" -ge 1000 ] && [ ! -d "$HOME/.local/share/chezmoi" ] && command -v chezmoi >/dev/null; then
            chezmoi init --apply abhayprabhakarannair
        fi
        ;;
esac
