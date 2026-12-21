case $- in
    *i*)
        if [ "$(id -u)" -ge 1000 ] && [ ! -e "$HOME/.local/state/chezmoi-bootstrapped" ] && command -v chezmoi >/dev/null; then
            chezmoi init --apply abhayprabhakarannair &&
                mkdir -p "$HOME/.local/state" &&
                touch "$HOME/.local/state/chezmoi-bootstrapped"
        fi
        ;;
esac
