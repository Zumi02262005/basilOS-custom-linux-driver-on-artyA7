# basilos.sh - basilOS shell prompt (sourced by /etc/profile for login shells).
# ANSI colour codes for the console palette slots in docs/STYLE.md:
#   32 green, 33 yellow, 35 magenta (purple); "1;" = bright.
# \[ \] wrap non-printing codes so the shell can measure the prompt width.

GREEN='\[\e[1;32m\]'
YELLOW='\[\e[1;33m\]'
PURPLE='\[\e[1;35m\]'
RESET='\[\e[0m\]'

# %TODO(P2): build your prompt from the pieces above. BusyBox ash understands
#   \u (user), \h (host), \w (working dir). Suggested look:  root@basilos:/root $
#   with user@host green, the path purple and the "$" yellow. Check it on both the
#   serial console and the monitor.
PS1='\u@\h:\w \$ '
export PS1

alias ls='ls --color=auto'
