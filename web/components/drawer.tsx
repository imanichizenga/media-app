import { Bell, ExternalLink, X } from "@news/ui/icons";
import type { ReactNode } from "react";
import type { T } from "@/lib/i18n";
import { NotifyRow } from "./client";
import { Template } from "./template";

/**
 * A drawer: from the right at a desk, from the foot on a phone, over the page that stays where it is. The bell's
 * notices and the publisher's pages open in one (islands/drawers.ts), so the reader never loses their place.
 */
export function Drawer({
  name,
  title,
  t,
  head,
  children,
}: {
  name: string;
  title: string;
  t: T;
  head?: ReactNode;
  children: ReactNode;
}) {
  return (
    <dialog
      data-drawer-for={name}
      aria-labelledby={`drawer-${name}-title`}
      className="drawer sheet m-0 mt-auto w-full max-w-none rounded-t-xl bg-surface p-0 text-text-primary shadow-2xl backdrop:bg-black/50"
    >
      <div className="flex min-h-full flex-col">
        <header className="sticky top-0 z-10 flex items-center gap-2 border-border border-b bg-surface/95 px-5 pt-3 pb-3 backdrop-blur">
          <h2
            id={`drawer-${name}-title`}
            data-drawer-title
            className="min-w-0 flex-1 truncate font-serif text-headline-s"
          >
            {title}
          </h2>
          {head}
          <button
            type="button"
            data-drawer-close
            aria-label={t("close")}
            className="tap -mr-2 grid w-11 place-items-center rounded-full text-text-secondary hover:bg-surface-sunken"
          >
            <X size={20} />
          </button>
        </header>
        <div className="flex-1 pb-[max(1.25rem,env(safe-area-inset-bottom))]">{children}</div>
      </div>
    </dialog>
  );
}

/** The bell: its dot says something is new since the reader last looked. */
export const BellButton = ({ t, className }: { t: T; className: string }) => (
  <button
    type="button"
    data-open-drawer="bell"
    aria-label={t("noticesOpen")}
    title={t("notices")}
    data-say-new={t("noticesNew")}
    className={className}
  >
    <span className="relative">
      <Bell size={20} />
      <span
        data-bell-dot
        hidden
        className="absolute -top-0.5 -right-0.5 size-2.5 rounded-full bg-signal-live ring-2 ring-bg"
      />
    </span>
  </button>
);

/** What the bell lists, newest first: breaking news, live coverage, new stories and the newsroom's own words. */
export const BellDrawer = ({ t, locale }: { t: T; locale: string }) => (
  <Drawer name="bell" title={t("notices")} t={t}>
    <div data-bell data-locale={locale} className="flex flex-col">
      <div className="border-border border-b">
        <NotifyRow t={t} label={t("noticesAlerts")} />
        <p className="px-4 pb-3 text-caption text-text-secondary">{t("noticesAlertsHint")}</p>
      </div>
      <ol data-bell-list className="divide-y divide-border" />
      <p data-bell-empty hidden className="px-6 py-12 text-center text-text-secondary">
        {t("noticesEmpty")}
      </p>
      <Template
        data-bell-row
        data-say-breaking={t("breaking")}
        data-say-live={t("live")}
        data-say-story={t("noticeStory")}
        data-say-notice={t("noticeNewsroom")}
      >
        <li className="notice">
          <a data-href href="/" className="flex gap-3 px-5 py-4 hover:bg-surface-sunken">
            <span className="flex min-w-0 flex-1 flex-col gap-1">
              <span className="flex items-center gap-2 text-caption">
                <span data-kind className="notice-kind rounded-sm px-1.5 text-[11px] font-bold uppercase" />
                <time data-when className="text-text-secondary" />
                <span data-unread hidden className="size-2 rounded-full bg-signal-live" />
              </span>
              <span data-title className="line-clamp-3 font-semibold leading-snug" />
              <span data-body className="line-clamp-2 text-label text-text-secondary empty:hidden" />
            </span>
            <img data-image alt="" hidden className="size-16 shrink-0 rounded-md object-cover" />
          </a>
        </li>
      </Template>
    </div>
  </Drawer>
);

/** A page of the publisher's (about, privacy, terms…), read in a drawer; its own address is one tap away. */
export const PageDrawer = ({ t }: { t: T }) => (
  <Drawer
    name="page"
    title=""
    t={t}
    head={
      <a
        data-drawer-full
        href="/"
        aria-label={t("drawerOpenFull")}
        title={t("drawerOpenFull")}
        className="tap grid w-11 place-items-center rounded-full text-text-secondary hover:bg-surface-sunken"
      >
        <ExternalLink size={18} />
      </a>
    }
  >
    <div data-drawer-body className="drawer-page px-5 pt-2" />
  </Drawer>
);
