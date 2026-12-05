// Keeps bin/chrome-tabs (the native messaging host) up to date with the open
// tabs, and does what it asks: activate a tab, or open a url. The open port
// also keeps this service worker alive.

let port = null;
let pending = null;

async function sendTabs() {
  if (!port) return;
  const tabs = await chrome.tabs.query({});
  port.postMessage({
    tabs: tabs.map(({ id, title, url, favIconUrl, active, lastAccessed }) => ({ id, title, url, favIconUrl, active, lastAccessed })),
  });
}

// A page load fires a handful of events; one list after they settle is enough.
function tabsChanged() {
  clearTimeout(pending);
  pending = setTimeout(sendTabs, 150);
}

async function open(url, windowTitle) {
  // The host knows Hyprland's windows, not Chrome's, so it names the window by
  // the title of its active tab. No title means a window of its own.
  const active = await chrome.tabs.query({ active: true });
  const inWindow = active.find((tab) => tab.title === windowTitle);
  if (inWindow) {
    await chrome.tabs.create({ windowId: inWindow.windowId, url });
  } else {
    await chrome.windows.create({ url });
  }
}

function onMessage(message) {
  if (message.focus !== undefined) {
    chrome.tabs.update(message.focus, { active: true });
  } else if (message.open !== undefined) {
    open(message.open, message.window);
  }
}

function connect() {
  port = chrome.runtime.connectNative("se.hector.chrome_tabs");
  port.onMessage.addListener(onMessage);
  port.onDisconnect.addListener(() => {
    void chrome.runtime.lastError;
    port = null;
    setTimeout(connect, 5000);
  });
  sendTabs();
}

for (const event of [
  chrome.tabs.onCreated,
  chrome.tabs.onUpdated,
  chrome.tabs.onRemoved,
  chrome.tabs.onActivated,
  chrome.tabs.onAttached,
  chrome.tabs.onDetached,
  chrome.tabs.onReplaced,
]) {
  event.addListener(tabsChanged);
}

connect();
