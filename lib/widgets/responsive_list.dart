import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Lebar layar < 600 px -> ListView.builder satu kolom.
/// Lebar layar >= 600 px -> GridView.builder.
class ResponsiveList extends StatelessWidget {
  const ResponsiveList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.emptyMessage = 'Belum ada data.',
    this.cardExtent = 280,
    this.shrinkWrap = false,
  });

  static const double breakpoint = 600;

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final String emptyMessage;
  final double cardExtent;

  /// true bila list ini ada di dalam ListView lain.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final physics = shrinkWrap ? const NeverScrollableScrollPhysics() : null;
    final isWide = MediaQuery.sizeOf(context).width >= breakpoint;

    if (itemCount == 0) {
      return ListView(
        shrinkWrap: shrinkWrap,
        physics: physics,
        children: [_EmptyState(message: emptyMessage)],
      );
    }

    if (!isWide) {
      return ListView.builder(
        shrinkWrap: shrinkWrap,
        physics: physics,
        itemCount: itemCount,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: itemBuilder(context, index),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: itemCount,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: cardExtent,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemBuilder: itemBuilder,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Color(0xFFC4B5FD)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
