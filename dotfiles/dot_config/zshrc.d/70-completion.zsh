# Completion styles shared by both paths
zstyle ':completion:*:*:*:*:processes' command 'ps -u $(whoami) -o pid,user,comm -w -w'
zstyle ':completion:*' rehash true
