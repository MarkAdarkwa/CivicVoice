import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/issue_reporting/data/models/cached_report_model.dart';
import '../../features/issue_reporting/data/repositories/report_repository_impl.dart';
import '../../features/issue_reporting/domain/repository/report_repository.dart';
import '../../features/issue_reporting/presentation/bloc/report_bloc.dart';
import '../../features/issue_reporting/presentation/bloc/report_list_cubit.dart';
import '../config/app_config.dart';
import '../services/location_service.dart';
import '../services/media_service.dart';

final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  sl.registerLazySingleton<LocationService>(() => LocationService());
  sl.registerLazySingleton<MediaService>(() => MediaService());

  final reportBox = await Hive.openBox<CachedReportModel>('cached_reports');
  sl.registerSingleton<Box<CachedReportModel>>(reportBox);

  if (AppConfig.isSupabaseConfigured) {
    sl.registerLazySingleton<ReportRepository>(
      () => ReportRepositoryImpl(
        Supabase.instance.client,
        sl<Box<CachedReportModel>>(),
      ),
    );
  } else {
    sl.registerLazySingleton<ReportRepository>(
      () => OfflineOnlyReportRepository(sl<Box<CachedReportModel>>()),
    );
  }

  sl.registerFactory<ReportBloc>(
    () => ReportBloc(
      reportRepository: sl<ReportRepository>(),
      locationService: sl<LocationService>(),
      mediaService: sl<MediaService>(),
    ),
  );
  sl.registerFactory<ReportListCubit>(
    () => ReportListCubit(
      sl<ReportRepository>(),
      sl<Box<CachedReportModel>>(),
    ),
  );
}
