#!/usr/bin/env bash
#
# Toggle between current session and given "popup" session.
# Created popup session using tmuxp if it does not exist.


######################################################################
# Defaults

# Binaries
_TMUX="tmux"
_TMUXP="tmuxp"

# Enable debugging if true
_DEBUG="false"

# Session to toggle to/from
_SESSION="popup"

######################################################################
#
# Utility functions
#

# Handle a debugging message
function debug()
{
  test ${_DEBUG} = "true" && echo "$*" || true
}

# Output an error message
function error()
{
  echo "$*" 1>&2
}

######################################################################
#
# Main
#

set -o errexit  # Exit on error

test -z "${TMUX}" && { error "$0 must be run from within tmux" ; exit 1 ; }

while getopts ":c:dh" opt; do
  case $opt in
    c) _TMUXP_CONFIG=$OPTARG ;;
    d) _DEBUG="true" ; debug "Debugging enabled" ;;
    h) cmd_help ; exit 0 ;;
    \?) echo "Invalid option: -$OPTARG" >&2 ;;
  esac
done

test $# -gt 0 && error "Ignoring extra aruments"

_CURRENT_SESSION="$(tmux display-message -p -F "#{session_name}")"
if test "${_CURRENT_SESSION}" = "${_SESSION}" ; then
  # Already in target session, jump back to last session
  ${_TMUX} switch-client -l

else
  # Not in target session, jump to it, creating it if needed
  if ${_TMUX} has-session -t "${_SESSION}" ; then
    debug "Session ${_SESSION} exists."
  else
    _TMUXP_CONFIG=${_TMUXP_CONFIG:-${_SESSION}}
    debug "Loading session ${_SESSION} from config file ${_TMUXP_CONFIG}"
    "${_TMUXP}" load -d "${_TMUXP_CONFIG}" > /dev/null
  fi

  debug "Attaching to ${_SESSION}"
  ${_TMUX} switch-client -t ${_SESSION}
fi

exit 0
