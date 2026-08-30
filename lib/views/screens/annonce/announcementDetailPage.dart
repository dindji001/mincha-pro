import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/services.dart';
import '../../../models/annoncement/annoncementModal.dart';
import '../../../utils/appTheme.dart';
import '../../../utils/app_constants.dart';
import '../../../viewModels/annoncement/myAnnouncementsViewModel.dart';
import '../../../viewModels/format/formatNumberViewModel.dart';
import 'EditAnnouncementPage.dart';

class FullScreenVideoPlayer extends StatefulWidget {
  final String url;
  const FullScreenVideoPlayer({super.key, required this.url});

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(
      Uri.parse(widget.url),
    );
    await _videoPlayerController.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: false,
      aspectRatio: _videoPlayerController.value.aspectRatio,
      allowedScreenSleep: false,
      allowFullScreen: true,
      deviceOrientationsAfterFullScreen: [
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ],
      deviceOrientationsOnEnterFullScreen: [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ],
      placeholder: Container(color: Colors.black),
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.red,
        handleColor: Colors.red,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.white.withOpacity(0.5),
      ),
    );

    setState(() {
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child:
            _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Chewie(controller: _chewieController!),
      ),
    );
  }
}

class AnnouncementDetailPage extends StatefulWidget {
  final int announcementId;
  final String userToken;

  const AnnouncementDetailPage({
    super.key,
    required this.announcementId,
    required this.userToken,
  });

  @override
  State<AnnouncementDetailPage> createState() => _AnnouncementDetailPageState();
}

class _AnnouncementDetailPageState extends State<AnnouncementDetailPage>
    with SingleTickerProviderStateMixin {
  late final MyAnnouncementsViewModel _viewModel;
  final FormatNumberViewModel _formatViewModel =
      Get.find<FormatNumberViewModel>();
  late TabController _tabController;
  int _currentImageIndex = 0;

  bool _videoLoading = false;
  String? _videoError;
  String? _hlsUrl;
  String? _thumbUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _viewModel = Get.find<MyAnnouncementsViewModel>();
    // Charger les détails de l'annonce après l'initialisation du widget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAnnouncementDetails();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAnnouncementDetails() async {
    final prefs = await SharedPreferences.getInstance();
    final accountToken = prefs.getString('accountToken') ?? '';
    final userToken = prefs.getString('userToken') ?? '';
    await _viewModel.fetchAnnouncementByIdWithTokens(
      widget.announcementId,
      accountToken,
      userToken,
    );

    final announcement = _viewModel.selectedAnnouncement.value;
    if (announcement != null) {
      await _loadPropertyVideo(announcement.property.propertyId);
    }
  }

  Future<void> _loadPropertyVideo(int propertyId) async {
    setState(() {
      _videoLoading = true;
      _videoError = null;
    });

    try {
      final url = Uri.parse(
        '${Config.apiUrl}api/property/$propertyId/videos/public',
      );
      final res = await http.get(url).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      final data = jsonDecode(res.body);
      final videos =
          (data is Map<String, dynamic>)
              ? (data['videos'] as List? ?? [])
              : <dynamic>[];
      if (videos.isEmpty) {
        setState(() {
          _hlsUrl = null;
          _thumbUrl = null;
        });
        return;
      }

      final first = videos.first;
      if (first is Map) {
        setState(() {
          _hlsUrl = first['hlsMasterUrl']?.toString();
          _thumbUrl = first['thumbnailUrl']?.toString();
        });
      }
    } catch (e) {
      setState(() {
        _videoError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _videoLoading = false;
        });
      }
    }
  }

  void _openVideoDialog(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => FullScreenVideoPlayer(url: url)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetX<MyAnnouncementsViewModel>(
        // Utiliser GetX au lieu de Obx
        builder: (viewModel) {
          if (viewModel.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.errorMessage.isNotEmpty) {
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
                    onPressed: _loadAnnouncementDetails,
                    child: const Text("Réessayer"),
                  ),
                ],
              ),
            );
          }

          if (viewModel.selectedAnnouncement.value == null) {
            return const Center(child: Text("Annonce non trouvée"));
          }

          final announcement = viewModel.selectedAnnouncement.value!;
          final property = announcement.property;

          return CustomScrollView(
            slivers: [
              _buildAppBar(announcement),
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Carousel d'images
                    _buildImageCarousel(property),

                    _buildVideoSection(),

                    // Informations principales
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Type d'annonce et code
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.color.primaryColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  announcement
                                      .announcementType
                                      .announcementTypeName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Text(
                                "Réf: ${announcement.announcementCode}",
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          // Prix
                          Text(
                            "${_formatViewModel.formatPrice(announcement.propertyPrice.toInt())} FCFA",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // Type de propriété et localisation
                          Text(
                            "${property.propertyType.propertyTypeName} - ${property.ville.villeName}",
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Onglets
                          _buildTabs(),

                          const SizedBox(height: 16),

                          // Contenu des onglets
                          SizedBox(
                            height:
                                300, // Hauteur fixe pour le contenu des onglets
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildDescriptionTab(announcement),
                                _buildDetailsTab(property),
                                _buildStatisticsTab(announcement),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      // bottomNavigationBar: GetX<MyAnnouncementsViewModel>(
      //   // Utiliser GetX au lieu de Obx
      //   builder: (viewModel) {
      //     if (viewModel.selectedAnnouncement.value == null) {
      //       return const SizedBox.shrink();
      //     }

      //     return _buildBottomBar();
      //   },
      // ),
    );
  }

  Widget _buildAppBar(Announcement announcement) {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      pinned: true,
      backgroundColor: AppTheme.color.primaryColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: const Text(
        "Détails de l'annonce",
        style: TextStyle(color: Colors.white),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: Colors.white),
          tooltip: "Modifier l'annonce",
          onPressed: () {
            Get.to(() => EditAnnouncementPage(announcement: announcement));
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.white),
          tooltip: "Retirer l'annonce",
          onPressed: () => _showDeleteConfirmation(announcement),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(Announcement announcement) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text("Retirer l'annonce"),
            content: const Text(
              "Voulez-vous retirer ce bien de la liste des annonces ? Le bien restera disponible dans votre inventaire.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Annuler"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  final prefs = await SharedPreferences.getInstance();
                  final token =
                      prefs.getString('accountToken') ??
                      prefs.getString('userToken') ??
                      '';
                  final success = await _viewModel.deleteAnnouncement(
                    announcement.announcementId,
                    token,
                  );
                  if (success) {
                    Get.back();
                    Get.snackbar(
                      "Succès",
                      "L'annonce a été retirée",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );
                  } else {
                    Get.snackbar(
                      "Erreur",
                      "Impossible de retirer l'annonce",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Retirer"),
              ),
            ],
          ),
    );
  }

  Widget _buildImageCarousel(Property property) {
    final photos = property.propertyPhotos;

    if (photos.isEmpty) {
      return Container(
        height: 250,
        color: Colors.grey[200],
        child: const Center(
          child: Icon(Icons.home_outlined, size: 80, color: Colors.grey),
        ),
      );
    }

    return Stack(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 250,
            viewportFraction: 1.0,
            enlargeCenterPage: false,
            enableInfiniteScroll: photos.length > 1,
            onPageChanged: (index, reason) {
              setState(() {
                _currentImageIndex = index;
              });
            },
          ),
          items:
              photos.map((photo) {
                return Builder(
                  builder: (BuildContext context) {
                    final url = _buildPhotoUrl(photo.propertyPhotoName);
                    return Image.network(
                      url,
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
                    );
                  },
                );
              }).toList(),
        ),

        // Indicateurs de position
        if (photos.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:
                  photos.asMap().entries.map((entry) {
                    return Container(
                      width: 8.0,
                      height: 8.0,
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            _currentImageIndex == entry.key
                                ? AppTheme.color.primaryColor
                                : Colors.white.withValues(alpha: 0.5),
                      ),
                    );
                  }).toList(),
            ),
          ),
      ],
    );
  }

  String _buildPhotoUrl(String name) {
    if (name.startsWith('http')) return name;
    final base =
        Config.imgUrl.endsWith('/')
            ? Config.imgUrl.substring(0, Config.imgUrl.length - 1)
            : Config.imgUrl;
    final cleaned = name.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '');
    return "$base/$cleaned";
  }

  Widget _buildTabs() {
    return TabBar(
      controller: _tabController,
      labelColor: AppTheme.color.primaryColor,
      unselectedLabelColor: Colors.grey,
      indicatorColor: AppTheme.color.primaryColor,
      tabs: const [
        Tab(text: "Description"),
        Tab(text: "Détails"),
        Tab(text: "Statistiques"),
      ],
    );
  }

  Widget _buildDescriptionTab(Announcement announcement) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Description",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            announcement.propertyDescription,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[800],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Date de publication",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('dd MMMM yyyy', 'fr_FR').format(announcement.createdAt),
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab(Property property) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Caractéristiques",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Grille des caractéristiques
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _buildDetailItem(
                Icons.square_foot,
                "Surface",
                "${property.propertyArea} m²",
              ),
              _buildDetailItem(Icons.bed, "Chambres", "${property.bedroom}"),
              _buildDetailItem(
                Icons.bathtub,
                "Salles de bain",
                "${property.bathroom}",
              ),
              _buildDetailItem(
                Icons.weekend,
                "Salons",
                "${property.livingRoom}",
              ),
              _buildDetailItem(
                Icons.directions_car,
                "Places de garage",
                "${property.garagePlace}",
              ),
              _buildDetailItem(
                Icons.layers,
                "Niveau",
                property.level.levelName,
              ),
              _buildDetailItem(
                Icons.pool,
                "Piscine",
                property.piscine ? "Oui" : "Non",
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Type de propriété
          const Text(
            "Type de bien",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            property.propertyType.propertyTypeName,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),

          const SizedBox(height: 16),

          // Localisation
          const Text(
            "Localisation",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            property.ville.villeName,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsTab(Announcement announcement) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Statistiques de l'annonce",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Vues
          _buildStatItem(
            Icons.visibility,
            "Nombre de vues",
            "${announcement.announcementView}",
          ),

          const SizedBox(height: 12),

          // Visites
          _buildStatItem(
            Icons.home_work,
            "Nombre de visites",
            "${announcement.visitCount}",
          ),

          const SizedBox(height: 12),

          // Statut
          _buildStatItem(
            Icons.info_outline,
            "Statut",
            _viewModel.getAnnouncementStatus(announcement.announcementStatusID),
            Color(_viewModel.getStatusColor(announcement.announcementStatusID)),
          ),

          const SizedBox(height: 12),

          // Date de mise à jour
          _buildStatItem(
            Icons.update,
            "Dernière mise à jour",
            DateFormat('dd/MM/yyyy', 'fr_FR').format(announcement.updatedAt),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return SizedBox(
      width: MediaQuery.of(context).size.width / 2 - 24,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.color.primaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String label,
    String value, [
    Color? valueColor,
  ]) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.color.primaryColor),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: valueColor ?? Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // Modifier le statut de l'annonce
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.color.primaryColor,
                side: BorderSide(color: AppTheme.color.primaryColor),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Modifier le statut"),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // Promouvoir l'annonce
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Promouvoir"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection() {
    if (_videoLoading) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Chargement de la vidéo...'),
          ],
        ),
      );
    }

    if (_videoError != null && _videoError!.isNotEmpty) {
      return Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.orange),
            const SizedBox(width: 10),
            const Expanded(child: Text('Impossible de charger la vidéo.')),
            TextButton(
              onPressed: _loadAnnouncementDetails,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_hlsUrl == null || _hlsUrl!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            "Présentation vidéo",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 0),
          decoration: BoxDecoration(
            color: Colors.black,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_thumbUrl != null && _thumbUrl!.isNotEmpty)
                  Image.network(
                    _thumbUrl!,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Container(color: Colors.black26),
                  )
                else
                  Container(color: Colors.black26),
                // Overlay dégradé pour le bouton play
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.1),
                        Colors.black.withOpacity(0.6),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: InkWell(
                    onTap: () => _openVideoDialog(_hlsUrl!),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.color.primaryColor.withOpacity(0.95),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                  ),
                ),
                // Badge HD
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 0.5,
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.videocam, color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'HD 1080p',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HlsVideoDialog extends StatefulWidget {
  final String url;

  const _HlsVideoDialog({required this.url});

  @override
  State<_HlsVideoDialog> createState() => _HlsVideoDialogState();
}

class _HlsVideoDialogState extends State<_HlsVideoDialog> {
  VideoPlayerController? _controller;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
      await c.initialize();
      c.setLooping(true);
      setState(() {
        _controller = c;
        _loading = false;
      });
      await c.play();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Vidéo',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: CircularProgressIndicator(),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Erreur lecture vidéo: $_error'),
                    const SizedBox(height: 8),
                    const Text('URL HLS:'),
                    SelectableText(widget.url),
                  ],
                ),
              )
            else if (_controller != null)
              AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
            if (_controller != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () async {
                      final c = _controller!;
                      if (c.value.isPlaying) {
                        await c.pause();
                      } else {
                        await c.play();
                      }
                      setState(() {});
                    },
                    icon: Icon(
                      _controller!.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
