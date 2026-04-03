import 'package:flutter/material.dart';
import '../../core/attendance_helpers.dart';
import '../../core/date_fmt.dart';
import '../../core/live_monitor_service.dart';
import '../../core/session.dart';
import '../../core/theme.dart';
import '../widgets/avatar.dart';
import '../widgets/pill.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/attendance_repository_impl.dart';
import '../widgets/score_pill.dart';
import '../../domain/entities/attendance_day.dart';

class ScHomeScreen extends StatefulWidget {
  final String agentName;
  final String shop;
  final String region;
  final int agentId;

  const ScHomeScreen({
    super.key,
    required this.agentName,
    required this.shop,
    required this.region,
    required this.agentId,
  });

  @override
  State<ScHomeScreen> createState() => _ScHomeScreenState();
}

class _ScHomeScreenState extends State<ScHomeScreen> {
  final _agentRepo = AgentRepositoryImpl();
  final _attRepo = AttendanceRepositoryImpl();
  String _tab = 'home';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: const LinearGradient(
                  colors: [AppColors.accent, Color(0xFFDC2626)],
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'S',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MKOPA Attendance Tracker',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    'StockTrack',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: AppColors.border),
              color: Colors.transparent,
            ),
            child: Text(
              'Stock Controller',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, size: 20),
            onPressed: () {
              LiveMonitorService.stop();
              AppSession.logout();
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
              children: [
                Avatar(name: widget.agentName, size: 46),
                const SizedBox(width: 14),
                FutureBuilder(
                  future: _agentRepo.getByName(widget.agentName),
                  builder: (context, snapshot) {
                    final tl = snapshot.data?.tl ?? 'TL';
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.agentName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          '${widget.shop} · ${widget.region}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSub,
                          ),
                        ),
                        Text(
                          'TL: $tl',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
              const SizedBox(height: 22),
              FutureBuilder(
                future: Future.wait([
                  _attRepo.getTodayForAgent(widget.agentId),
                  _attRepo.getAttendanceForAgent(widget.agentId),
                ]),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final todayRec = snap.data![0] as AttendanceDay?;
                  final days = snap.data![1] as List<AttendanceDay>;
                  final last7 = days.length > 7
                      ? days.sublist(days.length - 7)
                      : days;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Builder(
                        builder: (context) {
                          final status = todayRec?.status ?? 'present';
                          final pillColor = statusColor(status);
                          final pillLabel = statusLabel(status);
                          final showScore = todayRec?.score != null;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(14),
                          border: Border(
                            left: BorderSide(color: pillColor, width: 4),
                            top: const BorderSide(color: AppColors.border),
                            right: const BorderSide(color: AppColors.border),
                            bottom: const BorderSide(color: AppColors.border),
                          ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'TODAY',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.14,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Pill(label: pillLabel, color: pillColor),
                                      Text(
                                        todayRec?.checkin != null
                                            ? 'Checked in: ${todayRec!.checkin}'
                                            : 'Not yet checked in',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      if (todayRec?.checkout != null)
                                        Text(
                                          ' · Out ${todayRec!.checkout}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (showScore)
                                  ScorePill(score: todayRec!.score!),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/checkin',
                              arguments: {
                                'name': widget.agentName,
                                'shop': widget.shop,
                                'region': widget.region,
                                'agentId': widget.agentId,
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            '📍 Check In / Out',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/leave',
                              arguments: {
                                'name': widget.agentName,
                                'agentId': widget.agentId,
                              },
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: AppColors.surface,
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            '🗓 Apply for Leave',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'MY 7-DAY RECORD',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.14,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ListView.builder(
                        itemCount: last7.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final rec = last7[index];
                          final c = statusColor(rec.status);
                          final sub = rec.status == 'leave'
                              ? (rec.leaveType ?? 'On Leave')
                              : (rec.checkin != null
                                  ? 'In ${rec.checkin}${rec.checkout != null ? " · Out ${rec.checkout}" : ""}'
                                  : '');
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border(
                                left: BorderSide(color: c, width: 3),
                                top: const BorderSide(color: AppColors.border),
                                right:
                                    const BorderSide(color: AppColors.border),
                                bottom:
                                    const BorderSide(color: AppColors.border),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      shortDateFromIso(rec.dateIso),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      sub,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    Pill(
                                      label: statusLabel(rec.status),
                                      color: c,
                                    ),
                                    if (rec.score != null) ...[
                                      const SizedBox(width: 6),
                                      ScorePill(score: rec.score!),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _tab = 'home';
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'HOME',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: _tab == 'home'
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: _tab == 'home'
                          ? AppColors.accent
                          : AppColors.muted,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _tab = 'leave';
                  });
                  Navigator.pushNamed(
                    context,
                    '/leave',
                    arguments: {
                      'name': widget.agentName,
                      'agentId': widget.agentId,
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'MY LEAVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: _tab == 'leave'
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: _tab == 'leave'
                          ? AppColors.accent
                          : AppColors.muted,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

