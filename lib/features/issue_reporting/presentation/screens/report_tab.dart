import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/location_service.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_list_cubit.dart';
import '../bloc/report_state.dart';

const _categories = [
  'Pothole',
  'Broken Streetlight',
  'Graffiti',
  'Flooding',
  'Damaged Sign',
  'Fallen Tree',
  'Broken Sidewalk',
  'Other',
];

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ReportBloc>(),
      child: const _ReportPageView(),
    );
  }
}

class _ReportPageView extends StatefulWidget {
  const _ReportPageView();

  @override
  State<_ReportPageView> createState() => _ReportPageViewState();
}

class _ReportPageViewState extends State<_ReportPageView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = _categories.first;
  String? _imagePath;
  double? _latitude;
  double? _longitude;
  bool _fetchingLocation = true;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      final position = await sl<LocationService>().getCurrentLocation();
      if (mounted) {
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _fetchingLocation = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _fetchingLocation = false);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture a photo first.')),
      );
      return;
    }
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Waiting for location. Please try again.')),
      );
      return;
    }

    context.read<ReportBloc>().add(SubmitReportRequested(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _selectedCategory,
          imagePath: _imagePath!,
          latitude: _latitude!,
          longitude: _longitude!,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report an Issue'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocListener<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state is ImageCaptured) {
            setState(() => _imagePath = state.imagePath);
          } else if (state is LocationAcquired) {
            setState(() {
              _latitude = state.latitude;
              _longitude = state.longitude;
            });
          } else if (state is LocationFailed) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Location error: ${state.message}')),
            );
          } else if (state is ReportUploadSuccess) {
            sl<ReportListCubit>().loadReports();
            _showSuccessDialog(online: true);
          } else if (state is ReportSavedOffline) {
            sl<ReportListCubit>().loadReports();
            _showSuccessDialog(online: false);
          } else if (state is ReportUploadFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Help improve your community by reporting local problems.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                ),
                const SizedBox(height: 24),
                _buildImageSection(),
                const SizedBox(height: 16),
                _buildLocationChip(),
                const SizedBox(height: 16),
                _buildCategoryDropdown(),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Brief summary of the issue',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the issue in detail',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Description is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                BlocBuilder<ReportBloc, ReportState>(
                  builder: (context, state) {
                    final isLoading = state is ReportUploading;
                    return FilledButton.icon(
                      onPressed: isLoading ? null : _submit,
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: Text(isLoading ? 'Submitting...' : 'Submit Report'),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog({required bool online}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: online ? Colors.green.shade50 : Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  online ? Icons.check_circle : Icons.cloud_off,
                  size: 40,
                  color: online ? Colors.green.shade600 : Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                online ? 'Report Submitted!' : 'Saved Offline',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                online
                    ? 'Thanks for helping improve your community. Your report is now visible to others.'
                    : 'Your report has been saved and will be uploaded when you\'re back online.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/');
                },
                child: const Text('Back to Map'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildImageSection() {
    if (_imagePath != null) {
      final file = File(_imagePath!);
      return GestureDetector(
        onTap: () =>
            context.read<ReportBloc>().add(const CaptureImageRequested()),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 200,
                child: Image.file(file, fit: BoxFit.cover),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.camera_alt, size: 16, color: Colors.white),
                      SizedBox(width: 4),
                      Text('Retake', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        final isCapturing = state is ImageCaptureInProgress;
        return OutlinedButton.icon(
          onPressed: isCapturing
              ? null
              : () => context.read<ReportBloc>().add(const CaptureImageRequested()),
          icon: isCapturing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.camera_alt),
          label: Text(isCapturing ? 'Opening camera...' : 'Capture Photo'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 120),
          ),
        );
      },
    );
  }

  Widget _buildLocationChip() {
    if (_fetchingLocation) {
      return const Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text('Getting location...'),
        ],
      );
    }

    if (_latitude != null && _longitude != null) {
      return Row(
        children: [
          Icon(Icons.location_on, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 4),
          Text(
            '${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Spacer(),
          TextButton(
            onPressed: _fetchLocation,
            child: const Text('Refresh'),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(Icons.location_off, size: 18, color: Theme.of(context).colorScheme.error),
        const SizedBox(width: 4),
        const Text('Location not available'),
        const Spacer(),
        TextButton(
          onPressed: _fetchLocation,
          child: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      decoration: const InputDecoration(
        labelText: 'Category',
      ),
      items: _categories
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedCategory = value);
        }
      },
    );
  }
}
