# Mac

[← All tools](README.md)

- [Finicky](#finicky)
- [Superwhisper Backup](#superwhisper-backup)

## Finicky

Opens each link in the right browser. Work links go to Chrome, and everything else goes to Dia.

**Why:** Work links open where I'm already logged in, without copying them between browsers.

**How to use it:** Click a link in any app, such as Slack. Links clicked inside a browser stay in that browser.

These open in Chrome:

- Any link with `ambient` in it
- GitHub, Linear, Figma, Loom, Google Docs, and Claude artifacts
- AWS, Statsig, Ashby, CoderPad, MUI, and OpenAI sign-in
- `localhost:3000`
- Any link opened from the Grok Bot app

### Sending another site to Chrome

1. Open `~/dotfiles/profiles/.finicky.js`
2. Copy one of the entries in `handlers` and change its `match` to the new site. [Finicky Kickstart](https://finicky-kickstart.vercel.app/) can write it for me
3. Save, then click a link to that site in another app to test it. If it opens in the wrong browser, restart Finicky

[Setup](../README.md#finicky-browser-redirect) · [Code](../profiles/.finicky.js)

## Superwhisper Backup

Copies new Superwhisper recordings to Dropbox every Sunday at 9 AM, both audio and transcripts.

**Why:** Superwhisper deletes dictations after 6 months to save space. This keeps a copy of all of them.

**How to use it:** Nothing to do. They show up in `Dropbox/Superwhisper Recordings`, in a folder for each month.

Once or twice a year, right-click `Superwhisper Recordings` in Finder and make it online-only. New copies stay on my Mac until I do.

**Other ways to use it:**

| To | Do this |
| --- | --- |
| Check that it's working | `tail ~/Library/Logs/superwhisper-backup.log` |
| See what would be copied | `superwhisper-dropbox-backup --dry-run` |
| Back up now | `superwhisper-dropbox-backup --force` |
| Find out when a recording was made | `date -r 1738515937`, using its folder name |

### When it runs

If my Mac is asleep on Sunday at 9 AM, it runs when the Mac wakes up. If it's shut down, it runs the next time I log in. A missed week isn't lost, because each run copies everything that isn't in Dropbox yet.

### What it won't do

- It never deletes or overwrites anything in Dropbox. If I reprocess a recording after it's copied, Dropbox keeps the first version
- It skips recordings from the last 10 minutes, since they may still be processing. The next run gets them
- It doesn't delete anything from Superwhisper. The `Keep recordings for` setting does that, and it never deletes meetings

### When it fails

It shows a notification and writes the reason to the log. It tries again at the next login or the next Sunday.

If the log says it can't read a folder, go to System Settings -> Privacy & Security -> Files & Folders and allow it for Superwhisper Backup.

### How it works

macOS starts a small app, `~/Applications/Superwhisper Backup.app`, which runs the script. The app is only there because macOS blocks background scripts from the Documents folder. Changes to `backup.zsh` work right away. After changing the schedule in `install.sh`, run it again.

[Setup](../README.md#superwhisper-backup) · [Code](../scripts/superwhisper-backup)
