#!/bin/bash
# Follows https://github.com/bitnami/containers/blob/main/bitnami/spark/4.0/debian-12/rootfs/opt/bitnami/scripts/spark/run.sh

SPARK_DEBUG="${SPARK_DEBUG:-false}"

MODULE="$(basename "$0")"
RESET='\033[0m'
BLACK='\033[38;5;0m'
RED='\033[38;5;1m'
GREEN='\033[38;5;2m'
YELLOW='\033[38;5;3m'
BLUE='\033[38;5;4m'
MAGENTA='\033[38;5;5m'
CYAN='\033[38;5;6m'
WHITE='\033[38;5;7m'


stderr_print() {
    printf "%b\\n" "${*}" >&2
}


log() {
    stderr_print "${SPARK_DEBUG:+${CYAN}${MODULE:-} ${MAGENTA}$(date "+%Y-%m-%d %T.%2N ")}${RESET}${*}"
}


info() {
    log "${GREEN}INFO ${RESET} ==> ${*}"
}


am_i_root() {
    if [[ "$(id -u)" = "0" ]]; then
        true
    else
        false
    fi
}


exec_as_user() {
    run_chroot --replace-process "$@"
}


run_chroot() {
    local userspec
    local user
    local homedir
    local replace=false
    local -r cwd="$(pwd)"

    # Parse and validate flags
    while [[ "$#" -gt 0 ]]; do
        case "$1" in
            -r | --replace-process)
                replace=true
                ;;
            --)
                shift
                break
                ;;
            -*)
                stderr_print "unrecognized flag $1"
                return 1
                ;;
            *)
                break
                ;;
        esac
        shift
    done

    # Parse and validate arguments
    if [[ "$#" -lt 2 ]]; then
        echo "expected at least 2 arguments"
        return 1
    else
        userspec=$1
        shift

        # userspec can optionally include the group, so we parse the user
        user=$(echo "$userspec" | cut -d':' -f1)
    fi

    if ! am_i_root; then
        error "Could not switch to '${userspec}': Operation not permitted"
        return 1
    fi

    # Get the HOME directory for the user to switch, as chroot does
    # not properly update this env and some scripts rely on it
    homedir=$(eval echo "~${user}")
    if [[ ! -d $homedir ]]; then
        homedir="${HOME:-/}"
    fi

    # Obtaining value for "$@" indirectly in order to properly support shell parameter expansion
    if [[ "$replace" = true ]]; then
        exec chroot --userspec="$userspec" / bash -c "cd ${cwd}; export HOME=${homedir}; exec \"\$@\"" -- "$@"
    else
        chroot --userspec="$userspec" / bash -c "cd ${cwd}; export HOME=${homedir}; exec \"\$@\"" -- "$@"
    fi
}


################################################################


set -o errexit
set -o nounset
set -o pipefail


if [ "$SPARK_MODE" == "master" ]; then
    # Master constants
    EXEC=$(command -v sbin/start-master.sh)
    ARGS=()
    info "** Starting Spark in ${RED}master${RESET} mode **"
else
    # Worker constants
    EXEC=$(command -v sbin/start-worker.sh)
    ARGS=("$SPARK_MASTER_URL")
    info "** Starting Spark in ${RED}worker${RESET} mode **"
fi
if am_i_root; then
    exec_as_user "$SPARK_DAEMON_USER" "$EXEC" "${ARGS[@]-}"
else
    exec "$EXEC" "${ARGS[@]-}"
fi