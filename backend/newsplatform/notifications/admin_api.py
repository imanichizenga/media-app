"""The newsroom's side of the bell (ADR-0051): what readers were told, and telling them something now."""

from typing import Any, ClassVar
from uuid import UUID

from django.db import transaction
from drf_spectacular.utils import extend_schema
from rest_framework import serializers as S
from rest_framework.request import Request
from rest_framework.response import Response

from newsplatform.audit.services import record
from newsplatform.common.api import StaffView
from newsplatform.common.errors import NotFound
from newsplatform.notifications import services
from newsplatform.notifications.models import Notice, NoticeKind
from newsplatform.staff_security.authentication import session_of

_SEND = "notifications.send"


class NoticeAdminSerializer(S.Serializer[Any]):
    id = S.UUIDField()
    kind = S.ChoiceField(choices=NoticeKind.choices)
    locale = S.CharField()
    title = S.CharField()
    body = S.CharField(allow_blank=True)
    url = S.CharField(allow_blank=True)
    created_at = S.DateTimeField()
    created_by = S.CharField(allow_blank=True, help_text="Who sent it; empty when it came with a story")


class NoticeSendSerializer(S.Serializer[Any]):
    url = S.CharField(
        required=False, allow_blank=True, max_length=300, help_text="A story's address on the site"
    )
    title_sw = S.CharField(required=False, allow_blank=True, max_length=140)
    title_en = S.CharField(required=False, allow_blank=True, max_length=140)
    body_sw = S.CharField(required=False, allow_blank=True, max_length=300)
    body_en = S.CharField(required=False, allow_blank=True, max_length=300)


def _body(row: Notice) -> dict[str, Any]:
    return {
        "id": row.pk,
        "kind": row.kind,
        "locale": row.locale,
        "title": row.title,
        "body": row.body,
        "url": row.url,
        "created_at": row.created_at,
        "created_by": row.created_by.display_name if row.created_by else "",
    }


class NoticeListView(StaffView):
    perms: ClassVar[dict[str, str | None]] = {"GET": _SEND, "POST": _SEND}

    @extend_schema(operation_id="notices_list", responses=NoticeAdminSerializer(many=True))
    def get(self, request: Request) -> Response:
        rows = Notice.objects.select_related("created_by").order_by("-created_at")[:60]
        return Response(NoticeAdminSerializer([_body(r) for r in rows], many=True).data)

    @extend_schema(
        operation_id="notices_send",
        request=NoticeSendSerializer,
        responses={201: NoticeAdminSerializer(many=True)},
    )
    @transaction.atomic
    def post(self, request: Request) -> Response:
        data = NoticeSendSerializer(data=request.data)
        data.is_valid(raise_exception=True)
        actor = session_of(request).user
        rows = services.send_notice(actor, dict(data.validated_data))
        record(actor=actor, action="notice.sent", label=rows[0].title, after=data.validated_data)
        return Response(NoticeAdminSerializer([_body(r) for r in rows], many=True).data, status=201)


class NoticeView(StaffView):
    perms: ClassVar[dict[str, str | None]] = {"DELETE": _SEND}

    @extend_schema(operation_id="notices_remove", responses={204: None})
    def delete(self, request: Request, notice_id: UUID) -> Response:
        row = Notice.objects.filter(pk=notice_id).first()
        if row is None:
            raise NotFound("Not found")
        row.delete()
        record(actor=session_of(request).user, action="notice.removed", label=row.title)
        return Response(status=204)
