# Mac

[← All tools](README.md)

- [Finicky](#finicky)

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
