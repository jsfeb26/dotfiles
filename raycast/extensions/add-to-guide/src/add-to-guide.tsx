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
import { useEffect, useRef, useState } from "react";
import { type Guide, listGuides } from "./guides";
import { buildPrompt, hasTranscript, isYouTubeVideo, type Page, promptText, type Target, targetLabel } from "./prompt";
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

type Mode = "send" | "copy";

/** Captures the tab, then starts the thread or copies the prompt. Returns false if it failed. */
async function run(tab: Tab | undefined, target: Target, mode: Mode): Promise<boolean> {
  if (!tab) {
    await showToast({ style: Toast.Style.Failure, title: "No browser page yet", message: "Try again in a second" });
    return false;
  }
  const label = targetLabel(target);
  const toast = await showToast({ style: Toast.Style.Animated, title: "Capturing page" });
  try {
    const page = await capturePage(tab);
    const prompt = buildPrompt(target, page);
    const transcriptNote = !isYouTubeVideo(tab.url)
      ? ""
      : hasTranscript(page.markdown)
        ? " (with transcript)"
        : " (link only, no transcript in browser)";
    if (mode === "copy") {
      await Clipboard.copy(promptText(prompt));
    } else {
      toast.title = "Starting T3 thread";
      await startThread(`Add to ${label || "guide"}: ${tab.title ?? tab.url}`, prompt);
    }
    await showHUD((mode === "copy" ? "Copied guide prompt" : label ? `Sent to T3: ${label}` : "Sent to T3") + transcriptNote, {
      clearRootSearch: true,
      popToRootType: PopToRootType.Immediate,
    });
    return true;
  } catch (error) {
    toast.style = Toast.Style.Failure;
    toast.title = mode === "copy" ? "Couldn't copy prompt" : "Couldn't add to guide";
    toast.message = error instanceof Error ? error.message : String(error);
    return false;
  }
}

/** Runs one capture at a time and shows the loading bar while it's going. */
function useRun(getTab: () => Tab | undefined) {
  const [isRunning, setIsRunning] = useState(false);
  const isBusy = useRef(false);

  async function start(target: Target, mode: Mode) {
    if (isBusy.current) return;
    isBusy.current = true;
    setIsRunning(true);
    const succeeded = await run(getTab(), target, mode);
    if (succeeded) return;
    isBusy.current = false;
    setIsRunning(false);
  }

  const sendActions = (target: Target) => (
    <ActionPanel>
      <Action title="Add to Guide" icon={Icon.Plus} onAction={() => start(target, "send")} />
      <Action title="Copy Prompt Only" icon={Icon.Clipboard} onAction={() => start(target, "copy")} />
    </ActionPanel>
  );

  return { isRunning, sendActions };
}

function isNewName(name: string, existing: { name: string }[]): boolean {
  return name !== "" && !existing.some((item) => item.name.toLowerCase() === name.toLowerCase());
}

function TopicList({ guide, getTab }: { guide: Guide; getTab: () => Tab | undefined }) {
  const [searchText, setSearchText] = useState("");
  const { isRunning, sendActions } = useRun(getTab);
  const newTopic = searchText.trim();

  return (
    <List
      isLoading={isRunning}
      filtering
      onSearchTextChange={setSearchText}
      navigationTitle={guide.name}
      searchBarPlaceholder={`Which topic in ${guide.name}?`}
    >
      <List.Item
        key="any-topic"
        title="Let the Skill Choose"
        subtitle="Asks if it isn't sure"
        icon={Icon.Wand}
        actions={sendActions({ guide: guide.name })}
      />
      {guide.topics.map((topic) => (
        <List.Item
          key={topic.name}
          title={topic.name}
          subtitle={topic.scope}
          icon={Icon.Tag}
          actions={sendActions({ guide: guide.name, topic: topic.name })}
        />
      ))}
      {isNewName(newTopic, guide.topics) && (
        <List.Item
          key="new-topic"
          title={newTopic}
          subtitle="Create new topic"
          icon={Icon.PlusCircle}
          actions={sendActions({ guide: guide.name, topic: newTopic, isNewTopic: true })}
        />
      )}
    </List>
  );
}

export default function Command() {
  const [guides, setGuides] = useState<Guide[]>([]);
  const [tabs, setTabs] = useState<Tab[]>([]);
  const [tabId, setTabId] = useState<string>();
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

  // The topic list keeps the props it was opened with, so it reads the tab from here in case it loads later.
  const tabRef = useRef<Tab>(undefined);
  tabRef.current = tabs.find((t) => String(t.id) === tabId);
  const getTab = () => tabRef.current;

  const { isRunning, sendActions } = useRun(getTab);
  const newGuide = searchText.trim();

  return (
    <List
      isLoading={isLoading || isRunning}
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
      <List.Item
        key="any-guide"
        title="Let the Skill Choose"
        subtitle="Asks if it isn't sure, then you pick the topic"
        icon={Icon.Wand}
        actions={sendActions({})}
      />
      {guides.map((guide) => (
        <List.Item
          key={guide.name}
          title={guide.name}
          icon={Icon.Folder}
          actions={
            <ActionPanel>
              <Action.Push
                title="Choose Topic"
                icon={Icon.Tag}
                target={<TopicList guide={guide} getTab={getTab} />}
              />
            </ActionPanel>
          }
        />
      ))}
      {isNewName(newGuide, guides) && (
        <List.Item
          key="new-guide"
          title={newGuide}
          subtitle="Create new guide"
          icon={Icon.PlusCircle}
          actions={sendActions({ guide: newGuide, isNewGuide: true })}
        />
      )}
    </List>
  );
}
