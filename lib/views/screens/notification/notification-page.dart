import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:minchapro/utils/appTheme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/app_constants.dart';
import '../annonce/announcementDetailPage.dart';
import 'notification-item.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool isLoading = true;
  String? error;
  List<Map<String, dynamic>> items = const [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('accountToken');
      if (token == null || token.isEmpty) {
        setState(() {
          items = const [];
          error = 'Connexion requise';
          isLoading = false;
        });
        return;
      }

      final url = Uri.parse(
        '${Config.apiUrl}api/notification/getmy-notification',
      );
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-access-token': token,
          'Accept': 'application/json',
        },
      );

      final decoded = jsonDecode(response.body);
      if (response.statusCode != 200) {
        final msg =
            decoded is Map<String, dynamic>
                ? (decoded['message'] ?? 'Erreur')
                : 'Erreur';
        throw Exception(msg);
      }

      final List<dynamic> raw =
          decoded is Map<String, dynamic>
              ? (decoded['notification'] as List?) ?? const <dynamic>[]
              : const <dynamic>[];

      setState(() {
        items = raw.whereType<Map<String, dynamic>>().toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        items = const [];
        error = e.toString();
        isLoading = false;
      });
    }
  }

  IconData _iconForType(String type) {
    final t = type.toLowerCase();
    if (t.contains('announcement')) return Icons.announcement;
    if (t.contains('security')) return Icons.warning;
    if (t.contains('promo')) return Icons.local_offer;
    return Icons.notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: AppTheme.color.whithColor),
        backgroundColor: AppTheme.color.primaryColor,
      ),
      body: RefreshIndicator(
        color: AppTheme.color.primaryColor,
        onRefresh: _fetch,
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : (error != null)
                ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 24),
                    Center(
                      child: Text(error!, style: const TextStyle(fontSize: 14)),
                    ),
                  ],
                )
                : (items.isEmpty)
                ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 24),
                    Center(child: Text('Aucune notification')),
                  ],
                )
                : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final n = items[index];
                    final title = (n['title'] ?? 'MINCHA PRO').toString();
                    final body = (n['body'] ?? '').toString();
                    final type = (n['type'] ?? '').toString();
                    final createdAt = (n['createdAt'] ?? '').toString();

                    // Tenter de récupérer l'ID de l'annonce si le type correspond
                    int? announcementId;
                    if (type.toLowerCase().contains('announcement')) {
                      // On cherche l'ID dans plusieurs endroits possibles du JSON
                      final data = n['data'];
                      if (data is Map<String, dynamic>) {
                        announcementId = int.tryParse(
                          (data['announcementId'] ??
                                  data['announcement_id'] ??
                                  '')
                              .toString(),
                        );
                      } else if (n['announcementId'] != null) {
                        announcementId = int.tryParse(
                          n['announcementId'].toString(),
                        );
                      } else if (n['announcement_id'] != null) {
                        announcementId = int.tryParse(
                          n['announcement_id'].toString(),
                        );
                      }
                    }

                    return NotificationItem(
                      icon: _iconForType(type),
                      title: title,
                      description: body,
                      timestamp: createdAt,
                      onTap:
                          announcementId != null
                              ? () async {
                                final prefs =
                                    await SharedPreferences.getInstance();
                                final userToken =
                                    prefs.getString('userToken') ?? '';
                                if (mounted) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => AnnouncementDetailPage(
                                            announcementId: announcementId!,
                                            userToken: userToken,
                                          ),
                                    ),
                                  );
                                }
                              }
                              : null,
                    );
                  },
                ),
      ),
    );
  }
}
