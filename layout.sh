#!/usr/bin/env bash

# --- geometry vars (adjust to your setup) ---
LEFT_X=0             # left monitor X offset
RIGHT_X=1920         # right monitor X offset
Y=0                  # top of both monitors
WIDTH=1920           # monitor width
HEIGHT=1036          # monitor height minus 44px for the taskbar

# --- Cursor and Zen in workspace 1 (idx 0) ---
wmctrl -r "Visual Studio Code" -b remove,fullscreen
wmctrl -r "Visual Studio Code" \
       -b add,sticky,remove,maximized_vert,remove,maximized_horz
wmctrl -r "Visual Studio Code" -e "0,${LEFT_X},${Y},${WIDTH},${HEIGHT}"

wmctrl -x -r "Navigator.zen" \
       -b remove,fullscreen,remove,maximized_vert,remove,maximized_horz
wmctrl -x -r "Navigator.zen" -t 0
wmctrl -x -r "Navigator.zen" -e "0,${RIGHT_X},${Y},${WIDTH},${HEIGHT}"
wmctrl -x -r "Navigator.zen" -b add,maximized_vert,maximized_horz


# --- Microsoft Teams in workspace 2 (idx 1) ---
wmctrl -x -r "teams-for-linux.teams-for-linux" \
       -b remove,fullscreen,remove,maximized_vert,remove,maximized_horz
wmctrl -x -r "teams-for-linux.teams-for-linux" -t 1
wmctrl -x -r "teams-for-linux.teams-for-linux" -e "0,${RIGHT_X},${Y},${WIDTH},${HEIGHT}"
wmctrl -x -r "teams-for-linux.teams-for-linux" -b add,maximized_vert,maximized_horz

sleep 10

# --- Microsoft Teams (workspace 3 = idx 2, left monitor, maximized) ---
wmctrl -x -r "pgadmin4.pgadmin4" \
       -b remove,fullscreen,remove,maximized_vert,remove,maximized_horz
wmctrl -x -r "pgadmin4.pgadmin4" -t 2
wmctrl -x -r "pgadmin4.pgadmin4" -e "0,${RIGHT_X},${Y},${WIDTH},${HEIGHT}"
wmctrl -x -r "pgadmin4.pgadmin4" -b add,maximized_vert,maximized_horz

#!/bin/bash
while sleep 5; do
    wmctrl -r "Visual Studio Code" -b add,sticky
done

