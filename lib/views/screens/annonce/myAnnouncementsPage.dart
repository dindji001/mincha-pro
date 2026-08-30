import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/annoncement/annoncementModal.dart';
import '../../../utils/appTheme.dart';
import '../../../viewModels/annoncement/myAnnouncementsViewModel.dart';
import '../../../viewModels/format/formatNumberViewModel.dart';
import '../../widgets/network/network_status_bar.dart';
import '../../widgets/annoncement/announcementCardWidget.dart';

class MyAnnouncementsPage extends StatefulWidget {
  final String userToken;

  const MyAnnouncementsPage({super.key, required this.userToken});

  @override
  State<MyAnnouncementsPage> createState() => _MyAnnouncementsPageState();
}

class _MyAnnouncementsPageState extends State<MyAnnouncementsPage> {
  late final MyAnnouncementsViewModel _viewModel;
  final FormatNumberViewModel _formatViewModel =
      Get.find<FormatNumberViewModel>();

  @override
  void initState() {
    super.initState();
    _viewModel = Get.put(MyAnnouncementsViewModel());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAnnouncements();
    });
  }

  Future<void> _loadAnnouncements() async {
    final prefs = await SharedPreferences.getInstance();
    final accountToken = prefs.getString('accountToken') ?? '';

    // Pour "Mes Annonces", on doit utiliser le token du compte pro (accountToken)
    // car c'est lui qui identifie le bailleur/agent sur le backend.
    final tokenToUse =
        accountToken.isNotEmpty ? accountToken : widget.userToken;

    print(
      "DEBUG: MyAnnouncementsPage - Chargement avec token: ${tokenToUse.substring(0, 10)}...",
    );
    await _viewModel.fetchMyAnnouncements(tokenToUse);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Annonces"),
        backgroundColor: AppTheme.color.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          const NetworkStatusBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadAnnouncements,
              child: GetX<MyAnnouncementsViewModel>(
                builder: (viewModel) {
                  if (viewModel.isLoading.value &&
                      viewModel.announcements.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (viewModel.errorMessage.isNotEmpty &&
                      viewModel.announcements.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Erreur: ${viewModel.errorMessage.value}",
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _loadAnnouncements,
                            child: const Text("Réessayer"),
                          ),
                        ],
                      ),
                    );
                  }

                  if (viewModel.announcements.isEmpty) {
                    return Center(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 60),
                            Icon(
                              Icons.announcement_outlined,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Vous n'avez pas encore d'annonces",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Créez une annonce à partir de vos biens immobiliers",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () {
                                Get.toNamed('/properties');
                              },
                              icon: const Icon(Icons.add),
                              label: const Text("Créer une annonce"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.color.primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextButton.icon(
                              onPressed: _loadAnnouncements,
                              icon: const Icon(Icons.refresh),
                              label: const Text("Actualiser"),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: viewModel.announcements.length,
                    itemBuilder: (context, index) {
                      final announcement = viewModel.announcements[index];
                      return _buildAnnouncementCard(announcement);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.toNamed('/properties');
        },
        backgroundColor: AppTheme.color.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildAnnouncementCard(Announcement announcement) {
    return AnnouncementCard(
      announcement: announcement,
      userToken: widget.userToken,
    );
  }
}
