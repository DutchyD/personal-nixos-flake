cores=4
while (($# > 0)); do
  case $1 in
    --cores)
      cores=${2:?--cores needs a number}
      shift 2
      ;;
    *)
      echo "usage: update-system [--cores N]" >&2
      exit 2
      ;;
  esac
done

fail() {
  echo "update-system: $1" >&2
  exit 1
}

in_fork() { git -C "$FORK_PATH" "$@"; }

rebasing() {
  [[ -d $(in_fork rev-parse --path-format=absolute --git-path rebase-merge) ]]
}

[[ -d $FORK_PATH/.git ]] || fail "there is no checkout of the Umbriel fork at $FORK_PATH"
! rebasing || fail "a rebase is already in progress in $FORK_PATH; finish or abort it first"
[[ $(in_fork branch --show-current) == hearth ]] || fail "$FORK_PATH is not on the branch hearth"
[[ -z $(in_fork status --porcelain) ]] || fail "$FORK_PATH has uncommitted changes"

pushed=$(in_fork rev-parse refs/remotes/origin/hearth)
remote=$(in_fork ls-remote origin refs/heads/hearth | cut -f1)
[[ $remote == "$pushed" ]] || fail "the branch hearth on GitHub has changes that $FORK_PATH does not have; fetch and merge them first"

former=$(in_fork rev-parse hearth)
backup=$(mktemp)
cp "$FLAKE_PATH/flake.lock" "$backup"

restore() {
  status=$?
  trap - EXIT
  if ((status != 0)); then
    if rebasing; then
      in_fork rebase --abort
    fi
    if [[ $(in_fork rev-parse refs/remotes/origin/hearth) == "$pushed" ]]; then
      in_fork reset --quiet --hard "$former"
      cat "$backup" >"$FLAKE_PATH/flake.lock"
      echo "update-system: nothing was changed; the flake and the fork are as they were" >&2
    fi
  fi
  rm -f "$backup"
  exit "$status"
}
trap restore EXIT
trap 'exit 130' INT TERM

echo "Moving the tiling patch onto the latest Umbriel"
in_fork fetch --quiet upstream main
if ! in_fork rebase upstream/main; then
  rebasing || fail "the rebase could not start"
  while rebasing; do
    conflicts=$(in_fork diff --name-only --diff-filter=U)
    if [[ -n $conflicts ]]; then
      echo "$conflicts" >&2
      fail "the tiling patch conflicts with the latest Umbriel in the files above; run 'git rebase upstream/main' in $FORK_PATH, resolve them, then run update-system again"
    fi
    if ! GIT_EDITOR=true in_fork rebase --continue && [[ -z $(in_fork diff --name-only --diff-filter=U) ]]; then
      fail "the rebase could not continue"
    fi
  done
fi

echo "Updating the flake inputs"
nix flake update --flake "$FLAKE_PATH"

echo "Building the system on $cores threads"
nh os build "$FLAKE_PATH" -- --max-jobs 1 --cores "$cores" \
  --override-input umbriel "git+file://$FORK_PATH?ref=refs/heads/hearth"

if [[ $(in_fork rev-parse hearth) != "$pushed" ]]; then
  echo "Pushing the updated fork"
  in_fork push --quiet --force-with-lease="hearth:$pushed" origin hearth
fi
nix flake update umbriel --flake "$FLAKE_PATH"

echo "Done. Run 'nh os switch' to activate the update."
