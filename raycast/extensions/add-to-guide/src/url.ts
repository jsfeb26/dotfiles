// prettier-ignore
const TRACKING_PARAMS = new Set([
  "_ga", "_gl", "_hsenc", "_hsmi", "__hssc", "__hstc", "__s", "_bhlid", "bhlid", "ck_subscriber_id", "cmpid", "dclid",
  "dm_i", "epik", "fbclid", "gad_campaignid", "gad_source", "gbraid", "gclid", "gclsrc", "igsh", "igshid", "li_fat_id",
  "mc_cid", "mc_eid", "mkt_tok", "msclkid", "ref", "ref_src", "ref_url", "referrer", "s_cid", "srsltid", "ttclid",
  "twclid", "vero_conv", "vero_id", "wbraid", "yclid",
]);
const TRACKING_PREFIXES = ["utm_", "mtm_", "pk_", "hsa_"];

function isTracking(param: string): boolean {
  return TRACKING_PARAMS.has(param) || TRACKING_PREFIXES.some((prefix) => param.startsWith(prefix));
}

/** Pages whose path (or hash, for Gmail) already identifies them, so every query param can go. */
function needsNoQuery({ hostname, pathname, hash }: URL): boolean {
  const host = hostname.replace(/^www\./, "");
  if (host === "mail.google.com") return hash.includes("/");
  if (host === "youtu.be") return true;
  if (host === "youtube.com") return /^\/(shorts|live)\//.test(pathname);
  // Substack and beehiiv posts, including those on custom domains.
  return /^\/p\/[^/]+\/?$/.test(pathname);
}

/** Removes tracking from a link. Unknown params stay, because some sites need them to find the page (e.g. ?id=123). */
export function cleanUrl(rawUrl: string): string {
  const url = new URL(rawUrl);
  const isYouTubeWatch = /(^|\.)youtube\.com$/.test(url.hostname) && url.pathname === "/watch";
  // Filter the raw string so the encoding of the remaining params doesn't change.
  const kept = url.search
    .slice(1)
    .split("&")
    .filter((pair) => {
      const name = pair.split("=")[0].toLowerCase();
      if (name === "" || needsNoQuery(url)) return false;
      return isYouTubeWatch ? name === "v" : !isTracking(name);
    });
  url.search = kept.join("&");
  url.hash = url.hash.replace(/:~:.*$/, ""); // Highlighted-text links
  return url.href.replace(/#$/, "");
}
