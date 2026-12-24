import {
  Action,
  ActionPanel,
  BrowserExtension,
  Clipboard,
  Icon,
  List,
  PopToRootType,
  showHUD,
  showToast,
  Toast,
} from "@raycast/api";
import { useEffect, useState } from "react";
import { type Guide, listGuides } from "./guides";
import { buildPrompt, hasTranscript, isYouTubeVideo, type Page } from "./prompt";
import { startThread } from "./t3";
import { cleanUrl } from "./url";

type Tab = BrowserExtension.Tab;

/** Every window has its own active tab. Puts the focused window's tab first. */
async function getActiveTabs(): Promise<Tab[]> {
  const tabs = (await BrowserExtension.getTabs()).filter((tab) => tab.active && /^https?:/.test(tab.url));
  if (tabs.length < 2) return tabs;
  const focusedTitle = (await BrowserExtension.getContent({ cssSelector: "title", format: "text" })).trim();
  return tabs.sort((a, b) => Number(b.title?.trim() === focusedTitle) - Number(a.title?.trim() === focusedTitle));
}

async function capturePage(tab: Tab): Promise<Page> {
  const page: Page = { url: cleanUrl(tab.url), title: tab.title ?? "", markdown: "", text: "" };
  if (isYouTubeVideo(tab.url)) {
    try {
      page.markdown = await BrowserExtension.getContent({ tabId: tab.id, format: "markdown" });
      page.channel = (
        await BrowserExtension.getContent({
          tabId: tab.id,
          cssSelector: "ytd-watch-metadata ytd-channel-name",
          format: "text",
        })
      ).trim();
    } catch (error) {
      console.error("Couldn't read the YouTube page, sending what was captured", error);
    }
    return page;
  }
  page.markdown = await BrowserExtension.getContent({ tabId: tab.id, format: "markdown" });
  page.text = await BrowserExtension.getContent({ tabId: tab.id, format: "text" });
  if (!page.markdown.trim() && !page.text.trim()) throw new Error("The page returned no content");
  return page;
}

export default function Command() {
  const [guides, setGuides] = useState<Guide[]>([]);
  const [tabs, setTabs] = useState<Tab[]>([]);
  const [tabId, setTabId] = useState<string>();
  const [checked, setChecked] = useState<string[]>([]);
  const [searchText, setSearchText] = useState("");
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    (async () => {
      try {
        setGuides(listGuides());
        const activeTabs = await getActiveTabs();
        if (activeTabs.length === 0) throw new Error("No open web page found in the browser");
        setTabs(activeTabs);
        setTabId(String(activeTabs[0].id));
      } catch (error) {
        await showToast({ style: Toast.Style.Failure, title: "Couldn't load", message: String(error) });
      } finally {
        setIsLoading(false);
      }
    })();
  }, []);

  const tab = tabs.find((t) => String(t.id) === tabId);
  const newGuideName = searchText.trim();
  const canCreate = newGuideName !== "" && !guides.some((g) => g.name.toLowerCase() === newGuideName.toLowerCase());

  async function run(guideId: string, mode: "send" | "copy") {
    if (!tab || isLoading) return;
    const targets = [...new Set([...checked, guideId])];
    setIsLoading(true);
    const toast = await showToast({ style: Toast.Style.Animated, title: "Capturing page" });
    try {
      const page = await capturePage(tab);
      const prompt = buildPrompt(
        targets.map((id) => (guides.some((g) => g.id === id) ? id : `${id} (new guide, create it)`)),
        page,
      );
      const transcriptNote = !isYouTubeVideo(tab.url)
        ? ""
        : hasTranscript(page.markdown)
          ? " (with transcript)"
          : " (link only, no transcript in browser)";
      if (mode === "copy") {
        await Clipboard.copy(prompt);
      } else {
        toast.title = "Starting T3 thread";
        await startThread(`Add to ${targets.join(", ")}: ${tab.title ?? tab.url}`, prompt);
      }
      await showHUD((mode === "copy" ? "Copied guide prompt" : `Sent to T3: ${targets.join(", ")}`) + transcriptNote, {
        clearRootSearch: true,
        popToRootType: PopToRootType.Immediate,
      });
    } catch (error) {
      toast.style = Toast.Style.Failure;
      toast.title = mode === "copy" ? "Couldn't copy prompt" : "Couldn't add to guide";
      toast.message = error instanceof Error ? error.message : String(error);
      setIsLoading(false);
    }
  }

  function toggle(guideId: string) {
    setChecked((ids) => (ids.includes(guideId) ? ids.filter((id) => id !== guideId) : [...ids, guideId]));
  }

  const sendActions = (guideId: string) => (
    <>
      <Action title="Add to Guide" icon={Icon.Plus} onAction={() => run(guideId, "send")} />
      <Action title="Copy Prompt Only" icon={Icon.Clipboard} onAction={() => run(guideId, "copy")} />
    </>
  );

  return (
    <List
      isLoading={isLoading}
      filtering
      onSearchTextChange={setSearchText}
      searchBarPlaceholder="Which guide?"
      searchBarAccessory={
        tabs.length > 0 ? (
          <List.Dropdown tooltip="Page to add" value={tabId} onChange={setTabId}>
            {tabs.map((t) => (
              <List.Dropdown.Item key={t.id} value={String(t.id)} title={t.title || t.url} />
            ))}
          </List.Dropdown>
        ) : undefined
      }
    >
      {guides.map((guide) => (
        <List.Item
          key={guide.id}
          title={guide.name}
          subtitle={guide.isTopicFolder ? "Topic folder: the skill picks the guide" : guide.folder}
          keywords={guide.folder?.split(/[/ ]/)}
          icon={checked.includes(guide.id) ? Icon.CheckCircle : guide.isTopicFolder ? Icon.Folder : Icon.Document}
          actions={
            <ActionPanel>
              {sendActions(guide.id)}
              <Action
                title={checked.includes(guide.id) ? "Deselect Guide" : "Select Multiple Guides"}
                icon={Icon.CheckCircle}
                shortcut={{ modifiers: ["cmd"], key: "s" }}
                onAction={() => toggle(guide.id)}
              />
            </ActionPanel>
          }
        />
      ))}
      {canCreate && (
        <List.Item
          key="new-guide"
          title={newGuideName}
          subtitle="Create new guide"
          icon={Icon.PlusCircle}
          actions={<ActionPanel>{sendActions(newGuideName)}</ActionPanel>}
        />
      )}
    </List>
  );
}
