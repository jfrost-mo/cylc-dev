#!/usr/bin/env bash
set -euo pipefail

update() {
	main_branch="$(basename "$(git -C "${1}" symbolic-ref refs/remotes/upstream/HEAD)")"
    git -C "${1}" fetch --all --prune
    git -C "${1}" switch --quiet "${main_branch}"
    local_commit="$(git -C "${1}" rev-parse --verify HEAD)"
    if [[ "${local_commit}" != "$(git -C "${1}" rev-parse --verify upstream/HEAD)" ]]
    then
        git -C "${1}" reset --hard upstream/HEAD
        git -C "${1}" push origin
    fi
}

for repo in */; do
    # Ignore non git repositories.
    if ! [ -d "${repo}/.git" ] ; then
        continue
    fi
    echo "Updating ${repo}"
    update "${repo}" &
done
wait
