import 'package:equatable/equatable.dart';

sealed class ReportEvent extends Equatable {
  const ReportEvent();

  @override
  List<Object?> get props => [];
}

class CaptureImageRequested extends ReportEvent {
  const CaptureImageRequested();
}

class LocationRequested extends ReportEvent {
  const LocationRequested();
}

class SubmitReportRequested extends ReportEvent {
  final String title;
  final String description;
  final String category;
  final String imagePath;
  final double latitude;
  final double longitude;

  const SubmitReportRequested({
    required this.title,
    required this.description,
    required this.category,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [title, description, category, imagePath, latitude, longitude];
}

class ResetReport extends ReportEvent {
  const ResetReport();
}
