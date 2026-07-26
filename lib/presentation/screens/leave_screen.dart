import 'package:flutter/material.dart';
import '../widgets/modal.dart';
import '../widgets/finput.dart';
import '../../core/theme.dart';
import '../../data/agent_repository_impl.dart';
import '../../data/audit_repository_impl.dart';
import '../../data/leave_repository_impl.dart';
import '../../domain/entities/leave.dart';
import '../../domain/entities/agent.dart';
import '../widgets/card.dart';
import '../widgets/pill.dart';
import '../widgets/section_title.dart';

class LeaveScreen extends StatefulWidget {
  final String agentName;
  final int agentId;

  const LeaveScreen({
    required this.agentName,
    required this.agentId,
    super.key,
  });

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  String type = 'AL';
  String from = '';
  String to = '';
  String reason = '';
  String cover = '';
  bool submitted = false;
  final Map<String, int> balances = {'AL': 21, 'SL': 10, 'ML': 42};
  bool showForm = false;
  final _leaveRepo = LeaveRepositoryImpl();
  final _audit = AuditRepositoryImpl();
  final _agents = AgentRepositoryImpl();
  Agent? _agent;

  @override
  void initState() {
    super.initState();
    _agents.getAgentById(widget.agentId).then((a) {
      if (!mounted) return;
      setState(() {
        _agent = a;
      });
    });
  }

  String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 1),
      lastDate: DateTime(initial.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.accent,
              surface: AppColors.card,
            ),
            dialogTheme: DialogThemeData(backgroundColor: AppColors.card),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        from = _iso(picked);
      } else {
        to = _iso(picked);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('My Leave'),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle('Leave balances'),
                const SizedBox(height: 6),
                Text(
                  'Plan time away and keep store cover visible.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSub),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _balanceCard(
                      'Annual',
                      'AL',
                      balances['AL']!,
                      AppColors.green,
                    ),
                    const SizedBox(width: 10),
                    _balanceCard(
                      'Sick',
                      'SL',
                      balances['SL']!,
                      AppColors.yellow,
                    ),
                    const SizedBox(width: 10),
                    _balanceCard(
                      'Maternity',
                      'ML',
                      balances['ML']!,
                      AppColors.blue,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        showForm = true;
                        submitted = false;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Apply for leave'),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionTitle('Leave history'),
                const SizedBox(height: 12),
                FutureBuilder(
                  future: _leaveRepo.getLeavesForAgent(widget.agentId),
                  builder: (context, snap) {
                    if (!snap.hasData) {
                      return const SizedBox.shrink();
                    }
                    final list = snap.data!;
                    if (list.isEmpty) {
                      return Text(
                        'No leave history yet.',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      );
                    }
                    return Column(
                      children: list.map((r) {
                        final col = r.status == 'approved'
                            ? AppColors.green
                            : r.status == 'pending'
                            ? AppColors.yellow
                            : AppColors.red;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${r.type} · ${r.from} → ${r.to}',
                                        style: TextStyle(
                                          color: AppColors.text,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        r.reason,
                                        style: TextStyle(
                                          color: AppColors.textSub,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Pill(label: r.status, color: col),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          if (showForm)
            Center(
              child: AppModal(
                onClose: () {
                  setState(() {
                    showForm = false;
                    submitted = false;
                  });
                },
                child: submitted ? _buildSubmitted() : _buildForm(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () async {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                    return;
                  }
                  final agent = _agent;
                  if (agent == null) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/sc-home',
                    (route) => false,
                    arguments: {
                      'name': agent.name,
                      'shop': agent.shop,
                      'region': agent.region,
                      'agentId': agent.id,
                    },
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'HOME',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.muted,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () {},
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'MY LEAVE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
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

  Widget _balanceCard(String label, String code, int days, Color color) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$days',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: AppColors.textSub),
            ),
            const SizedBox(height: 6),
            Text(
              code,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitted() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.assignment_turned_in, color: AppColors.green, size: 46),
        const SizedBox(height: 10),
        Text(
          'Leave Submitted',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: AppColors.green,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$type · $from → $to\nPending TL approval',
          style: TextStyle(fontSize: 12, color: AppColors.textSub),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () {
            setState(() {
              showForm = false;
              submitted = false;
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.text,
          ),
          child: const Text('Done'),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionTitle('Apply for Leave'),
        const SizedBox(height: 14),
        Row(
          children: ['AL', 'SL', 'ML'].map((t) {
            return Expanded(
              child: ElevatedButton(
                onPressed: () => setState(() => type = t),
                style: ElevatedButton.styleFrom(
                  backgroundColor: type == t
                      ? AppColors.accent
                      : AppColors.surface,
                  foregroundColor: type == t ? Colors.white : AppColors.textSub,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  side: BorderSide(
                    color: type == t ? AppColors.accent : AppColors.border,
                    width: 1.5,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    t == 'AL'
                        ? 'Annual'
                        : t == 'SL'
                        ? 'Sick'
                        : 'Maternity',
                    softWrap: false,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          child: Column(
            children: [
              Text(
                '${balances[type]}',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.blue,
                ),
              ),
              Text(
                '$type days remaining',
                style: TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FInput(
          label: 'From Date',
          value: from,
          onChanged: (v) => setState(() => from = v),
          type: TextInputType.datetime,
          placeholder: 'dd/mm/yyyy',
          readOnly: true,
          onTap: () => _pickDate(isFrom: true),
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        FInput(
          label: 'To Date',
          value: to,
          onChanged: (v) => setState(() => to = v),
          type: TextInputType.datetime,
          placeholder: 'dd/mm/yyyy',
          readOnly: true,
          onTap: () => _pickDate(isFrom: false),
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        FInput(
          label: 'Cover Person',
          value: cover,
          onChanged: (v) => setState(() => cover = v),
          placeholder: 'Who covers your shop?',
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FInput(
                label: 'Reason',
                value: reason,
                onChanged: (v) => setState(() => reason = v),
                placeholder: 'Why do you need leave?',
                maxLines: 2,
              ),
            ],
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              final ag = await _agents.getAgentById(widget.agentId);
              await _leaveRepo.submitLeave(
                Leave(
                  id: 0,
                  agentId: widget.agentId,
                  agentName: widget.agentName,
                  type: type,
                  from: from,
                  to: to,
                  reason: reason,
                  status: 'pending',
                  tl: ag?.tl ?? '',
                  cover: cover,
                ),
              );
              await _audit.add(
                '${widget.agentName} submitted $type leave',
                widget.agentName,
              );
              if (mounted) setState(() => submitted = true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit Leave Request'),
          ),
        ),
      ],
    );
  }
}
