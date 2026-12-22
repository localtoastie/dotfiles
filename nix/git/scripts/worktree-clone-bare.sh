#!/usr/bin/env bash

# https://morgan.cugerone.com/blog/workarounds-to-git-worktree-using-bare-repository-and-cannot-fetch-remote-branches/

set -e

# Examples of call:
# $0 git@github.com:name/repo.git
# => Clones to a /repo directory
#
# $0 git@github.com:name/repo.git my-repo
# => Clones to a /my-repo directory

url=$1
basename=${url##*/}
name=${2:-${basename%.*}}

mkdir $name
cd "$name"

# Moves all the administrative git files (a.k.a $GIT_DIR) under .bare directory.
#
# Plan is to create worktrees as siblings of this directory.
# Example targeted structure:
# .bare
# main
# new-awesome-feature
# hotfix-bug-12
# ...
git clone --bare "$url" .bare
echo "gitdir: ./.bare" > .git

# Explicitly sets the remote origin fetch so we can fetch remote branches
git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"

# Gets all branches from origin
git fetch origin

# Keep reflogs (bare repos turn them off by default)
git config core.logAllRefUpdates true

# Remove the untracked local branches that --bare created, except the default branch
default=$(git symbolic-ref --short HEAD)
git for-each-ref --format='%(refname:short)' refs/heads \
  | grep -vx "$default" \
  | xargs -r -n1 git branch -D

# Track the default branch and check it out as a worktree
git branch --set-upstream-to="origin/$default" "$default"
git worktree add "$default" "$default"

