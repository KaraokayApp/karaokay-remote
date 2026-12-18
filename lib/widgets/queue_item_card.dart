import 'package:flutter/material.dart';

import '../data/models/queue_item.dart';

class QueueItemCard extends StatelessWidget {
  final QueueItem item;
  final int index;
  final bool isOwner;
  final VoidCallback? onDelete;
  final VoidCallback? onSkip;

  const QueueItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.isOwner,
    this.onDelete,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: item.isPlaying
                    ? theme.colorScheme.primary
                    : (isDark ? const Color(0xFF2D2D42) : Colors.grey.shade300),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: item.isPlaying
                    ? const Icon(Icons.play_arrow_rounded,
                        size: 18, color: Colors.white)
                    : Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: item.isPlaying
                              ? Colors.white
                              : theme.textTheme.bodyMedium?.color,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 90,
                height: 60,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    item.thumbnailUrl.isNotEmpty
                        ? Image.network(
                            item.thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: Colors.purple.shade900,
                              child: const Icon(Icons.music_note,
                                  color: Colors.white),
                            ),
                          )
                        : Container(
                            color: Colors.purple.shade900,
                            child: const Icon(Icons.music_note,
                                color: Colors.white),
                          ),
                    if (item.durationDisplay.isNotEmpty)
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.durationDisplay,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.mic_external_on_rounded,
                        size: 14,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.artist.isNotEmpty
                              ? '${item.artist} • ${item.channelTitle}'
                              : item.channelTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? const Color(0xFFA0A0B2)
                                : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.addedByName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        'Added by ${item.addedByName}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark
                              ? const Color(0xFF7A7A92)
                              : Colors.grey.shade500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (onSkip != null)
              IconButton(
                icon: const Icon(Icons.skip_next_rounded, size: 22),
                color: Colors.orangeAccent,
                tooltip: 'Skip',
                onPressed: onSkip,
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                color: Colors.redAccent.shade100,
                tooltip: 'Remove',
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}
