import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/exception_repository_impl.dart';
import '../widgets/card.dart';
import '../widgets/pill.dart';
import '../widgets/section_title.dart';

class ExceptionsFullPage extends StatefulWidget {
  const ExceptionsFullPage({super.key});

  @override
  State<ExceptionsFullPage> createState() => _ExceptionsFullPageState();
}

class _ExceptionsFullPageState extends State<ExceptionsFullPage> {
  final _repo = ExceptionRepositoryImpl();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _repo.getExceptions(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SectionTitle('Location Exceptions'),
            const SizedBox(height: 6),
            Text(
              'Flagged movement events and escalation history.',
              style: TextStyle(fontSize: 13, color: AppColors.textSub),
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              AppCard(
                child: Text(
                  'No exceptions recorded yet.',
                  style: TextStyle(color: AppColors.textSub),
                ),
              ),
            ...list.map(
              (ex) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              ex.scName,
                              style: TextStyle(
                                color: AppColors.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          ex.escalated
                              ? Pill(label: 'Escalated', color: AppColors.red)
                              : Pill(
                                  label: 'Observed',
                                  color: AppColors.yellow,
                                ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${ex.shop} · ${ex.region}',
                        style: TextStyle(
                          color: AppColors.textSub,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${ex.date} · Left ${ex.leftAt}${ex.returnedAt != null ? " · Returned ${ex.returnedAt}" : ""}',
                        style: TextStyle(
                          color: AppColors.textSub,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Max distance: ${ex.maxDistanceM}m${ex.durationMins != null ? " · ${ex.durationMins} min away" : ""}',
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                      if (ex.escalateReason != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          ex.escalateReason!,
                          style: TextStyle(
                            color: ex.escalated
                                ? AppColors.red
                                : AppColors.textSub,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
