import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/countdown_provider.dart';
import '../../core/services/authgear_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/supabase_service.dart';
import '../../shared/layout/breakpoints.dart';
import '../../shared/widgets/liquid_glass.dart';
import '../auth/auth_screen.dart';
import 'create_countdown_screen.dart';
import 'countdown_detail_screen.dart';
import 'enter_id_screen.dart';
import 'widgets/countdown_tile.dart';

class CountdownsScreen extends ConsumerWidget {
  const CountdownsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!SupabaseConfig.isConfigured) {
      return const _NotConfiguredScreen();
    }
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const AuthScreen();
    }
    return const _CountdownsList();
  }
}

class _CountdownsList extends ConsumerStatefulWidget {
  const _CountdownsList();

  @override
  ConsumerState<_CountdownsList> createState() => _CountdownsListState();
}

class _CountdownsListState extends ConsumerState<_CountdownsList> {
  // Only used in the two-pane (foldable/tablet) layout, where the detail
  // pane sits beside the list instead of being pushed as its own route.
  String? _selectedId;

  static Future<bool> _confirmDelete(BuildContext context, bool isOwner) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isOwner ? 'Delete countdown?' : 'Remove countdown?'),
        content: Text(isOwner
            ? 'This will permanently delete this countdown for everyone.'
            : 'This will remove the countdown from your list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(isOwner ? 'Delete' : 'Remove'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  static Future<void> _delete(WidgetRef ref, String countdownId, bool isOwner) async {
    final repo = ref.read(countdownRepositoryProvider);
    await NotificationService.instance.cancelCountdownNotification(countdownId);
    if (isOwner) {
      await repo.deleteCountdown(countdownId);
    } else {
      await repo.unfollow(countdownId);
    }
    ref.invalidate(myCountdownsProvider);
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    bool twoPane,
  ) {
    final color = Theme.of(context).colorScheme.onSurface;
    final countdownsAsync = ref.watch(myCountdownsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(myCountdownsProvider),
      child: countdownsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text('Could not load countdowns', style: TextStyle(color: color)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ListView(
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                Center(
                  child: Text(
                    'No countdowns yet.\nTap + to create one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: color.withOpacity(0.4)),
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              24,
              8,
              24,
              8 + (Platform.isIOS ? kLiquidGlassNavClearance : 0),
            ),
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(color: color.withOpacity(0.08)),
            itemBuilder: (context, i) {
              final item = items[i];
              final isOwner = item.countdown.ownerId ==
                  ref.watch(countdownRepositoryProvider).currentUserId;
              return Dismissible(
                key: ValueKey(item.countdown.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.red.withOpacity(0.8),
                  child: const Icon(Icons.delete_outline, color: Colors.white),
                ),
                confirmDismiss: (_) => _confirmDelete(context, isOwner),
                onDismissed: (_) {
                  if (_selectedId == item.countdown.id) {
                    setState(() => _selectedId = null);
                  }
                  _delete(ref, item.countdown.id, isOwner);
                },
                child: CountdownTile(
                  countdown: item.countdown,
                  notify: item.follow.notify,
                  selected: twoPane && _selectedId == item.countdown.id,
                  onTap: () {
                    if (twoPane) {
                      setState(() => _selectedId = item.countdown.id);
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CountdownDetailScreen(
                            countdownId: item.countdown.id,
                          ),
                        ),
                      );
                    }
                  },
                  // Swipe-to-delete has no D-pad equivalent, so Android
                  // TV needs this explicit, always-visible delete
                  // button too.
                  onDelete: () async {
                    if (await _confirmDelete(context, isOwner)) {
                      if (_selectedId == item.countdown.id) {
                        setState(() => _selectedId = null);
                      }
                      await _delete(ref, item.countdown.id, isOwner);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final width = MediaQuery.of(context).size.width;
    // Unfolded foldables, tablets and iPad multitasking get a
    // master-detail layout instead of pushing the detail as its own
    // route, so the extra width is used rather than left blank beside a
    // narrow phone-width list.
    final twoPane = width >= kTwoPaneBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Countdowns'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Find by ID',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EnterIdScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => AuthgearService.instance.signOut(),
          ),
        ],
      ),
      // On iOS the tab body extends behind the floating Liquid Glass nav
      // bar (so the blur has real content to sample), which means a plain
      // FAB would otherwise render underneath that bar. Nudge it up.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: Platform.isIOS ? kLiquidGlassNavClearance : 0),
        child: FloatingActionButton(
          backgroundColor: color,
          foregroundColor: Theme.of(context).colorScheme.surface,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateCountdownScreen()),
          ),
          child: const Icon(Icons.add),
        ),
      ),
      body: SafeArea(
        child: twoPane
            ? Row(
                children: [
                  SizedBox(
                    width: kMasterPaneWidth,
                    child: _buildList(context, ref, true),
                  ),
                  VerticalDivider(width: 1, color: color.withOpacity(0.08)),
                  Expanded(
                    child: _selectedId == null
                        ? Center(
                            child: Text(
                              'Select a countdown',
                              style: TextStyle(color: color.withOpacity(0.35)),
                            ),
                          )
                        : CountdownDetailScreen(
                            key: ValueKey(_selectedId),
                            countdownId: _selectedId!,
                            embedded: true,
                          ),
                  ),
                ],
              )
            : _buildList(context, ref, false),
      ),
    );
  }
}

class _NotConfiguredScreen extends StatelessWidget {
  const _NotConfiguredScreen();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'Countdowns need a Supabase project to be connected.\n\nAdd your project URL and anon key in lib/core/services/supabase_service.dart.',
              textAlign: TextAlign.center,
              style: TextStyle(color: color.withOpacity(0.5)),
            ),
          ),
        ),
      ),
    );
  }
}
