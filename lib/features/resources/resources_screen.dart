import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/link_launcher.dart';
import '../../core/widgets/common.dart';
import '../../l10n/strings.dart';
import '../../services/resource_service.dart';
import '../../state/app_state.dart';

/// Ressources : les sites officiels et les guides PDF, lus en direct dans
/// la table resources de Supabase. Un appui ouvre le lien.
class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  late final ResourceService? _service = context.read<AppState>().resources;
  late Future<List<Resource>> _future = _load();

  /// Filtre : null = tout, 'portal' = sites officiels, 'pdf' = guides PDF.
  String? _kind;

  Future<List<Resource>> _load() => _service?.all() ?? Future.value(const []);

  Future<void> _refresh() async {
    final next = _load();
    setState(() => _future = next);
    await next.catchError((_) => const <Resource>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('res.title'))),
      body: SafeArea(
        child: _service == null
            ? EmptyState(icon: Icons.cloud_off_rounded, text: context.tr('res.onlineOnly'))
            : FutureBuilder<List<Resource>>(
                future: _future,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) return const Loading();
                  if (snap.hasError) {
                    return EmptyState(
                      icon: Icons.wifi_off_rounded,
                      text: context.tr('res.error'),
                      action: OutlinedButton(onPressed: _refresh, child: Text(context.tr('riasec.retry'))),
                    );
                  }
                  final all = snap.data ?? const <Resource>[];
                  final shown = all.where((r) => _kind == null || r.kind == _kind).toList();
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(18),
                      children: [
                        Text(context.tr('res.subtitle'), style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final f in [
                              (null, 'res.all'),
                              ('portal', 'res.portals'),
                              ('pdf', 'res.pdfs'),
                            ])
                              ChoiceChip(
                                label: Text(context.tr(f.$2)),
                                selected: _kind == f.$1,
                                onSelected: (_) => setState(() => _kind = f.$1),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (shown.isEmpty) EmptyState(icon: Icons.link_off_rounded, text: context.tr('res.empty')),
                        for (final r in shown) _ResourceCard(resource: r),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({required this.resource});

  final Resource resource;

  @override
  Widget build(BuildContext context) {
    final r = resource;
    final t = Theme.of(context).textTheme;
    return KCard(
      onTap: () => openExternalLink(context, r.url),
      child: Row(
        children: [
          IconTile(
            background: r.isPdf ? AppColors.redSoft : AppColors.blueSoft,
            size: 50,
            child: Icon(
              r.isPdf ? Icons.picture_as_pdf_rounded : Icons.public_rounded,
              color: r.isPdf ? AppColors.red : AppColors.blue,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                r.isPdf ? Pill.red(context.tr('res.badgePdf')) : Pill.blue(context.tr('res.badgeSite')),
                const SizedBox(height: 6),
                Text(r.title.on(context), style: const TextStyle(fontWeight: FontWeight.w800, height: 1.35)),
                if (r.description != null) ...[
                  const SizedBox(height: 2),
                  Text(r.description!.on(context), style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.open_in_new_rounded, size: 20, color: AppColors.faint),
        ],
      ),
    );
  }
}
