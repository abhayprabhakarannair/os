case $PWD in
    /var/home/*) [ -d "/home/${PWD#/var/home/}" ] && cd "/home/${PWD#/var/home/}" ;;
esac
