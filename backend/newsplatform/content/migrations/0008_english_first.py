"""English at the root of the site, Swahili under /sw (ADR-0053).

Every published story is built again, so its address, its card and every list that holds it say the new address,
and the old address redirects to it (publishing records that whenever an address changes). Redirect rules and the
bell's links written before are moved to the new addresses first. Locally and in tests, with nothing published,
this does nothing.
"""

from django.db import migrations


def _new(path: str) -> str:
    if path == "/en" or path.startswith("/en/"):
        return path[3:] or "/"
    if path == "/sw" or path.startswith("/sw/"):
        return path
    return f"/sw{path}" if path != "/" else "/sw"


def forwards(apps, schema_editor):
    Redirect = apps.get_model("seo", "Redirect")
    for rule in Redirect.objects.all():
        rule.from_path, rule.to_path = _new(rule.from_path), _new(rule.to_path)
        rule.save(update_fields=["from_path", "to_path"])
    Notice = apps.get_model("notifications", "Notice")
    for row in Notice.objects.exclude(url=""):
        if row.url.startswith("/") and not row.url.startswith("//"):
            row.url = _new(row.url)
            row.save(update_fields=["url"])
    # The stories themselves, with the publishing code of today: their addresses are its to make.
    from newsplatform.content.tasks import rebuild_posts

    Post = apps.get_model("content", "Post")
    ids = [str(pk) for pk in Post.objects.filter(status="published").values_list("pk", flat=True)]
    for start in range(0, len(ids), 100):
        rebuild_posts(ids[start : start + 100])


class Migration(migrations.Migration):
    dependencies = [
        ("content", "0007_post_requires_subscription"),
        ("seo", "0001_initial"),
        ("notifications", "0002_notice"),
    ]
    operations = [migrations.RunPython(forwards, migrations.RunPython.noop)]
