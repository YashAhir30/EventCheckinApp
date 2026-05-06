import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/event.dart';
import '../providers/event_provider.dart';
import '../widgets/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'checkin_screen.dart';
import 'logs_screen.dart';

/// Dashboard screen showing live attendance overview.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _getCrowdColor(CrowdLevel level) {
    switch (level) {
      case CrowdLevel.safe:
        return AppTheme.crowdSafe;
      case CrowdLevel.moderate:
        return AppTheme.crowdModerate;
      case CrowdLevel.full:
        return AppTheme.crowdFull;
    }
  }

  String _getCrowdLabel(CrowdLevel level) {
    switch (level) {
      case CrowdLevel.safe:
        return 'SAFE';
      case CrowdLevel.moderate:
        return 'MODERATE';
      case CrowdLevel.full:
        return 'FULL';
    }
  }

  String _getCrowdEmoji(CrowdLevel level) {
    switch (level) {
      case CrowdLevel.safe:
        return '🟢';
      case CrowdLevel.moderate:
        return '🟡';
      case CrowdLevel.full:
        return '🔴';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EventProvider>(
      builder: (context, provider, child) {
        final event = provider.selectedEvent;
        if (event == null) {
          return const Scaffold(
            body: Center(child: Text('No event selected')),
          );
        }

        final crowdColor = _getCrowdColor(event.crowdLevel);
        final crowdLabel = _getCrowdLabel(event.crowdLevel);
        final crowdEmoji = _getCrowdEmoji(event.crowdLevel);

        return Scaffold(
          body: Container(
            decoration:
                const BoxDecoration(gradient: AppTheme.backgroundGradient),
            child: SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // App Bar
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_ios_rounded,
                                  color: AppTheme.textPrimary),
                            ),
                            Expanded(
                              child: Text(
                                event.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 48),
                          ],
                        ),
                      ),

                      // Crowd Level Hero Card
                      GlassCard(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              '$crowdEmoji  Crowd Level',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Circular progress
                            SizedBox(
                              width: 160,
                              height: 160,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 160,
                                    height: 160,
                                    child: CircularProgressIndicator(
                                      value: event.occupancyPercentage
                                          .clamp(0.0, 1.0),
                                      strokeWidth: 12,
                                      backgroundColor:
                                          Colors.white.withOpacity(0.06),
                                      valueColor: AlwaysStoppedAnimation(
                                          crowdColor),
                                      strokeCap: StrokeCap.round,
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${(event.occupancyPercentage * 100).toInt()}%',
                                        style: TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.w800,
                                          color: crowdColor,
                                          letterSpacing: -1,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        crowdLabel,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: crowdColor,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            CrowdLevelBadge(
                              label: crowdLabel,
                              color: crowdColor,
                              percentage: event.occupancyPercentage,
                            ),
                          ],
                        ),
                      ),

                      // Stat cards
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                title: 'Total Capacity',
                                value: '${event.maxCapacity}',
                                icon: Icons.groups_rounded,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                title: 'Checked In',
                                value: '${event.checkedInCount}',
                                icon: Icons.how_to_reg_rounded,
                                color: AppTheme.successColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: StatCard(
                          title: 'Remaining Capacity',
                          value: '${event.remainingCapacity}',
                          icon: Icons.event_seat_rounded,
                          color: crowdColor,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Action Buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const CheckinScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.qr_code_scanner_rounded),
                                label: const Text('Check In Participant'),
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LogsScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.list_alt_rounded),
                                label: const Text('View Logs & Search'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
