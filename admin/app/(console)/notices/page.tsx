"use client";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { useFormatter, useTranslations } from "next-intl";
import { type FormEvent, useState } from "react";
import {
  Badge,
  Button,
  Card,
  Empty,
  ErrorState,
  Field,
  FormError,
  Notice,
  PageHeader,
  TextField,
} from "@/components/ui";
import { ApiError, call, client } from "@/lib/api";

const KEY = ["notices"];
const TONE = { breaking: "danger", live: "danger", story: "neutral", notice: "accent" } as const;

/** The bell (ADR-0051): what readers were told, and telling them something now. */
export default function NoticesPage() {
  const t = useTranslations("notices");
  const format = useFormatter();
  const queries = useQueryClient();
  const [problem, setProblem] = useState<unknown>(null);
  const [pending, setPending] = useState(false);
  const [sent, setSent] = useState(false);
  const fields = problem instanceof ApiError ? problem.fields : {};
  const { data, error, refetch } = useQuery({
    queryKey: KEY,
    queryFn: () => call(() => client.GET("/api/v1/notices")),
  });
  async function send(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const f = new FormData(form);
    const value = (n: string) => String(f.get(n) ?? "").trim();
    setPending(true);
    setProblem(null);
    setSent(false);
    try {
      await call(() =>
        client.POST("/api/v1/notices", {
          body: {
            url: value("url"),
            title_sw: value("title_sw"),
            title_en: value("title_en"),
            body_sw: value("body_sw"),
            body_en: value("body_en"),
          },
        }),
      );
      form.reset();
      setSent(true);
      await queries.invalidateQueries({ queryKey: KEY });
    } catch (err) {
      setProblem(err);
    } finally {
      setPending(false);
    }
  }
  async function remove(id: string) {
    await call(() => client.DELETE("/api/v1/notices/{notice_id}", { params: { path: { notice_id: id } } }));
    await queries.invalidateQueries({ queryKey: KEY });
  }
  return (
    <>
      <PageHeader title={t("title")} lead={t("lead")} />
      <div className="grid gap-6 lg:grid-cols-[minmax(0,26rem)_1fr]">
        <Card>
          <h2 className="mb-4 text-headline-s">{t("send")}</h2>
          <form onSubmit={send} className="flex flex-col gap-4" noValidate>
            <TextField label={t("url")} help={t("urlHelp")} name="url" error={fields.url} />
            <TextField label={t("titleSw")} name="title_sw" maxLength={140} error={fields.title_sw} />
            <Field label={t("bodySw")}>
              {(c) => (
                <textarea {...c} name="body_sw" rows={2} maxLength={300} className={`${c.className} py-2`} />
              )}
            </Field>
            <TextField label={t("titleEn")} name="title_en" maxLength={140} error={fields.title_en} />
            <Field label={t("bodyEn")}>
              {(c) => (
                <textarea {...c} name="body_en" rows={2} maxLength={300} className={`${c.className} py-2`} />
              )}
            </Field>
            <FormError error={problem} />
            {sent && <Notice tone="success">{t("sent")}</Notice>}
            <Button type="submit" pending={pending}>
              {t("submit")}
            </Button>
          </form>
        </Card>
        <section>
          <h2 className="mb-3 text-headline-s">{t("recent")}</h2>
          {error && !data ? (
            <ErrorState error={error} retry={refetch} />
          ) : data && data.length === 0 ? (
            <Card>
              <Empty title={t("none")} />
            </Card>
          ) : (
            <Card className="p-0">
              <ul className="divide-y divide-border">
                {(data ?? []).map((n) => (
                  <li key={n.id} className="flex items-start gap-3 p-4">
                    <div className="min-w-0 flex-1">
                      <p className="flex flex-wrap items-center gap-2 text-caption text-text-secondary">
                        <Badge tone={TONE[n.kind]}>{t(`kind_${n.kind}` as never)}</Badge>
                        <span className="uppercase">{n.locale}</span>
                        <span>
                          {format.dateTime(new Date(n.created_at), {
                            dateStyle: "medium",
                            timeStyle: "short",
                          })}
                        </span>
                        {n.created_by && <span>{t("by", { name: n.created_by })}</span>}
                      </p>
                      <p className="mt-1 font-medium">{n.title}</p>
                      {n.body && <p className="text-label text-text-secondary">{n.body}</p>}
                    </div>
                    <Button variant="secondary" onClick={() => void remove(n.id)}>
                      {t("remove")}
                    </Button>
                  </li>
                ))}
              </ul>
            </Card>
          )}
        </section>
      </div>
    </>
  );
}
