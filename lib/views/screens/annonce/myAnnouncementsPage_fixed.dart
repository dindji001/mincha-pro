import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../models/annoncement/annoncementModal.dart';
import '../../../utils/appTheme.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/user_messages.dart';
import '../../../services/ui/error_service.dart';
import '../../../viewModels/annoncement/myAnnouncementsViewModel.dart';
import '../../../viewModels/format/formatNumberViewModel.dart';
import '../../widgets/network/network_status_bar.dart';
import 'announcementDetailPage.dart';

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
    await _viewModel.fetchMyAnnouncements(widget.userToken);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Annoncesdddd"),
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
                  if (viewModel.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (viewModel.errorMessage.isNotEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 80,
                              color: Colors.red.shade300,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              UserMessages.announcementsLoadError,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              UserMessages.announcementsLoadErrorDesc,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _loadAnnouncements,
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text("Réessayer"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppTheme.color.primaryColor,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    ErrorService.showUserFriendlyError(
                                      originalError:
                                          viewModel.errorMessage.value,
                                      onRetry: _loadAnnouncements,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.support_agent,
                                    size: 18,
                                  ),
                                  label: const Text("Aide"),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        AppTheme.color.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (viewModel.announcements.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppTheme.color.primaryColor.withValues(
                                  alpha: 0.1,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.home_work_outlined,
                                size: 60,
                                color: AppTheme.color.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              UserMessages.noAnnouncements,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              UserMessages.noAnnouncementsDesc,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 32),
                            ElevatedButton.icon(
                              onPressed: () {
                                Get.back();
                                Get.toNamed('/properties');
                              },
                              icon: const Icon(Icons.add_home, size: 20),
                              label: Text(UserMessages.createFirstAnnouncement),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.color.primaryColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: () {
                                Get.snackbar(
                                  'Astuce',
                                  'Ajoutez d\'abord vos biens immobiliers, puis créez des annonces pour les proposer à la location ou à la vente',
                                  icon: const Icon(
                                    Icons.lightbulb,
                                    color: Colors.white,
                                  ),
                                  backgroundColor: Colors.blue.withValues(
                                    alpha: 0.9,
                                  ),
                                  colorText: Colors.white,
                                  duration: const Duration(seconds: 6),
                                );
                              },
                              child: const Text('Comment ça marche ?'),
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
    final property = announcement.property;
    final String mainPhotoUrl =
        property.propertyPhotos.isNotEmpty
            ? (() {
              final name = property.propertyPhotos[0].propertyPhotoName;
              if (name.startsWith('http')) return name;
              return "${Config.imgUrl}/${name.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '')}";
            })()
            : "";

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Get.to(
            () => AnnouncementDetailPage(
              announcementId: announcement.announcementId,
              userToken: widget.userToken,
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child:
                        mainPhotoUrl.isNotEmpty
                            ? Image.network(
                              mainPhotoUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[200],
                                  child: const Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  ),
                                );
                              },
                            )
                            : Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: Icon(
                                  Icons.home_outlined,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Color(
                          _viewModel.getStatusColor(
                            announcement.announcementStatusID,
                          ),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _viewModel.getAnnouncementStatus(
                          announcement.announcementStatusID,
                        ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.color.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          announcement.announcementType.announcementTypeName,
                          style: TextStyle(
                            color: AppTheme.color.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        "Réf: ${announcement.announcementCode}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "${_formatViewModel.formatPrice(announcement.propertyPrice.toInt())} FCFA",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${property.propertyType.propertyTypeName} - ${property.ville.villeName}",
                    style: TextStyle(color: Colors.grey[700], fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.bed, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        "${property.bedroom}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.bathtub, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        "${property.bathroom}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.square_foot,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${property.propertyArea} m²",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Publié le ${DateFormat('dd/MM/yyyy').format(announcement.createdAt)}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.visibility,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${announcement.announcementView}",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
