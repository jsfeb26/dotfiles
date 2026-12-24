# Raycast

[← All tools](README.md)

- [Add to Guide](#add-to-guide)

## Add to Guide

Sends the article, newsletter email, or YouTube video in the current browser tab to a guide in my second brain.

**Why:** No copying and pasting links, text, or transcripts. It reads the page from my logged-in browser, so it also works on Gmail and on paid posts I have access to.

**How to use it:**

1. Open the article, email, or video in the browser. For Gmail, open the email itself, not the inbox
2. Open Raycast and run `Add to Guide`
3. Search for a guide and press `Enter`

This starts a thread in T3 Code that writes the source into the guide. If the source doesn't show up, check the thread, because it may be waiting on a question.

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Add to several guides | Press `Cmd + S` on each one, then `Enter`. The highlighted guide is always included, even if it isn't checked |
| Create a new guide | Type its name and pick `Create new guide` |
| Add to existing guides and a new one | Press `Cmd + S` on each existing guide first. Then type the new guide's name and pick `Create new guide`. It goes to all of them |
| Let the skill choose the guide | Pick a topic folder (folder icon) |
| Switch to another browser window's page | Use the dropdown next to the search bar |
| Copy the prompt without sending it | Press `Cmd + Enter` |

### What gets added

One section per source, with a TL;DR, the full details, and action items when the source has real steps. YouTube sections also link to the matching times in the video. The source link is saved without tracking params.

### If it's already saved

It never analyzes the same source twice.

| Guides you pick | What happens |
| --- | --- |
| Only the guide that has it | Says it's already there and changes nothing |
| Only a guide that doesn't have it | Asks whether to leave, move, or copy it |
| Several, and at least one has it | Copies the same section to the others without asking, unless the saved copies differ. Then it asks which one to copy |
| Several, and none has it | Writes it once, then copies it to the others |

### How it gets YouTube transcripts

It tries these in order.

1. Raycast reads it from the open tab. The message says `with transcript`
2. If that fails, the message says `link only`, and the guide skill downloads it with `yt-dlp`
3. If the download fails, the thread asks me to paste the transcript. For example, the video is private, has no captions, isn't in English, or YouTube blocks the download (a 429 error). For a 429, I can also click `Show transcript` under the video and run `Add to Guide` again

When pasting a transcript, include the timestamps. Without them, the section won't link to times in the video.

### How it works

The extension only captures the page and starts the thread. The `guide` skill in my second brain (`.claude/skills/guide/skill.md`) writes the section, so change the skill to change what guides look like. Running the skill directly in Claude Code with a link gives about the same result, but it can't open emails or paid posts.

[Setup](../README.md#install-add-to-guide-extension) · [Code](../raycast/extensions/add-to-guide)
