export type Locale = "sw" | "en";
export const LOCALES: Locale[] = ["sw", "en"];
export const isLocale = (value: string): value is Locale => value === "sw" || value === "en";
/** The same addresses as the API's seo.paths and the app's links. */
/** English at the root, Swahili under /sw (ADR-0053). */
export const at = (locale: Locale, path: string) =>
  locale === "en" ? path : path === "/" ? "/sw" : `/sw${path}`;
/** What an address is outside its language: "/sw/video" → "/video". */
export const bare = (path: string) => path.replace(/^\/sw(?=\/|$)/, "") || "/";
/** The language of an address of this site. */
export const localeOfPath = (path: string): Locale =>
  path === "/sw" || path.startsWith("/sw/") ? "sw" : "en";
export const PAGE_KEYS = ["about", "editorial-policy", "corrections", "contact", "privacy", "terms"] as const;
