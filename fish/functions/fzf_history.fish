function fzf_history --description 'Filter history interactively'
    if not command -s fzf >/dev/null
        echo 'historyf: fzf not found'
        return 1
    end
    history | fzf --tiebreak=index --header="Select history" -q (commandline -b) | read -l fzf_last_select
    if [ $fzf_last_select ]
        commandline -rb $fzf_last_select
    end
    commandline -f repaint
end
