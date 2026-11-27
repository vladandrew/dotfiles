# Cheatsheet            (cheat · cheat <word> to filter · Super+Shift+/ for a window)

## Moving around
  z name            jump to a visited folder by part of its name     z sway
  z a b             several words narrow it down                     z dot way
  zi                pick a visited folder from a list
  dotfiles/sway     a path by itself works like cd
  ..  ...           up one / two folders
  cd -              back to the previous folder
  Alt+Left/Right    back / forward through visited folders
  dots              cd ~/dotfiles

## Listing            (the folder is listed automatically after every cd / z)
  ls                icons, folders first
  ll                long list with git status per file
  la                long list including hidden files
  lt                tree, two levels                                 lt -L 3 src

## Finding
  Alt+F             fuzzy-find files here; Enter puts the path on the command line
    Alt+O             ...in that picker: open with the default app (text -> Neovim)
    Tab               ...in that picker: mark several
  Alt+R / Ctrl+R    search command history
  fd name           find files by name                               fd -e pdf   fd -H name
  rg text           search inside files                              rg -i text ~/notes
  rg -l text        only the file names that contain it
  Alt+G             fuzzy git log
  Ctrl+Alt+S        fuzzy git status
  Ctrl+Alt+P        fuzzy process list
  Ctrl+V            fuzzy shell variables

## Files
  y                 yazi file manager; q quits and stays in that folder
    arrows / hjkl     move        Enter  go into folder / open file
    Space / v / Ctrl+a  select one / visual select / select all
    y                 copy selected        x   cut selected
    p                 paste into folder    P   paste, overwriting
    Y / X             clear the copy/cut buffer
    d                 trash                D   delete for good
    a / r             create file (end / for a dir) / rename
    .  / g g / G      show hidden / jump to top / bottom     q  quit
    /  n              search, next                  .  show hidden   ~  help
  v file            nvim file
  o file            open with the default app
  bat file          view a file with syntax colours

## Git
  g  gs  ga  gc     git · status · add · commit
  gca  gd  gds      commit --amend · diff · diff --staged
  gl                log, one line each, as a graph
  gp  gpl           push · pull
  gco  gsw          checkout · switch
  lg                lazygit (full-screen git UI; ? shows its keys)
  git diff          shown through delta: n / N jump between files

## System
  ro  roi  rou      rpm-ostree · install --apply-live · upgrade
  tb                toolbox enter
  sc  scu  jc       systemctl · systemctl --user · journalctl
  cliphist wipe     clear the clipboard history
  bluetoothctl power on     Bluetooth is off at login

## Terminal (Alacritty)
  Alt+V             Vi mode for scrollback (hjkl, v select, y copy, / search); Alt+V again to leave
  Ctrl+Shift+C / V  copy / paste
  Ctrl + / -        font size

## Desktop (sway, Super = the logo key)
  Super+Return      terminal                 Super+D          launcher (apps, then files)
  Super+Shift+D     yazi file manager in a new terminal
  Super+`           dropdown terminal: show / hide (its session stays alive)
  Super+Q           close window             Super+F          fullscreen
  Super+1..0        go to workspace          Super+Shift+1..0 move window there
  Super+hjkl/arrows focus                    +Shift           move the window
  Super+B / V       split side by side / stacked
  Super+S / W / E   stacking / tabbed / split layout
  Super+Shift+Space float on/off             Super+Space      focus floating <-> tiled
  Super+R           resize mode (arrows, Esc to leave)
  Super+Minus       show scratchpad          Super+Shift+Minus  send window to it
  Super+Shift+V     clipboard history
  Print             screenshot menu
  Super+P           displays: internal -> external -> mirror
  Ctrl+Alt+L        lock                     Super+Alt+Q      power menu
  Super+Shift+C     reload sway              Super+Shift+E    log out
  Super+Shift+/     this cheatsheet
