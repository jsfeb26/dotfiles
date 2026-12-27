# Worktrees

[← All tools](README.md)

A worktree is a second folder for the same repo with a different branch checked out. These commands create them next to the repo, named `<repo>-<branch>`. For example, `wtree feat/login` in `product` creates `product-feat-login`.

- [wtree](#wtree)
- [wtpr](#wtpr)
- [wtdel](#wtdel)
- [wtmerge](#wtmerge)
- [git rwt](#git-rwt)

## wtree

Creates a worktree for a branch, sets it up, and moves me into it.

**Why:** Works on several branches at once without stashing. It also copies `.env` and installs dependencies, so the worktree is ready to run.

**How to use it:**

1. Go to the main repo folder, not another worktree. Otherwise the new folder is named after that worktree
2. Run `wtree <branch>`

If the branch exists locally or on GitHub, it uses it. If not, it creates the branch from the latest `origin/main`.

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Create several worktrees | `wtree branch-1 branch-2` |
| Start the dev server on port 3001 too | `wtree -r <branch>` |
| Skip copying `.env` and installing dependencies | `wtree -n <branch>` |
| Install with npm instead of pnpm | `wtree --pm npm <branch>` |

[Code](../scripts/wtree.zsh)

## wtpr

Does the same thing as [wtree](#wtree), with the same options. The name is a reminder that it works for reviewing PRs.

**Why:** Runs someone's PR without touching my own work.

**How to use it:** Run `wtpr <PR branch>` from the main repo folder.

[Code](../scripts/wtpr.zsh)

## wtdel

Deletes a worktree, and its branch if I want, then moves me back to the main repo.

**Why:** Removes the folder and the branch in one step.

**How to use it:**

1. Commit or copy anything worth keeping. **Uncommitted changes are deleted without a warning**
2. Run `wtdel` inside the worktree
3. Pick `Delete worktree only` or `Delete worktree + branch`. To back out, pick `Cancel` or press `Esc`

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Delete a worktree from anywhere in the repo | `wtdel <branch>` |
| Pick several to delete | `wtdel -a`, then `Space` to select and `Enter` to confirm |

[Code](../scripts/wtdel.zsh)

## wtmerge

Merges one worktree's branch into the current branch, then deletes **every** worktree `wtree` made for the repo, along with their branches.

**Why:** Finishes up after trying the same task in several worktrees, where I keep one and throw away the rest.

**How to use it:**

1. Go to the main repo folder and switch to `main`
2. Run `wtmerge <branch-to-keep> "commit message"`
3. Check the list of worktrees it will delete, then pick `Yes`

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Delete every worktree and branch without merging | `wtmerge` |

### What gets lost

In the worktree I'm keeping, it commits everything for me before merging, including new files. The other worktrees are deleted even if they have uncommitted changes or unmerged commits. The list marks the ones with uncommitted changes, but not the ones with unmerged commits.

If the merge has conflicts, it stops before deleting anything.

[Code](../scripts/wtmerge.zsh)

## git rwt

Deletes every worktree Cursor created for the repo, then lists the ones left.

**Why:** Cursor's agents leave worktrees behind in `~/.cursor/worktrees`.

**How to use it:** Run `git rwt`. It doesn't ask first, and uncommitted changes in those worktrees are deleted.

[Code](../profiles/.gitconfig)
