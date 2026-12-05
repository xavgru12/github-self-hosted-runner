#!/bin/bash

SCRIPT_DIRECTORY="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
source "$SCRIPT_DIRECTORY/define"

CURRENT_UPSTREAM_BRANCH=$(git rev-parse --abbrev-ref @{u} | cut -d/ -f2-)

"$CURRENT_DIRECTORY/trigger-job.sh" $CURRENT_UPSTREAM_BRANCH
"$CURRENT_DIRECTORY/start-runner.sh"

