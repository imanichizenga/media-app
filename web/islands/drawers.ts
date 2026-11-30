/**
 * Drawers over the page (components/drawer.tsx): the bell's notices (ADR-0051), and the publisher's pages opened from
 * the reader's own page. The page under a drawer stays where it was.
 *
 * Notices are text, put in by textContent. A page in a drawer is this site's own document, fetched and parsed inert by
 * the navigation island (islands/navigate.ts, under its Trusted Types policy); only its article is moved in.
 */
type Tools = { ask: (url: URL) => Promise<{ url: URL; html: Document }> };
type Notice = {
  id: string;
  kind: "live" | "breaking" | "story" | "notice";
  title: string;
  body: string;
  url: string;
  image: string;
  created_at: string;
};

const SEEN = "bell-seen";
let tools: Tools;
let notices: Notice[] = [];
let fetched = 0;
const $ = <E extends HTMLElement = HTMLElement>(s: string, root: ParentNode = document) =>
  root.querySelector<E>(s);
const drawer = (name: string) => $<HTMLDialogElement>(`dialog[data-drawer-for="${name}"]`);
const locale = () => (document.documentElement.lang === "en" ? "en" : "sw");
const seen = () => {
  try {
    return localStorage.getItem(SEEN) ?? "";
  } catch {
    return "";
  }
};

function ago(iso: string): string {
  const seconds = Math.round((Date.parse(iso) - Date.now()) / 1000);
  const say = new Intl.RelativeTimeFormat(locale(), { numeric: "auto", style: "short" });
  const steps: [Intl.RelativeTimeFormatUnit, number][] = [
    ["second", 60],
    ["minute", 60],
    ["hour", 24],
    ["day", 7],
  ];
  let value = seconds;
  for (const [unit, size] of steps) {
    if (Math.abs(value) < size) return say.format(value, unit);
    value = Math.round(value / size);
  }
  return say.format(value, "week");
}

function dot() {
  const newest = notices[0]?.created_at ?? "";
  const fresh = Boolean(newest) && newest > seen();
  for (const d of document.querySelectorAll<HTMLElement>("[data-bell-dot]")) d.hidden = !fresh;
  for (const b of document.querySelectorAll<HTMLElement>('[data-open-drawer="bell"]')) {
    const base = b.title;
    b.setAttribute("aria-label", fresh ? `${base}: ${b.dataset.sayNew ?? ""}` : base);
  }
}

async function refresh(force = false) {
  if (!force && Date.now() - fetched < 60_000) return dot();
  fetched = Date.now();
  try {
    const res = await fetch(`/api/notices?locale=${locale()}`);
    if (res.ok) notices = ((await res.json()) as { results: Notice[] }).results ?? [];
  } catch {
    // Offline: the dot stays as it was.
  }
  dot();
}

function paintList() {
  const box = $("[data-bell]");
  const list = $("[data-bell-list]", box ?? document);
  const template = $<HTMLTemplateElement>("template[data-bell-row]", box ?? document);
  const row = template?.content.firstElementChild;
  if (!box || !list || !template || !row) return;
  const before = seen();
  list.replaceChildren(
    ...notices.map((n) => {
      const li = row.cloneNode(true) as HTMLElement;
      const link = $<HTMLAnchorElement>("[data-href]", li);
      if (link && n.url.startsWith("/") && !n.url.startsWith("//")) link.href = n.url;
      else link?.removeAttribute("href");
      const kind = $("[data-kind]", li);
      if (kind) {
        kind.dataset.k = n.kind;
        const key = `say${n.kind.charAt(0).toUpperCase()}${n.kind.slice(1)}`;
        kind.textContent = template.dataset[key] ?? "";
      }
      const when = $<HTMLTimeElement>("[data-when]", li);
      if (when) {
        when.dateTime = n.created_at;
        when.textContent = ago(n.created_at);
      }
      const title = $("[data-title]", li);
      if (title) title.textContent = n.title;
      const body = $("[data-body]", li);
      if (body && n.body && n.body !== n.title) body.textContent = n.body;
      const unread = $("[data-unread]", li);
      if (unread) unread.hidden = n.created_at <= before;
      const image = $<HTMLImageElement>("[data-image]", li);
      if (image && /^(https:\/\/|\/)/.test(n.image)) {
        image.src = n.image;
        image.hidden = false;
      }
      return li;
    }),
  );
  const empty = $("[data-bell-empty]", box);
  if (empty) empty.hidden = notices.length > 0;
}

async function openBell() {
  const d = drawer("bell");
  if (!d) return;
  paintList();
  if (!d.open) d.showModal();
  await refresh(true);
  paintList();
  try {
    if (notices[0]) localStorage.setItem(SEEN, notices[0].created_at);
  } catch {}
  dot();
}

async function openPage(link: HTMLAnchorElement) {
  const d = drawer("page");
  const body = d && $("[data-drawer-body]", d);
  if (!d || !body) return void location.assign(link.href);
  const title = $("[data-drawer-title]", d);
  if (title) title.textContent = link.dataset.drawerTitle || link.textContent?.trim() || "";
  const full = $<HTMLAnchorElement>("[data-drawer-full]", d);
  if (full) full.href = link.href;
  body.replaceChildren();
  body.setAttribute("aria-busy", "true");
  if (!d.open) d.showModal();
  try {
    const { html } = await tools.ask(new URL(link.href));
    const article = html.querySelector("article[data-page]") ?? html.querySelector("main");
    if (!article) throw new Error("no article");
    for (const s of article.querySelectorAll("script")) s.remove();
    article.querySelector("h1")?.remove(); // the drawer's own title says it
    body.replaceChildren(document.importNode(article, true));
  } catch {
    location.assign(link.href);
  } finally {
    body.removeAttribute("aria-busy");
  }
}

export function start(given: Tools) {
  tools = given;
  document.addEventListener("click", (e) => {
    const target = e.target as HTMLElement;
    if (target.closest('[data-open-drawer="bell"]')) return void openBell();
    const open = target.closest<HTMLDialogElement>("dialog.drawer[open]");
    if (!open) return;
    // Closing: the cross, the dimmed page beside it, or a link inside that goes somewhere else.
    if (
      target.closest("[data-drawer-close]") ||
      target === open ||
      target.closest("a[href]:not([data-drawer-full])")
    )
      open.close();
  });
  // Before the navigation island sees the click (capture): this link opens a drawer, not the page.
  document.addEventListener(
    "click",
    (e) => {
      const link = (e.target as HTMLElement).closest<HTMLAnchorElement>("a[data-drawer-link]");
      if (!link || e.metaKey || e.ctrlKey || e.shiftKey || e.button !== 0) return;
      e.preventDefault();
      e.stopImmediatePropagation();
      void openPage(link);
    },
    true,
  );
  setInterval(() => void refresh(), 120_000);
}

export function arrive() {
  void refresh();
}
