if status is-interactive
    # Commands to run in interactive sessions can go here
    # fzf.fish: file search on Alt+F, command history on Alt+R, git log on Alt+G
    # (its default Ctrl+Alt+L is the sway lock key)
    functions -q fzf_configure_bindings; and fzf_configure_bindings --directory=\ef --history=\er --git_log=\eg
    # in the Alt+F picker, Alt+O opens the highlighted file with its default app
    set fzf_directory_opts --bind "alt-o:execute-silent(setsid -f xdg-open {} &>/dev/null)"
    # Abbreviations: expand as you type (space/enter), so history keeps the full command
    abbr -a g git
    abbr -a gs git status
    abbr -a ga git add
    abbr -a gc git commit
    abbr -a gca git commit --amend
    abbr -a gd git diff
    abbr -a gds git diff --staged
    abbr -a gl git log --oneline --graph -20
    abbr -a gp git push
    abbr -a gpl git pull
    abbr -a gco git checkout
    abbr -a gsw git switch
    abbr -a v nvim
    abbr -a o open
    abbr -a .. cd ..
    abbr -a ... cd ../..
    abbr -a la ls -lah
    abbr -a sc systemctl
    abbr -a scu systemctl --user
    abbr -a jc journalctl
    abbr -a ro rpm-ostree
    abbr -a roi rpm-ostree install --apply-live
    abbr -a rou rpm-ostree upgrade
    abbr -a tb toolbox enter
    abbr -a dots cd ~/dotfiles
    abbr -a lg lazygit

    # eza as ls (icons, git status, folders first)
    if type -q eza
        # eza takes its file list from stdin when stdin is a pipe (and would
        # wait forever, or list nothing), so outside a terminal use plain ls
        function __eza
            if isatty stdin
                eza --group-directories-first --icons=auto $argv
            else
                command ls --color=auto $argv
            end
        end
        function ls --wraps eza
            __eza $argv
        end
        function ll --wraps eza
            if isatty stdin
                __eza -l --git $argv
            else
                command ls -l --color=auto $argv
            end
        end
        function lt --wraps eza --description "tree view, two levels"
            eza --tree --level=2 --group-directories-first --icons=auto $argv </dev/tty
        end
    end

    # zoxide: `z part-of-name` jumps to a folder you have visited, `zi` picks from a list
    type -q zoxide; and zoxide init fish | source

    # list the folder after every directory change (cd, z, Alt+Left/Right)
    function __auto_ls --on-variable PWD
        status is-command-substitution; and return
        ls
    end

    # yazi file manager: `y` opens it and leaves the shell in the folder you quit in
    function y
        set -l tmp (mktemp -t "yazi-cwd.XXXXXX")
        command yazi $argv --cwd-file="$tmp"
        if read -z -l cwd <"$tmp"; and test -n "$cwd"; and test "$cwd" != "$PWD"
            builtin cd -- "$cwd"
        end
        rm -f -- "$tmp"
    end

    # cheat: show the cheatsheet; `cheat word` shows only matching lines
    function cheat --description "keys and commands for this setup"
        set -l file ~/.config/fish/cheatsheet.md
        if test (count $argv) -gt 0
            grep -i --color=auto -e (string join '\|' -- $argv) $file
        else if type -q bat
            bat --style=plain --language=md --paging=never $file
        else
            cat $file
        end
    end

    # keep Ctrl+R working too (fzf_configure_bindings leaves it unbound)
    bind ctrl-r _fzf_search_history
    bind --mode insert ctrl-r _fzf_search_history
end

set -gx EDITOR nvim
set -gx VISUAL nvim

starship init fish | source
set fish_greeting
