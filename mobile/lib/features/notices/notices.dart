import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:news_content/news_content.dart' show ContentDocument;
import 'package:news_design_tokens/news_design_tokens.dart';

import '../../core/format/format.dart';
import '../../core/providers.dart';
import '../../l10n/gen/strings.dart';
import '../../ui/components/basics.dart';
import '../../ui/components/skeleton.dart';
import '../../ui/tokens/news_icons.g.dart';
import '../../ui/tokens/theme.dart';
import '../article/blocks.dart';

// The bell (ADR-0051): breaking news, live coverage, new stories and the newsroom's own notices, the same list as the
// website's. Which of them the reader has seen is kept on the phone (Settings.noticesSeen).

class Notice {
  Notice(Map<String, dynamic> j)
    : id = j['id'] as String,
      kind = j['kind'] as String,
      title = j['title'] as String,
      body = j['body'] as String? ?? '',
      url = j['url'] as String? ?? '',
      at = j['created_at'] as String;

  final String id, kind, title, body, url, at;
}

final noticesProvider = FutureProvider.autoDispose<List<Notice>>((ref) async {
  final locale = ref.watch(localeNameProvider);
  final r = await ref
      .watch(dioProvider)
      .get<Map<String, dynamic>>('/api/v1/notices', queryParameters: {'locale': locale});
  // Looked at again every two minutes while something shows the bell.
  final again = Timer(const Duration(minutes: 2), ref.invalidateSelf);
  ref.onDispose(again.cancel);
  return [for (final n in r.data!['results'] as List<dynamic>) Notice(n as Map<String, dynamic>)];
});

/// The bell, with a dot while something is newer than what the reader last saw.
class BellButton extends ConsumerWidget {
  const BellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = Strings.of(context);
    final newest = ref.watch(noticesProvider).value?.firstOrNull?.at ?? '';
    final seen = ref.watch(settingsControllerProvider.select((x) => x.noticesSeen));
    final fresh = newest.isNotEmpty && newest.compareTo(seen) > 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        RoundButton(
          NewsIcons.bell,
          label: fresh ? '${s.noticesOpen}: ${s.noticesNew}' : s.noticesOpen,
          onTap: () => unawaited(showNotices(context)),
        ),
        if (fresh)
          Positioned(
            top: 10,
            right: 10,
            child: IgnorePointer(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: c.signalLive,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bg, width: 2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> showNotices(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _NoticesSheet(),
);

class _NoticesSheet extends ConsumerStatefulWidget {
  const _NoticesSheet();

  @override
  ConsumerState<_NoticesSheet> createState() => _NoticesSheetState();
}

class _NoticesSheetState extends ConsumerState<_NoticesSheet> {
  late final String _before = ref.read(settingsControllerProvider).noticesSeen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = Strings.of(context);
    final found = ref.watch(noticesProvider);
    // Looked at: the bell's dot goes out until something newer comes.
    final newest = found.value?.firstOrNull?.at;
    if (newest != null && newest.compareTo(ref.read(settingsControllerProvider).noticesSeen) > 0) {
      Future.microtask(
        () => ref
            .read(settingsControllerProvider.notifier)
            .change((x) => x.copyWith(noticesSeen: newest)),
      );
    }
    final now = ref.watch(clockNowProvider)();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + NewsSpace.s4),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(NewsSpace.s5, 0, NewsSpace.s5, NewsSpace.s3),
            child: Text(s.notices, style: context.type.headlineM.merge(context.type.serif)),
          ),
          Divider(height: 1, color: c.border),
          ...switch (found) {
            AsyncData(:final value) when value.isEmpty => [
              Padding(
                padding: const EdgeInsets.all(NewsSpace.s8),
                child: Text(
                  s.noticesEmpty,
                  textAlign: TextAlign.center,
                  style: context.type.bodyM.copyWith(color: c.textSecondary),
                ),
              ),
            ],
            AsyncData(:final value) => [
              for (final n in value) ...[
                _Row(n, unread: n.at.compareTo(_before) > 0, now: now),
                Divider(height: 1, color: c.border),
              ],
            ],
            _ => [
              for (var i = 0; i < 4; i++)
                const Padding(
                  padding: EdgeInsets.all(NewsSpace.s5),
                  child: Bone(width: double.infinity, height: 56),
                ),
            ],
          },
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.n, {required this.unread, required this.now});
  final Notice n;
  final bool unread;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = Strings.of(context);
    final (label, ground, ink) = switch (n.kind) {
      'breaking' => (s.breaking, c.signalBreakingBg, c.signalBreakingLabel),
      'live' => (s.live, c.signalLive, c.onSignalLive),
      'notice' => (s.noticeNewsroom, c.brandSoft, c.brandText),
      _ => (s.noticeStory, c.surfaceSunken, c.textSecondary),
    };
    final link = n.url.startsWith('/') && !n.url.startsWith('//');
    return InkWell(
      onTap: link
          ? () {
              Navigator.of(context).pop();
              unawaited(GoRouter.of(context).push(n.url));
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NewsSpace.s5, vertical: NewsSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: ground, borderRadius: BorderRadius.circular(4)),
                  child: Text(
                    label.toUpperCase(),
                    style: context.type.caption.copyWith(
                      fontSize: 10.5,
                      color: ink,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(width: NewsSpace.s2),
                Text(
                  ago(DateTime.parse(n.at), s, now),
                  style: context.type.caption.copyWith(color: c.textSecondary),
                ),
                if (unread) ...[
                  const SizedBox(width: NewsSpace.s2),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: c.signalLive, shape: BoxShape.circle),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(n.title, style: context.type.title),
            if (n.body.isNotEmpty && n.body != n.title) ...[
              const SizedBox(height: 2),
              Text(
                n.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.type.label.copyWith(color: c.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---- the publisher's pages, in a sheet ----
class PublisherPage {
  PublisherPage(Map<String, dynamic> j)
    : key = j['key'] as String,
      title = j['title'] as String,
      path = j['path'] as String? ?? '';
  final String key, title, path;
}

final publisherPagesProvider = FutureProvider.autoDispose<List<PublisherPage>>((ref) async {
  final locale = ref.watch(localeNameProvider);
  final r = await ref
      .watch(dioProvider)
      .get<Map<String, dynamic>>('/api/v1/content/pages', queryParameters: {'locale': locale});
  return [
    for (final p in r.data!['results'] as List<dynamic>) PublisherPage(p as Map<String, dynamic>),
  ];
});

final _pageProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((
  ref,
  key,
) async {
  final locale = ref.watch(localeNameProvider);
  final r = await ref
      .watch(dioProvider)
      .get<Map<String, dynamic>>('/api/v1/content/pages/$key', queryParameters: {'locale': locale});
  return r.data!;
});

/// About, privacy, terms…: read in a sheet over the reader's own page, which stays where it was.
Future<void> showPublisherPage(BuildContext context, PublisherPage page) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PageSheet(page),
    );

class _PageSheet extends ConsumerWidget {
  const _PageSheet(this.page);
  final PublisherPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final found = ref.watch(_pageProvider(page.key)).value;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: EdgeInsets.fromLTRB(
          NewsSpace.s5,
          0,
          NewsSpace.s5,
          MediaQuery.paddingOf(context).bottom + NewsSpace.s6,
        ),
        children: [
          Text(page.title, style: context.type.headlineM.merge(context.type.serif)),
          const SizedBox(height: NewsSpace.s4),
          ArticleBody(
            document: found == null
                ? null
                : ContentDocument.fromJson((found['body'] as Map).cast<String, dynamic>()),
            data: found == null
                ? null
                : BodyContext(
                    assets: {
                      for (final MapEntry(:key, :value)
                          in (found['assets'] as Map? ?? const {}).entries)
                        key as String: (value as Map).cast<String, dynamic>(),
                    },
                    links: const {},
                  ),
          ),
        ],
      ),
    );
  }
}
