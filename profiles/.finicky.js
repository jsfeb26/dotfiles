module.exports = {
  defaultBrowser: "dia",
  handlers: [
    {
      // Any link opened from the Grok Bot app (connector OAuth flows redirect through other domains)
      match: ({ opener }) => opener && opener.bundleId === "com.anysphere.sand",
      browser: "Google Chrome",
    },
    {
      // All GitHub links
      match: /^https:\/\/github\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Local development server
      match: /^http:\/\/localhost:3000\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Any URL containing "ambient"
      match: /ambient/i,
      browser: "Google Chrome",
    },
    {
      // PagerDuty links
      match: /^https:\/\/ambientai\.pagerduty\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // All Figma links
      match: /^https:\/\/www\.figma\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // All Ambient Atlassian links (Jira, Confluence, etc.)
      match: /^https:\/\/ambient-ai\.atlassian\.net\/.*$/,
      browser: "Google Chrome",
    },
    {
      // All MUI links
      match: /^https:\/\/mui\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // All Loom links
      match: /^https:\/\/www\.loom\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Ambient Sentry Links
      match: /^https:\/\/ambientai\.sentry\.io\/.*$/,
      browser: "Google Chrome",
    },
    {
      // All AWS Console links
      match: /^https:\/\/.*\.console\.aws\.amazon\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // AWS Apps (SSO, WorkDocs, etc.)
      match: /^https:\/\/.*\.awsapps\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Google Docs
      match: /^https:\/\/docs\.google\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // OpenAI auth
      match: /^https:\/\/auth\.openai\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Linear
      match: /^https:\/\/linear\.app\/.*$/,
      browser: "Google Chrome",
    },
    {
      // CoderPad
      match: /^https:\/\/app\.coderpad\.io\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Ashby
      match: /^https:\/\/app\.ashbyhq\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Statsig
      match: /^https:\/\/console\.statsig\.com\/.*$/,
      browser: "Google Chrome",
    },
    {
      // Claude artifacts
      match: /^https:\/\/claude\.ai\/(code\/)?artifact\/.*$/,
      browser: "Google Chrome",
    },
  ],
};
