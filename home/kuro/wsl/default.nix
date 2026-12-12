{ lib, ... }:

{
  # Each Windows Terminal tab/pane gets its own tmux session: resume a
  # detached one (e.g. left over from a closed tab) or start a fresh one,
  # instead of mirroring a session that is already shown elsewhere.
  programs.zsh.initContent = lib.mkAfter ''
    if [[ -n "$WSL_DISTRO_NAME" && -z "$TMUX" && -t 0 ]]; then
      _tmux_detached=$(tmux list-sessions -F '#{session_attached} #{session_name}' 2>/dev/null \
        | awk '$1 == 0 { print $2; exit }')
      if [[ -n "$_tmux_detached" ]]; then
        tmux attach-session -t "$_tmux_detached"
      else
        tmux new-session
      fi
      unset _tmux_detached
    fi
  '';
}
