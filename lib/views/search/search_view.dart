import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/song_item.dart';
import '../../viewmodels/catalog_viewmodel.dart';
import '../../viewmodels/queue_viewmodel.dart';
import '../../viewmodels/search_viewmodel.dart';
import '../../widgets/song_browse_card.dart';

class BrowseView extends StatefulWidget {
  const BrowseView({super.key});

  @override
  State<BrowseView> createState() => _BrowseViewState();
}

class _BrowseViewState extends State<BrowseView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addSongToQueue(SongItem song) async {
    final queueVm = context.read<QueueViewModel>();
    try {
      await queueVm.addSong(song);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added "${song.title}" to queue')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add song: $e')),
      );
    }
  }

  void _showAddByUrlDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return Consumer<CatalogViewModel>(
          builder: (context, catalogVm, child) {
            return AlertDialog(
              title: const Text('Add Song by YouTube URL'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Paste YouTube URL or video ID',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: catalogVm.setUrlOrId,
                  ),
                  if (catalogVm.statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      catalogVm.statusMessage!,
                      style: TextStyle(
                        fontSize: 13,
                        color: catalogVm.addedSong != null
                            ? Colors.green
                            : Colors.redAccent,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
                ElevatedButton(
                  onPressed: catalogVm.isAdding
                      ? null
                      : () async {
                          final song = await catalogVm.addSong();
                          if (song != null && context.mounted) {
                            await _addSongToQueue(song);
                            if (context.mounted) Navigator.pop(ctx);
                          }
                        },
                  child: catalogVm.isAdding
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchViewModel>(
      builder: (context, searchVm, child) {
        return Consumer<QueueViewModel>(
          builder: (context, queueVm, child) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Browse'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.add_link_rounded),
                    tooltip: 'Add by YouTube URL',
                    onPressed: _showAddByUrlDialog,
                  ),
                ],
              ),
              body: ResponsiveContentContainer(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search songs, artists...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          suffixIcon: searchVm.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        onChanged: searchVm.onQueryChanged,
                      ),
                    ),
                    Expanded(child: _buildResults(context, searchVm, queueVm)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildResults(
    BuildContext context,
    SearchViewModel searchVm,
    QueueViewModel queueVm,
  ) {
    if (searchVm.query.trim().length < 2) {
      return const Center(
        child: Text('Type at least 2 characters to search'),
      );
    }

    if (searchVm.errorMessage != null) {
      return Center(child: Text(searchVm.errorMessage!));
    }

    if (searchVm.results.isEmpty && !searchVm.isLoading) {
      return const Center(child: Text('No songs found'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: searchVm.results.length,
      itemBuilder: (context, index) {
        final song = searchVm.results[index];
        return SongBrowseCard(
          key: ValueKey(song.videoId),
          song: song,
          isInQueue: queueVm.isSongInQueue(song.videoId),
          onSelect: () => _addSongToQueue(song),
        );
      },
    );
  }
}
