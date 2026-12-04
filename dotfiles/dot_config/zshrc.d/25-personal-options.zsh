# Personal shell options, on top of the Omarchy (or fallback) defaults.
setopt HIST_FIND_NO_DUPS
setopt notify
setopt nohup
setopt cdablevars
setopt ignoreeof
setopt nobgnice
setopt noclobber
setopt autopushd pushdminus pushdsilent pushdtohome

# Use the time binary rather than the reserved word
disable -r time
