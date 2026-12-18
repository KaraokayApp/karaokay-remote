import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/queue_item.dart';
import '../../viewmodels/queue_viewmodel.dart';
import '../../widgets/queue_item_card.dart';

class QueueView extends StatelessWidget {
  const QueueView({super.key});

  Future<void> _deleteItem(BuildContext context, QueueViewModel vm, QueueItem item) async {
    try {
      await vm.deleteItem(item);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove: $e')),
        );
      }
    }
  }

  Future<void> _skipItem(BuildContext context, QueueViewModel vm, QueueItem item) async {
    try {
      await vm.skipItem(item);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Skip requested')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to skip: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QueueViewModel>(
      builder: (context, vm, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Karaoke Queue'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                onPressed: vm.refresh,
              ),
            ],
          ),
          body: !vm.isConnected
              ? const Center(child: Text('Connect to a Karaoke host first'))
              : _buildBody(context, vm),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, QueueViewModel vm) {
    if (vm.isLoading && vm.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(vm.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: vm.refresh, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (vm.items.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.queue_music_rounded, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Queue is empty', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Use Browse to add songs'),
          ],
        ),
      );
    }

    return ResponsiveContentContainer(
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        itemCount: vm.items.length,
        itemBuilder: (context, index) {
          final item = vm.items[index];
          final isOwner = vm.isOwner(item);
          return QueueItemCard(
            key: ValueKey(item.queueItemId),
            item: item,
            index: index,
            isOwner: isOwner,
            onDelete: isOwner && !item.isPlaying
                ? () => _deleteItem(context, vm, item)
                : null,
            onSkip: isOwner && item.isPlaying
                ? () => _skipItem(context, vm, item)
                : null,
          );
        },
      ),
    );
  }
}
