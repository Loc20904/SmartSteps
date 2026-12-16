import 'package:flutter/foundation.dart';
import 'package:smartsteps/models/child_profile.dart';
import 'package:smartsteps/models/parent_report.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/situation_service.dart';

class ParentReportViewModel extends ChangeNotifier {
  ParentReportViewModel(this.catalog, this.storage);
  final SituationService catalog;
  final LocalProfileStorage storage;

  List<ParentReportEntry> _entries = const [];
  List<ParentReportEntry> get entries => _entries;
  ChildProfile? _profile;
  ChildProfile? get profile => _profile;
  String? _error;
  String? get error => _error;
  bool _closed = false;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool get isInitialLoading => _isLoading && !_hasLoaded;

  Future<void> load(Iterable<int> lessonIds, {bool force = false}) async {
    if (_closed || _isLoading || (!force && _hasLoaded)) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final profile = await storage.readProfile();
      if (_closed) return;
      final data = await _fetchReportEntries(profile, lessonIds);
      if (_closed) return;
      _profile = profile;
      _entries = List.unmodifiable(data);
      _error = data.isEmpty ? 'Chưa có dữ liệu báo cáo.' : null;
    } catch (error, stackTrace) {
      debugPrint('SmartSteps parent report failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      _error = _hasLoaded
          ? 'Chưa cập nhật được báo cáo.'
          : 'Chưa tải được tiến bộ của bé.';
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  Future<List<ParentReportEntry>> _fetchReportEntries(
    ChildProfile? profile,
    Iterable<int> lessonIds,
  ) async {
    final details = await Future.wait(
      lessonIds.map(catalog.getSituationDetail),
    );
    final progressBySituationId = {
      for (final progress in profile?.skillProgress ?? const <SkillProgress>[])
        progress.situationId: progress,
    };
    final entries =
        details
            .map(ParentReportEntry.fromDetail)
            .map(
              (entry) =>
                  entry.withProgress(progressBySituationId[entry.situationId]),
            )
            .where((entry) => entry.skillName.trim().isNotEmpty)
            .toList(growable: false)
          ..sort((a, b) {
            final islandCompare = a.islandId.compareTo(b.islandId);
            if (islandCompare != 0) {
              return islandCompare;
            }

            return a.situationOrder.compareTo(b.situationOrder);
          });

    return entries;
  }
}
