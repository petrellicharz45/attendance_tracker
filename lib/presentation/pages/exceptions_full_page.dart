import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/exception_repository_impl.dart';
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
            const SizedBox(height: 10),
            ...list.map((ex) => Card(
                  child: ListTile(
                    title:
                        Text(ex.scName, style: TextStyle(color: AppColors.text)),
                    subtitle: Text(
                      '${ex.shop} · ${ex.region} · ${ex.date} · ${ex.leftAt}',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                    trailing: ex.escalated
                        ? Pill(label: 'Escalated', color: AppColors.red)
                        : Pill(label: 'Observed', color: AppColors.yellow),
                  ),
                )),
          ],
        );
      },
    );
  }
}
