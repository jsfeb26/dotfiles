# Terminal

[← All tools](README.md)

- [Atuin](#atuin)
- [fzf](#fzf)

## Atuin

Searches every command I've run, across all my synced machines.

**Why:** Finds a long command from months ago by typing any part of it.

**How to use it:**

1. Press `Ctrl + R` or the up arrow
2. Type part of the command
3. Press `Enter` to put it on the command line, then `Enter` again to run it

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Search only this folder, repo, session, or machine | Press `Ctrl + R` again while searching to switch between them |
| See my most used commands | `atuin stats` |
| Sync now | `atuin sync` |

### Setting it up on another machine

Logging in with the same account merges both machines' history. See [the note about syncing](../README.md#atuin-asks-to-sync-history-during-install) before logging in on a server.

[Code](../profiles/.zshrc)

## fzf

Adds a searchable list to the terminal for picking files, folders, and `Tab` completions.

**Why:** Type a few letters of a name instead of the whole path.

**How to use it:**

| To | Do this |
| --- | --- |
| Search what `Tab` can complete | Type a command, such as `cd` or `git checkout`, then press `Tab` |
| Add a file's path to the command | Press `Ctrl + T` |
| Go to a folder | Press `Option + C`. In Ghostty, use the left `Option` key |

In the `Tab` list:

| To | Do this |
| --- | --- |
| Go into the highlighted folder and keep completing | Press `/` |
| Select several | Press `Ctrl + Space` on each one |

[Code](../profiles/.zshrc)
