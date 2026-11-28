import { anonymous, json } from "@/lib/reader";

/** The bell's list (ADR-0051), the same for everyone: kept briefly, like the API keeps it. */
export async function GET(request: Request) {
  const locale = new URL(request.url).searchParams.get("locale") === "en" ? "en" : "sw";
  const { status, body } = await anonymous(`notices?locale=${locale}`);
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json", "cache-control": "public, max-age=30" },
  });
}
