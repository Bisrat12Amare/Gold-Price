import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_typography.dart';
import '../../../../widgets/buttons/werq_button.dart';
import '../../../home/data/announcement_repository.dart';
import '../../../../models/announcement_model.dart';

final adminAnnouncementsProvider =
    FutureProvider.autoDispose<List<AnnouncementModel>>((ref) {
  return ref.watch(announcementRepositoryProvider).fetchAllAdmin();
});

class AdminAnnouncementsScreen extends ConsumerWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(adminAnnouncementsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showEditor(context, ref),
          ),
        ],
      ),
      body: listAsync.when(
        data: (items) => ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final a = items[i];
            return Card(
              child: ListTile(
                title: Text(a.title, style: AppTypography.textTheme.titleMedium),
                subtitle: Text(
                  '${a.priority} • ${a.isPublished ? 'Published' : 'Draft'}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  onPressed: () async {
                    await ref
                        .read(announcementRepositoryProvider)
                        .delete(a.id);
                    ref.invalidate(adminAnnouncementsProvider);
                    ref.invalidate(announcementsStreamProvider);
                  },
                ),
                onTap: () => _showEditor(context, ref, existing: a),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.goldPrimary,
        foregroundColor: Colors.black,
        onPressed: () => _showEditor(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showEditor(
    BuildContext context,
    WidgetRef ref, {
    AnnouncementModel? existing,
  }) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    var priority = existing?.priority ?? 'normal';
    var published = existing?.isPublished ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: StatefulBuilder(
          builder: (ctx, setModalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                existing == null ? 'New announcement' : 'Edit announcement',
                style: AppTypography.textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bodyCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Body'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ['low', 'normal', 'high', 'urgent']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) => setModalState(() => priority = v ?? 'normal'),
              ),
              SwitchListTile(
                title: const Text('Published'),
                value: published,
                activeThumbColor: AppColors.goldPrimary,
                onChanged: (v) => setModalState(() => published = v),
              ),
              const SizedBox(height: 12),
              WerqButton(
                label: 'Save',
                onPressed: () async {
                  final repo = ref.read(announcementRepositoryProvider);
                  if (existing != null) {
                    await repo.update(
                      existing.id,
                      title: titleCtrl.text,
                      body: bodyCtrl.text,
                      priority: priority,
                      isPublished: published,
                      targetAudience: 'all',
                    );
                  } else {
                    await repo.create(
                      title: titleCtrl.text,
                      body: bodyCtrl.text,
                      priority: priority,
                      isPublished: published,
                      targetAudience: 'all',
                    );
                  }
                  ref.invalidate(adminAnnouncementsProvider);
                  ref.invalidate(announcementsStreamProvider);
                  if (context.mounted) Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
