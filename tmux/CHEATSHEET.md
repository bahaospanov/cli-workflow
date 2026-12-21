
All commands are prefixed by prefix command.
Default is `C-b` (Ctrl and b)
Now it's changed to `C-Space` (Ctrl and Space)

---
## Window
New window - `<prefix>` c
Switch window - `<prefix>` 1 (window number, starts at 1)
Cycle through windows - `<prefix>` n, `<prefix>` p
Swap windows number 2(src) and 1(dst)- `:swap-window -s 2 -t 1` 
Kill window - `<prefix>` &
Rename window - `<prefix>` ,

---
## Panes
Split into left and right panes - `<prefix>` %
Split into top and bottom panes - `<prefix>` "
Focus pane - `<prefix>` *direction*
Swap panes - `<prefix>` { or }
Select pane - `<prefix>` q, then pick pane number (1,2,...)
Toggle fullscreen pane - `<prefix>` z
Turn pane into a window - `<prefix>` !
Close pane - `<prefix>` x

---
## Sessions
Create session and attach - `tmux` in terminal
Create new session with a name - `tmux new -s my-session`
Create new session within tmux session - `:new`
List all sessions - `tmux ls`
Attach to last session - `tmux a`
List all sessions  - `<prefix>` s
Kill current session - `:kill-session`
Rename session - `<prefix>` $
Preview windows for each session - `<prefix>` w
Detach from session - `<prefix>` d
Kill session by name - `tmux kill-session -t mysession`
Attach to session by name - `tmux attach -t mysession`

---
## Navigation
Changed keybinding for switching between panes - `<C-h>` - left, `<C-j>` - down etc.
Cycle through windows - `M-H` or `M-L`

















