# Claude Code

[← All tools](README.md)

- [cc](#cc)
- [ccbrain](#ccbrain)
- [ccdotfiles](#ccdotfiles)
- [popus](#popus)
- [Other Launchers](#other-launchers)

## cc

Starts Claude Code in the current folder, without permission prompts and with my clear, concise writing rules.

**Why:** Gets short, direct answers without repeating those rules in every session.

**How to use it:** Run `cc`. Claude Code options work too, such as `cc "fix the failing test"` or `cc --continue`.

### Reply shortcuts

The rules include four shortcuts. Send one as the whole message.

| Send | Claude will |
| --- | --- |
| `scr` | Repeat its reply, simpler and shorter |
| `eli` | Explain it in simple language, like I'm 18 |
| `foc` | Cut it down to the one thing that matters most |
| `ref` | Rewrite it with codes to reply to, such as `D1` for decisions and `R1` for risks |

They only work in `cc` sessions. To change the shortcuts or the rules, edit `claude/clear_concise_system_prompt.md`.

### No permission prompts

Claude edits files and runs commands without asking. The [Damage Control](../README.md#install-claude-code-damage-control) hooks still block dangerous commands. For a session with the normal permission checks, run `claude`.

[Code](../profiles/.zshrc)

## ccbrain

Starts Claude Code in my second brain, without permission prompts.

**Why:** Opens the vault's skills, such as `/guide`, from any folder.

**How to use it:** Run `ccbrain`, or `ccbrain "question"` to start with a prompt. The terminal stays in the vault folder afterward.

[Code](../profiles/.zshrc)

## ccdotfiles

Starts Claude Code in `~/dotfiles`, without permission prompts.

**Why:** Changes this setup, or adds to these docs, from any folder.

**How to use it:** Run `ccdotfiles`, or `ccdotfiles "add an alias for ..."` to start with a prompt. The terminal stays in `~/dotfiles` afterward.

[Code](../profiles/.zshrc)

## popus

Starts Claude Code on Opus with the clipboard as the first message, followed by my question.

**Why:** Asks about an error, log, or snippet without pasting it in first.

**How to use it:**

1. Copy the text
2. Run `popus "why does this fail?"`. Keep the quotes around the question

This one keeps the normal permission checks.

[Code](../profiles/.zshrc)

## Other Launchers

Other ways to start Claude Code in the current folder. None of them use the writing rules from [cc](#cc).

| Type | Model | Permission checks |
| --- | --- | --- |
| `opus` | Opus | Normal |
| `dopus` | Opus | Skipped |
| `ccdanger` | Default | Skipped |

[Code](../profiles/.zshrc)
