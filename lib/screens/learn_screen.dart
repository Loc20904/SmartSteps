import 'package:smartsteps/widgets/tab_columns.dart';
import 'dart:async';

import 'package:smartsteps/models/lesson_journey.dart';
import 'package:smartsteps/screens/report/journey_header.dart';
import 'package:flutter/material.dart';
import 'package:smartsteps/models/parent_report.dart';
import 'package:smartsteps/screens/report/report_cards.dart';
import 'package:smartsteps/screens/report/report_header.dart';
import 'package:smartsteps/services/local_profile_storage.dart';
import 'package:smartsteps/services/situation_service.dart';
import 'package:smartsteps/theme/duo_theme.dart';
import 'package:smartsteps/view_models/parent_report_view_model.dart';

class ParentReportPage extends StatefulWidget {
  const ParentReportPage({
    super.key,
    required this.situationService,
    required this.profileStorage,
    required this.isActive,
    required this.journey,
    this.onStartLesson,
  });

  final SituationService situationService;
  final LocalProfileStorage profileStorage;
  final bool isActive;
  final LessonJourney journey;
  final void Function(int situationId, int islandId)? onStartLesson;

  @override
  State<ParentReportPage> createState() => _ParentReportPageState();
}

class _ParentReportPageState extends State<ParentReportPage> {
  late ParentReportViewModel _report;
  int _activeSubTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _report = ParentReportViewModel(
      widget.situationService,
      widget.profileStorage,
    );
    if (widget.isActive && widget.journey.catalog.isNotEmpty) {
      unawaited(_load());
    }
  }

  @override
  void didUpdateWidget(covariant ParentReportPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.situationService != widget.situationService ||
        oldWidget.profileStorage != widget.profileStorage) {
      _report.dispose();
      _report = ParentReportViewModel(
        widget.situationService,
        widget.profileStorage,
      );
    }
    if (widget.isActive && widget.journey.catalog.isNotEmpty) {
      unawaited(_load());
    }
  }

  Future<void> _load({bool force = false}) => _report.load(
    widget.journey.steps.map((lesson) => lesson.situationId),
    force: force,
  );

  @override
  void dispose() {
    _report.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _report,
    builder: (context, _) => _buildReport(context),
  );

  Widget _buildReport(BuildContext context) {
    final displayEntries = _report.entries;
    final focusEntry = displayEntries.isEmpty
        ? null
        : preferredFocusEntry(displayEntries);
    final isInitialLoading = _report.isInitialLoading;

    return ColoredBox(
      color: DuoColors.background,
      child: SafeArea(
        bottom: false,
        child: isInitialLoading
            ? const ParentReportLoadingView()
            : RefreshIndicator(
                color: DuoColors.success,
                onRefresh: () => _load(force: true),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final horizontalPadding = constraints.maxWidth > 520
                        ? 24.0
                        : 18.0;

                    return ListView(
                      key: const ValueKey('parent-report-page'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        16,
                        horizontalPadding,
                        24,
                      ),
                      children: [
                        TabColumns(
                          leading: [
                            JourneyHeader(
                              journey: widget.journey,
                              childName: displayChildName(_report.profile),
                              points: displayEntries.fold<int>(
                                0,
                                (sum, e) => sum + e.points,
                              ),
                              onStart: widget.onStartLesson,
                            ),
                            const SizedBox(height: 18),
                            if (_report.error != null) ...[
                              ReportNotice(message: _report.error!),
                              const SizedBox(height: 16),
                            ],
                            if (_report.error != null)
                              TextButton.icon(
                                onPressed: () => _load(force: true),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Tải lại báo cáo'),
                              ),
                          ],
                          details: [
                            if (focusEntry != null) ...[
                              ParentReportSegmentedControl(
                                selectedIndex: _activeSubTabIndex,
                                onChanged: (index) {
                                  setState(() {
                                    _activeSubTabIndex = index;
                                  });
                                },
                              ),
                              const SizedBox(height: 18),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                                child: _activeSubTabIndex == 0
                                    ? Column(
                                        key: const ValueKey('tab-progress'),
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          MascotInsightCard(
                                            focusEntry: focusEntry,
                                          ),
                                          const SizedBox(height: 16),
                                          SkillScoreListCard(
                                            entries: displayEntries,
                                          ),
                                        ],
                                      )
                                    : Column(
                                        key: const ValueKey('tab-practice'),
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          ForgottenFocusCard(
                                            focusEntry: focusEntry,
                                          ),
                                          const SizedBox(height: 16),
                                          if (widget.journey.next != null)
                                            NextLessonSuggestionCard(
                                              nextId: widget
                                                  .journey
                                                  .next!
                                                  .situationId,

                                              entries: displayEntries,
                                              onStartLesson:
                                                  widget.onStartLesson,
                                            ),
                                        ],
                                      ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }
}
