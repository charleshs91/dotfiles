# Branchlet: worktree manager completion + cd wrapper (added 2026-09-04)
_branchlet() {
  local -a commands
  commands=(
    'create:Create a new worktree'
    'list:List all worktrees'
    'delete:Delete a worktree'
    'settings:Manage configuration'
  )
  _arguments -C \
    '(-h --help)'{-h,--help}'[Show help]' \
    '(-v --version)'{-v,--version}'[Show version]' \
    '(-m --mode)'{-m,--mode}'[Set mode]:mode:(menu create list delete settings)' \
    '--from-wrapper[Called from shell wrapper]' \
    '1:command:->command'
  case "$state" in
    command) _describe -t commands 'branchlet commands' commands ;;
  esac
}
compdef _branchlet branchlet

branchlet() {
  if (( $# == 0 )); then
    local dir
    dir=$(FORCE_COLOR=3 command branchlet --from-wrapper)
    [[ -n "$dir" ]] && builtin cd "$dir" && echo "Branchlet: Navigated to $PWD"
  else
    command branchlet "$@"
  fi
}
