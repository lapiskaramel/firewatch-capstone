import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class PriorityScreen extends StatefulWidget {
  const PriorityScreen({super.key, this.onDetail});
  final VoidCallback? onDetail;

  @override
  State<PriorityScreen> createState() => _PriorityScreenState();
}

class _PriorityScreenState extends State<PriorityScreen> {
  String _filter = 'Semua';

  String _priorityTone(String p) =>
      p == 'Tinggi' ? 'red' : (p == 'Sedang' ? 'yellow' : 'green');

  String _statusTone(String s) =>
      s == 'Baru' ? 'blue' : (s == 'Selesai' ? 'green' : 'orange');

  @override
  Widget build(BuildContext context) {
    // Urut berdasarkan luas api terbesar, bukan suhu.
    final events = sampleEvents
        .where((e) => _filter == 'Semua' || e.status == _filter)
        .toList()
      ..sort((a, b) => b.area.compareTo(a.area));

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 14, 20, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Prioritas Kebakaran',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -0.3)),
              SizedBox(height: 2),
              Text('Diurutkan berdasarkan luas api',
                  style: TextStyle(fontSize: 11, color: AppColors.muted)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 7,
                children: [
                  for (final f in const ['Semua', 'Baru', 'Ditangani'])
                    ChoiceChip(
                      label: Text(f, style: TextStyle(
                        fontSize: 11,
                        color: _filter == f ? Colors.white : AppColors.ink,
                      )),
                      selected: _filter == f,
                      showCheckmark: false,
                      selectedColor: AppColors.ink,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.line),
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2ED),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.local_fire_department_outlined, size: 16, color: Color(0xFFA43A1C)),
                    SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Urutan respons',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFA43A1C))),
                          SizedBox(height: 2),
                          Text('Berdasarkan luas api terbesar, bukan suhu',
                              style: TextStyle(fontSize: 9, color: Color(0xFF8E5A4A))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < events.length; i++) ...[
                _EventCard(
                  rank: i + 1,
                  event: events[i],
                  priorityTone: _priorityTone(events[i].priority),
                  statusTone: _statusTone(events[i].status),
                  onTap: widget.onDetail,
                ),
                const SizedBox(height: 9),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.rank,
    required this.event,
    required this.priorityTone,
    required this.statusTone,
    this.onTap,
  });

  final int rank;
  final FireEvent event;
  final String priorityTone;
  final String statusTone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 25,
                height: 25,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: rank == 1 ? AppColors.red : const Color(0xFFF0F2F4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$rank',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: rank == 1 ? Colors.white : AppColors.ink,
                    )),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        StatusBadge('Prioritas ${event.priority}', tone: priorityTone),
                        const SizedBox(width: 5),
                        StatusBadge(event.status, tone: statusTone),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(event.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department_outlined, size: 16, color: AppColors.red),
                        const SizedBox(width: 5),
                        Text('${formatArea(event.area)} m²',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.red)),
                        const Spacer(),
                        const Icon(Icons.schedule, size: 13, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Text(event.time,
                            style: const TextStyle(fontSize: 9, color: AppColors.muted)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
