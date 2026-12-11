import 'package:flutter/material.dart';

import '../../services/progress.dart';
import '../palette.dart';

/// Failed writes stay visible until the queued changes reach device storage.
class SaveNotice extends StatelessWidget {
  const SaveNotice({super.key, required this.progress});

  final Progress progress;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: progress,
    builder: (context, _) {
      if (!progress.saveFailed) return const SizedBox.shrink();
      return Semantics(
        container: true,
        liveRegion: true,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
          decoration: BoxDecoration(color: TT.butter, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Progress not saved on this device', style: Theme.of(context).textTheme.labelLarge),
              Text('Keep the game open and retry saving.', style: Theme.of(context).textTheme.bodySmall),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: progress.isSaving ? null : () => progress.retrySaves(),
                  child: Text(progress.isSaving ? 'Saving…' : 'Retry saving'),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
