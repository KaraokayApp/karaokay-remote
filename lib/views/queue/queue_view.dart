import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/queue_item.dart';
import '../../viewmodels/queue_viewmodel.dart';
import '../../widgets/queue_item_card.dart';
import '../../widgets/song_browse_card.dart';

class QueueView extends StatelessWidget {
  const QueueView({super.key});

  void _showAddSongDialog(BuildContext context) {
    final titleController = TextEditingController();
    final channelController = TextEditingController();
    final durationController = TextEditingController(text: '04:00');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Song to Queue',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Song Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.music_note_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: channelController,
                decoration: const InputDecoration(
                  labelText: 'Artist / Channel Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durationController,
                decoration: const InputDecoration(
                  labelText: 'Duration (e.g. 03:45)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer_rounded),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      context.read<QueueViewModel>().addDummyItem(
                            titleController.text.trim(),
                            channelController.text.trim().isEmpty
                                ? 'Karaoke Channel'
                                : channelController.text.trim(),
                            durationController.text.trim(),
                          );
                      Navigator.pop(ctx);
                    }
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add to Queue'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleSelectSong(BuildContext context, QueueViewModel vm, SongItem song) {
    final added = vm.addSongToQueue(song);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Added "${song.title}" to queue'
                : '"${song.title}" is already in the queue',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Widget _buildQueueBody(BuildContext context, QueueViewModel vm) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(vm.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => vm.loadQueue(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (vm.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.music_off_rounded,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Queue is empty',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Tap Browse or the + button to add songs'),
          ],
        ),
      );
    }

    return ResponsiveContentContainer(
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 90),
        itemCount: vm.items.length,
        itemBuilder: (context, index) {
          final item = vm.items[index];
          return QueueItemCard(
            key: ValueKey(item.videoId),
            item: item,
            index: index,
            onDelete: () => vm.removeItem(item.videoId),
          );
        },
      ),
    );
  }

  Widget _buildBrowseBody(BuildContext context, QueueViewModel vm) {
    if (vm.isSongsLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.songsErrorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(vm.songsErrorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => vm.loadSongs(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (vm.songs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.library_music_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No songs available',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    return ResponsiveContentContainer(
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 90),
        itemCount: vm.songs.length,
        itemBuilder: (context, index) {
          final song = vm.songs[index];
          return SongBrowseCard(
            key: ValueKey(song.videoId),
            song: song,
            isInQueue: vm.isSongInQueue(song.videoId),
            onSelect: () => _handleSelectSong(context, vm, song),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QueueViewModel>(
      builder: (context, vm, child) {
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Icon(
                  vm.isBrowseMode
                      ? Icons.library_music_rounded
                      : Icons.queue_music_rounded,
                  color: vm.isBrowseMode
                      ? const Color(0xFF2196F3)
                      : const Color(0xFF6C5CE7),
                ),
                const SizedBox(width: 8),
                Text(vm.isBrowseMode ? 'Browse Songs' : 'Karaoke Queue'),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () => vm.toggleBrowseMode(),
                  child: Text(
                    vm.isBrowseMode ? 'Queue' : 'Browse',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          body: vm.isBrowseMode
              ? _buildBrowseBody(context, vm)
              : _buildQueueBody(context, vm),
          // Floating Action Button anchored at bottom right corner in Queue mode
        );
      },
    );
  }
}
