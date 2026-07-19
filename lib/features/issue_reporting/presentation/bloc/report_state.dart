import 'package:equatable/equatable.dart';

sealed class ReportState extends Equatable {
  const ReportState();

  @override
  List<Object?> get props => [];
}

class ReportInitial extends ReportState {
  const ReportInitial();
}

class ImageCaptureInProgress extends ReportState {
  const ImageCaptureInProgress();
}

class ImageCaptured extends ReportState {
  final String imagePath;
  const ImageCaptured({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

class ImageCaptureFailed extends ReportState {
  final String message;
  const ImageCaptureFailed({required this.message});

  @override
  List<Object?> get props => [message];
}

class LocationAcquiring extends ReportState {
  const LocationAcquiring();
}

class LocationAcquired extends ReportState {
  final double latitude;
  final double longitude;
  const LocationAcquired({required this.latitude, required this.longitude});

  @override
  List<Object?> get props => [latitude, longitude];
}

class LocationFailed extends ReportState {
  final String message;
  const LocationFailed({required this.message});

  @override
  List<Object?> get props => [message];
}

class ReportUploading extends ReportState {
  const ReportUploading();
}

class ReportUploadSuccess extends ReportState {
  final String message;
  const ReportUploadSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class ReportSavedOffline extends ReportState {
  final String message;
  const ReportSavedOffline({required this.message});

  @override
  List<Object?> get props => [message];
}

class ReportUploadFailure extends ReportState {
  final String errorMessage;
  const ReportUploadFailure({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
