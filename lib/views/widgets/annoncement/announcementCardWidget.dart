import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../models/annoncement/annoncementModal.dart';
import '../../../utils/appTheme.dart';
import '../../../utils/app_constants.dart';
import '../../../viewModels/format/formatNumberViewModel.dart';
import '../../screens/annonce/announcementDetailPage.dart';

class AnnouncementCard extends StatelessWidget {
  final Announcement announcement;
  final String userToken;

  const AnnouncementCard({
    super.key,
    required this.announcement,
    required this.userToken,
  });

  @override
  Widget build(BuildContext context) {
    final formatViewModel = Get.find<FormatNumberViewModel>();
    final property = announcement.property;
    final formattedPrice = formatViewModel.formatPrice(
      announcement.propertyPrice.toInt(),
    );
    final formattedDate = DateFormat(
      'dd/MM/yyyy',
    ).format(announcement.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Get.to(
            () => AnnouncementDetailPage(
              announcementId: announcement.announcementId,
              userToken: userToken,
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 3 / 2,
                    child:
                        property.propertyPhotos.isNotEmpty
                            ? Image.network(
                              (() {
                                final name =
                                    property
                                        .propertyPhotos[0]
                                        .propertyPhotoName;
                                if (name.startsWith('http')) return name;
                                return "${Config.imgUrl}/${name.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '')}";
                              })(),
                              fit: BoxFit.cover,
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
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.15),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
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
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(
                          announcement.announcementStatusID,
                        ).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getStatusColor(
                            announcement.announcementStatusID,
                          ).withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        _getStatusText(announcement.announcementStatusID),
                        style: TextStyle(
                          color: _getStatusColor(
                            announcement.announcementStatusID,
                          ),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$formattedPrice FCFA",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.color.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.color.primaryColor.withValues(
                            alpha: 0.08,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.color.primaryColor.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                        child: Text(
                          announcement.announcementType.announcementTypeName,
                          style: TextStyle(
                            color: AppTheme.color.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "${property.propertyType.propertyTypeName} • ${property.ville.villeName}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildFeature(Icons.bed, "${property.bedroom} Ch."),
                      _buildFeature(Icons.bathtub, "${property.bathroom} SdB"),
                      _buildFeature(
                        Icons.square_foot,
                        "${property.propertyArea} m²",
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Publiée le $formattedDate",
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

  Widget _buildFeature(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        ],
      ),
    );
  }

  Color _getStatusColor(int statusId) {
    switch (statusId) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.blue;
      case 4:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(int statusId) {
    switch (statusId) {
      case 1:
        return "Active";
      case 2:
        return "En attente";
      case 3:
        return "Vendue/Louée";
      case 4:
        return "Suspendue";
      default:
        return "Inconnu";
    }
  }
}
