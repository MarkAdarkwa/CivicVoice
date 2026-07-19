import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/location_service.dart';
import '../../../../core/services/media_service.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repository/report_repository.dart';
import 'report_event.dart';
import 'report_state.dart';

class ReportBloc extends Bloc<ReportEvent, ReportState> {
  final ReportRepository reportRepository;
  final LocationService locationService;
  final MediaService mediaService;

  ReportBloc({
    required this.reportRepository,
    required this.locationService,
    required this.mediaService,
  }) : super(const ReportInitial()) {
    on<CaptureImageRequested>(_onCaptureImage);
    on<LocationRequested>(_onLocationRequested);
    on<SubmitReportRequested>(_onSubmitReport);
    on<ResetReport>(_onReset);
  }

  Future<void> _onCaptureImage(
    CaptureImageRequested event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ImageCaptureInProgress());
    try {
      final image = await mediaService.captureAndCompressImage();
      if (image == null) {
        emit(const ImageCaptureFailed(message: 'Camera cancelled.'));
        return;
      }
      emit(ImageCaptured(imagePath: image.path));
    } catch (e) {
      emit(ImageCaptureFailed(message: e.toString()));
    }
  }

  Future<void> _onLocationRequested(
    LocationRequested event,
    Emitter<ReportState> emit,
  ) async {
    emit(const LocationAcquiring());
    try {
      final position = await locationService.getCurrentLocation();
      emit(LocationAcquired(
        latitude: position.latitude,
        longitude: position.longitude,
      ));
    } catch (e) {
      emit(LocationFailed(message: e.toString()));
    }
  }

  Future<void> _onSubmitReport(
    SubmitReportRequested event,
    Emitter<ReportState> emit,
  ) async {
    emit(const ReportUploading());
    try {
      final entity = ReportEntity(
        title: event.title,
        description: event.description,
        category: event.category,
        latitude: event.latitude,
        longitude: event.longitude,
        localImagePath: event.imagePath,
      );

      final result = await reportRepository.submitReport(entity);

      if (result == 'offline') {
        emit(const ReportSavedOffline(
          message: 'No connection. Report saved locally and will sync later.',
        ));
      } else {
        emit(const ReportUploadSuccess(
          message: 'Report submitted successfully!',
        ));
      }
    } catch (e) {
      emit(ReportUploadFailure(errorMessage: e.toString()));
    }
  }

  void _onReset(ResetReport event, Emitter<ReportState> emit) {
    emit(const ReportInitial());
  }
}
