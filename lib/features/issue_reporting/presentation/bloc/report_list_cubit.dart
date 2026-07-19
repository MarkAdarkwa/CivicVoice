import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import '../../data/models/cached_report_model.dart';
import '../../domain/entities/map_report_entity.dart';
import '../../domain/entities/report_entity.dart';
import '../../domain/repository/report_repository.dart';

class ReportListState {
  final List<ReportEntity> reports;
  final List<MapReportEntity> mapReports;
  final int pendingSyncCount;
  final bool isLoading;
  final bool isMapLoading;
  final String? error;

  const ReportListState({
    this.reports = const [],
    this.mapReports = const [],
    this.pendingSyncCount = 0,
    this.isLoading = false,
    this.isMapLoading = false,
    this.error,
  });

  ReportListState copyWith({
    List<ReportEntity>? reports,
    List<MapReportEntity>? mapReports,
    int? pendingSyncCount,
    bool? isLoading,
    bool? isMapLoading,
    String? error,
  }) {
    return ReportListState(
      reports: reports ?? this.reports,
      mapReports: mapReports ?? this.mapReports,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      isLoading: isLoading ?? this.isLoading,
      isMapLoading: isMapLoading ?? this.isMapLoading,
      error: error,
    );
  }
}

class ReportListCubit extends Cubit<ReportListState> {
  final ReportRepository _repository;
  final Box<CachedReportModel> _reportBox;

  ReportListCubit(this._repository, this._reportBox)
      : super(const ReportListState());

  Future<void> loadReports() async {
    emit(state.copyWith(isLoading: true, error: null));

    final reports = await _repository.fetchReports();
    final pendingCount = _reportBox.length;

    emit(state.copyWith(
      reports: reports,
      pendingSyncCount: pendingCount,
      isLoading: false,
    ));
  }

  Future<void> loadMapReports({
    double? minLng,
    double? minLat,
    double? maxLng,
    double? maxLat,
  }) async {
    emit(state.copyWith(isMapLoading: true));

    final mapReports = await _repository.fetchMapReports(
      minLng: minLng,
      minLat: minLat,
      maxLng: maxLng,
      maxLat: maxLat,
    );
    final pendingCount = _reportBox.length;

    emit(state.copyWith(
      mapReports: mapReports,
      pendingSyncCount: pendingCount,
      isMapLoading: false,
    ));
  }

  Future<void> syncAndReload() async {
    final synced = await _repository.syncCachedReports();
    if (synced > 0) {
      await loadReports();
      await loadMapReports();
    } else {
      emit(state.copyWith(pendingSyncCount: _reportBox.length));
    }
  }
}
