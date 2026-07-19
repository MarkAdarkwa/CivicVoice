import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportDetailArgs {
  final String title;
  final String description;
  final String category;
  final double latitude;
  final double longitude;
  final String imagePath;
  final String? imageUrl;
  final String status;
  final DateTime createdAt;

  const ReportDetailArgs({
    required this.title,
    required this.description,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.imagePath = '',
    this.imageUrl,
    this.status = 'open',
    required this.createdAt,
  });
}

class ReportDetailScreen extends StatelessWidget {
  final ReportDetailArgs args;

  const ReportDetailScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(context),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Chip(
                        label: args.category,
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        foregroundColor: theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      _StatusChip(status: args.status),
                      const Spacer(),
                      Text(
                        DateFormat.yMMMd().add_jm().format(args.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(args.title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  Text(args.description, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 24),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value:
                        '${args.latitude.toStringAsFixed(6)}, ${args.longitude.toStringAsFixed(6)}',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    if (args.imageUrl != null && args.imageUrl!.isNotEmpty) {
      return SizedBox(
        width: double.infinity,
        height: 280,
        child: Image.network(
          args.imageUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imagePlaceholder(context),
        ),
      );
    }

    if (args.imagePath.isNotEmpty) {
      final file = File(args.imagePath);
      if (file.existsSync()) {
        return SizedBox(
          width: double.infinity,
          height: 280,
          child: Image.file(file, fit: BoxFit.cover),
        );
      }
    }

    return _imagePlaceholder(context);
  }

  Widget _imagePlaceholder(BuildContext context) {
    return Container(
      height: 200,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.outline,
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _Chip({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foregroundColor,
            ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      'open' => (Colors.red.shade50, Colors.red.shade700),
      'in_progress' => (Colors.amber.shade50, Colors.amber.shade800),
      'resolved' => (Colors.green.shade50, Colors.green.shade700),
      _ => (Colors.grey.shade100, Colors.grey.shade700),
    };

    final label = switch (status) {
      'in_progress' => 'In Progress',
      _ => status[0].toUpperCase() + status.substring(1),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.outline),
        const SizedBox(width: 8),
        Text('$label: ', style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        )),
        Expanded(
          child: Text(value, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}
