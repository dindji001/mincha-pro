import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/visite/visiteApiViewModel.dart';
import '../../../models/visite/visiteApiModel.dart';
import 'visiteDetailApiPage.dart';

class VisitesHistoryPage extends StatelessWidget {
  final String accountToken;
  const VisitesHistoryPage({super.key, required this.accountToken});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<VisiteApiViewModel>();
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.color.textColor,
        title: const Text(
          "Historique des visites",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: Obx(() {
        final visited = viewModel.visits.where((v) => v.isVisited).toList();
        if (visited.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 96,
                  width: 96,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.history,
                    size: 42,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Aucune visite dans l’historique",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }
        visited.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: visited.length,
          itemBuilder: (context, index) {
            final v = visited[index];
            final isFirst = index == 0;
            final prevDate = isFirst ? '' : visited[index - 1].visitDate;
            final needsHeader = isFirst || prevDate != v.visitDate;
            if (needsHeader) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateHeader(v.visitDate),
                  const SizedBox(height: 8),
                  _buildVisiteCard(context, v),
                ],
              );
            }
            return _buildVisiteCard(context, v);
          },
        );
      }),
    );
  }

  Widget _buildVisiteCard(BuildContext context, VisiteApi visite) {
    final statusColor = Colors.green;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => VisiteDetailApiPage(
                  visite: visite,
                  accountToken: accountToken,
                ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.color.primaryColorFiltre,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.home_work,
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visite.propertyTitle.isNotEmpty
                              ? visite.propertyTitle
                              : "Propriété",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _formatDateTime(
                                visite.visitDate,
                                visite.visitTime,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor),
                    ),
                    child: Text(
                      'Lu',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.place, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      "${visite.propertyAddress.isNotEmpty ? visite.propertyAddress : ''}${visite.propertyAddress.isNotEmpty && visite.propertyCity.isNotEmpty ? ', ' : ''}${visite.propertyCity}",
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateHeader(String date) {
    String text;
    try {
      final d = DateTime.parse('${date.trim()} 00:00:00');
      text = DateFormat('EEEE d MMMM', 'fr_FR').format(d);
    } catch (_) {
      text = date;
    }
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 4.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.grey,
        ),
      ),
    );
  }

  String _formatDateTime(String date, String time) {
    try {
      final cleanTime = time.replaceAll('h', ':');
      final dt = DateTime.parse('$date $cleanTime');
      return DateFormat('EEE d MMM • HH:mm', 'fr_FR').format(dt);
    } catch (_) {
      return '$date • $time';
    }
  }
}
