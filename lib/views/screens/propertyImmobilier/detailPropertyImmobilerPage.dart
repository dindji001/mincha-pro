import 'dart:developer';
import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/services.dart';
import '../../../services/annoncement/annoncementService.dart';
import '../../../models/property/property.dart';
import '../../../utils/appTheme.dart';
import '../../../utils/app_constants.dart';
import '../../../viewModels/format/formatNumberViewModel.dart';
import '../../../viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';
import '../../../views/widgets/button.dart';
import '../annonce/createAnnonceForm.dart';
import '../auth/authPage.dart';
import 'EditPropertyPage.dart';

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

class DetailPropertyPage extends StatefulWidget {
  final Property property;
  final String userToken;
  final String accountToken;

  const DetailPropertyPage({
    super.key,
    required this.property,
    required this.userToken,
    required this.accountToken,
  });

  @override
  State<DetailPropertyPage> createState() => _DetailPropertyPageState();
}

class _DetailPropertyPageState extends State<DetailPropertyPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final formatNumberVM = Get.find<FormatNumberViewModel>();
  int _currentImageIndex = 0;
  bool _showFullDescription = false;

  bool _videoLoading = false;
  String? _videoError;
  String? _hlsUrl;
  String? _thumbUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadPropertyVideo();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPropertyVideo() async {
    setState(() {
      _videoLoading = true;
      _videoError = null;
    });

    try {
      final propertyId = widget.property.propertyId;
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

  void _openMediaViewer(
    BuildContext context,
    String url, {
    required bool isVideo,
    bool isPdf = false,
  }) {
    if (isVideo) {
      _openVideoDialog(url);
    } else {
      showDialog(
        context: context,
        builder:
            (_) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(10),
              child: Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child:
                          isPdf
                              ? Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.picture_as_pdf,
                                    color: Colors.white,
                                    size: 100,
                                  ),
                                  const SizedBox(height: 20),
                                  const Text(
                                    "Aperçu PDF non disponible",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: () {
                                      // Logique pour télécharger ou ouvrir dans le navigateur
                                    },
                                    child: const Text("Télécharger"),
                                  ),
                                ],
                              )
                              : Image.network(
                                url,
                                fit: BoxFit.contain,
                                errorBuilder:
                                    (_, __, ___) => const Icon(
                                      Icons.broken_image,
                                      color: Colors.white,
                                      size: 50,
                                    ),
                              ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
      );
    }
  }

  void _showMediaGallery(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          "Photos et Vidéos",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_hlsUrl != null && _hlsUrl!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Vidéo",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                                _openVideoDialog(_hlsUrl!);
                              },
                              child: Container(
                                height: 200,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.black12,
                                  borderRadius: BorderRadius.circular(12),
                                  image:
                                      _thumbUrl != null
                                          ? DecorationImage(
                                            image: NetworkImage(_thumbUrl!),
                                            fit: BoxFit.cover,
                                          )
                                          : null,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.play_circle_fill,
                                    color: Colors.white,
                                    size: 60,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      if (widget.property.photos != null &&
                          widget.property.photos!.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Photos",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                              itemCount: widget.property.photos!.length,
                              itemBuilder: (context, index) {
                                final photo = widget.property.photos![index];
                                final normalized =
                                    photo.startsWith('http')
                                        ? photo
                                        : '${Config.imgUrl}/${photo.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '')}';
                                return InkWell(
                                  onTap:
                                      () => _openMediaViewer(
                                        context,
                                        normalized,
                                        isVideo: false,
                                      ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      normalized,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (_, __, ___) => Container(
                                            color: Colors.grey[200],
                                            child: const Icon(Icons.error),
                                          ),
                                    ),
                                  ),
                                );
                              },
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

  // Méthode pour mettre à jour l'index de l'image actuelle
  void _updateImageIndex(int index) {
    // Utiliser Future.microtask pour éviter les modifications d'état pendant la phase de construction
    Future.microtask(() {
      setState(() {
        _currentImageIndex = index;
      });
    });
  }

  // Méthode pour basculer l'affichage de la description complète
  void _toggleDescription() {
    // Utiliser Future.microtask pour éviter les modifications d'état pendant la phase de construction
    Future.microtask(() {
      setState(() {
        _showFullDescription = !_showFullDescription;
      });
    });
  }

  // Méthode pour afficher le dialogue de création d'annonce
  void _showCreateAnnouncementDialog() async {
    if (!widget.property.propertyApproved) {
      // Afficher un message si la propriété n'est pas approuvée
      Get.snackbar(
        "Action impossible",
        "Cette propriété n'est pas encore approuvée. Vous ne pouvez pas créer d'annonce.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    if (widget.accountToken.isEmpty) {
      Get.snackbar(
        "Connexion requise",
        "Connectez-vous pour créer une annonce",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      Get.to(() => AuthPage());
      return;
    }

    // Afficher un indicateur de chargement
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Vérifier si une annonce existe déjà pour ce bien
      final announcements = await AnnouncementService.getMyAnnouncements(
        widget.accountToken,
      );

      // Fermer l'indicateur de chargement
      Navigator.pop(context);

      final propertyId = widget.property.propertyId;
      final alreadyAnnounced = announcements.any(
        (a) =>
            (a.property.propertyId == propertyId) ||
            (a.announcementProperty == propertyId),
      );

      if (alreadyAnnounced) {
        // Afficher un message d'erreur clair si l'annonce existe déjà
        Get.snackbar(
          "Annonce déjà existante",
          "Ce bien fait déjà l'objet d'une annonce. Veuillez vérifier dans la liste de vos annonces.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        );
        return;
      }

      // Log pour vérifier le token
      log("accountToken dans detailPropertyPage: ${widget.accountToken}");

      // Si aucune annonce n'existe, demander confirmation
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text("Confirmation"),
              content: const Text(
                "Voulez-vous que cette propriété soit une annonce ?",
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  child: const Text("Annuler"),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                    // Show the form to create the announcement
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder:
                            (context) => CreateAnnouncementForm(
                              property: widget.property,
                              userToken: widget.userToken,
                              accountToken: widget.accountToken,
                            ),
                      ),
                    );
                  },
                  child: const Text("Confirmer"),
                ),
              ],
            ),
      );
    } catch (e) {
      // Fermer l'indicateur de chargement en cas d'erreur
      Navigator.pop(context);

      log("Erreur lors de la vérification de l'annonce: $e");

      // En cas d'erreur de vérification, on laisse quand même l'utilisateur essayer le formulaire
      Get.to(
        () => CreateAnnouncementForm(
          property: widget.property,
          userToken: widget.userToken,
          accountToken: widget.accountToken,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar avec image en arrière-plan
          _buildSliverAppBar(),

          // Contenu principal
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section prix et type
                _buildPriceAndTypeSection(),

                // Vidéo
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _buildVideoSection(),
                ),

                // Onglets d'information
                _buildTabBar(),

                // Contenu des onglets
                _buildTabContent(),

                // Boutons d'action
                _buildActionButtons(),
              ],
            ),
          ),
        ],
      ),
      // Bouton flottant pour créer une annonce
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateAnnouncementDialog(),
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.campaign, color: Colors.white),
        label: const Text(
          "Faire une annonce",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.color.primaryColor,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.black87),
            onPressed: () {
              // Action pour partager le bien
            },
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Carousel d'images
            widget.property.photos != null && widget.property.photos!.isNotEmpty
                ? CarouselSlider(
                  items:
                      widget.property.photos!.map((photo) {
                        final normalized =
                            photo.startsWith('http')
                                ? photo
                                : '${Config.imgUrl}/${photo.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '')}';
                        return Hero(
                          tag: 'property_image_${widget.property.propertyId}',
                          child: Image.network(
                            normalized,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                  options: CarouselOptions(
                    height: 300,
                    viewportFraction: 1.0,
                    enableInfiniteScroll: widget.property.photos!.length > 1,
                    autoPlay: widget.property.photos!.length > 1,
                    autoPlayInterval: const Duration(seconds: 4),
                    autoPlayAnimationDuration: const Duration(
                      milliseconds: 800,
                    ),
                    onPageChanged: (index, reason) {
                      _updateImageIndex(index);
                    },
                  ),
                )
                : Container(
                  color: Colors.grey[300],
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),
                ),

            // Gradient overlay pour améliorer la lisibilité
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.18)],
                  stops: const [0.7, 1.0],
                ),
              ),
            ),

            // Indicateurs de position du carousel
            if (widget.property.photos != null &&
                widget.property.photos!.length > 1)
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:
                      widget.property.photos!.asMap().entries.map((entry) {
                        return Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                _currentImageIndex == entry.key
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.5),
                          ),
                        );
                      }).toList(),
                ),
              ),

            // Badge de statut (approuvé/non approuvé)
            Positioned(
              top: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color:
                        widget.property.propertyApproved
                            ? Colors.green
                            : Colors.red,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.property.propertyApproved
                          ? Icons.verified
                          : Icons.warning,
                      color:
                          widget.property.propertyApproved
                              ? Colors.green
                              : Colors.red,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.property.propertyApproved
                          ? "Approuvé"
                          : "Non approuvé",
                      style: TextStyle(
                        color:
                            widget.property.propertyApproved
                                ? Colors.green
                                : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceAndTypeSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type de propriété et localisation
          Row(
            children: [
              Icon(Icons.home_work, color: Colors.grey[600], size: 18),
              const SizedBox(width: 8),
              Text(
                widget.property.propertyType?.propertyTypeName ??
                    "Type inconnu",
                style: TextStyle(
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.location_on, color: Colors.grey[600], size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.property.ville?.villeName ?? "Localisation inconnue",
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Prix
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatNumberVM.formatCurrency(widget.property.propertyPrice),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                "FCFA",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          Row(
            children: [
              _statChip(
                Icons.square_foot,
                '${widget.property.propertyArea} m²',
              ),
              const SizedBox(width: 8),
              _statChip(Icons.king_bed, '${widget.property.bedroom ?? 0}'),
              const SizedBox(width: 8),
              _statChip(Icons.bathtub, '${widget.property.bathroom ?? 0}'),
            ],
          ),

          // Date de création
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              "Ajouté le ${DateFormat('dd/MM/yyyy').format(widget.property.createdAtDate)}",
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.color.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.color.primaryColor, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: SizedBox(
        height: 70,
        child: TabBar(
          controller: _tabController,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              width: 3.0,
              color: AppTheme.color.primaryColor,
            ),
            insets: const EdgeInsets.symmetric(horizontal: 16.0),
          ),
          labelColor: AppTheme.color.primaryColor,
          unselectedLabelColor: Colors.grey[700],
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          padding: const EdgeInsets.symmetric(vertical: 4),
          tabs: const [
            Tab(
              icon: Icon(Icons.description_outlined, size: 18),
              text: "Détails",
            ),
            Tab(
              icon: Icon(Icons.home_outlined, size: 18),
              text: "Caractéristiques",
            ),
            Tab(
              icon: Icon(Icons.file_copy_outlined, size: 18),
              text: "Documents",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return Container(
      // Remplacer la hauteur fixe par une hauteur qui s'adapte au contenu
      constraints: BoxConstraints(
        minHeight: 300,
        maxHeight: 450, // Hauteur maximale pour éviter le débordement
      ),
      child: TabBarView(
        controller: _tabController,
        children: [
          // Onglet Détails
          SingleChildScrollView(child: _buildDetailsTab()),

          // Onglet Caractéristiques
          SingleChildScrollView(child: _buildFeaturesTab()),

          // Onglet Documents
          SingleChildScrollView(child: _buildDocumentsTab()),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la section
          const Text(
            "Description",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 12),

          // Description avec option d'expansion
          GestureDetector(
            onTap: () {
              _toggleDescription();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  // Utiliser une description générique basée sur le type de propriété
                  "Description détaillée de cette ${widget.property.propertyType?.propertyTypeName ?? 'propriété'}. "
                  "Cette propriété offre une surface de ${widget.property.propertyArea} m² "
                  "${widget.property.bedroom != null ? 'avec ${widget.property.bedroom} chambre(s)' : ''} "
                  "${widget.property.bathroom != null ? 'et ${widget.property.bathroom} salle(s) de bain' : ''}.",
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                  maxLines: _showFullDescription ? null : 3,
                  overflow:
                      _showFullDescription
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                ),

                if (!_showFullDescription)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "Voir plus",
                      style: TextStyle(
                        color: AppTheme.color.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Informations supplémentaires
          const Text(
            "Informations",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 12),

          // Liste des informations
          _buildInfoItem(
            Icons.straighten,
            "Surface",
            "${widget.property.propertyArea} m²",
          ),
          _buildInfoItem(
            Icons.location_city,
            "Niveau",
            widget.property.level?.levelName ?? "Non spécifié",
          ),
          _buildInfoItem(
            Icons.calendar_today,
            "Date d'approbation",
            widget.property.propertyApproved
                ? DateFormat(
                  'dd/MM/yyyy',
                ).format(widget.property.approvalDateTime)
                : "Non approuvé",
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.color.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Caractéristiques principales
          _buildFeatureRow(
            Icons.king_bed,
            "Chambres",
            "${widget.property.bedroom ?? 0}",
          ),
          _buildFeatureRow(
            Icons.bathtub,
            "Salles de bain",
            "${widget.property.bathroom ?? 0}",
          ),
          _buildFeatureRow(
            Icons.living,
            "Salons",
            "${widget.property.livingRoom ?? 0}",
          ),
          _buildFeatureRow(
            Icons.garage,
            "Places de garage",
            "${widget.property.garagePlace}",
          ),

          const SizedBox(height: 16),

          // Équipements
          const Text(
            "Équipements",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 12),

          // Liste des équipements
          _buildAmenityItem("Piscine", widget.property.piscine),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.color.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.color.primaryColor, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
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
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmenityItem(String name, bool isAvailable) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isAvailable ? Colors.green : Colors.grey,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isAvailable ? Icons.check : Icons.close,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            name,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentsTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Documents de la propriété",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 16),

          // Liste des documents
          _buildDocumentItem(
            "Titre de propriété",
            "PDF",
            widget.property.propertyDoc != null,
            onTap: () {
              if (widget.property.propertyDoc != null) {
                final docUrl =
                    widget.property.propertyDoc!.startsWith('http')
                        ? widget.property.propertyDoc!
                        : '${Config.imgUrl}/${widget.property.propertyDoc!.replaceFirst(RegExp(r'^/?(?:uploads/)?'), '')}';
                _openMediaViewer(context, docUrl, isVideo: false, isPdf: true);
              }
            },
          ),
          _buildDocumentItem(
            "Photos et Vidéos",
            "Images",
            (widget.property.photos != null &&
                    widget.property.photos!.isNotEmpty) ||
                (_hlsUrl != null && _hlsUrl!.isNotEmpty),
            onTap: () {
              if ((widget.property.photos != null &&
                      widget.property.photos!.isNotEmpty) ||
                  (_hlsUrl != null && _hlsUrl!.isNotEmpty)) {
                _showMediaGallery(context);
              }
            },
          ),

          const SizedBox(height: 24),

          // Note informative
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info, color: Colors.blue[700], size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Les documents sont vérifiés par notre équipe lors de l'approbation de la propriété.",
                    style: TextStyle(fontSize: 14, color: Colors.blue[700]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(
    String name,
    String type,
    bool isAvailable, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: isAvailable ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      isAvailable
                          ? Colors.blue.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  type == "PDF" ? Icons.picture_as_pdf : Icons.image,
                  color: isAvailable ? Colors.blue : Colors.grey,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      isAvailable ? "Document disponible" : "Document manquant",
                      style: TextStyle(
                        fontSize: 12,
                        color: isAvailable ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              if (isAvailable)
                Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Bouton Modifier
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                Get.to(() => EditPropertyPage(property: widget.property));
              },
              icon: const Icon(Icons.edit, color: Colors.blue),
              label: const Text("Modifier"),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.blue,
                side: const BorderSide(color: Colors.blue),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Bouton Créer une annonce - uniquement si la propriété est approuvée
          Expanded(
            child: ElevatedButton.icon(
              onPressed:
                  widget.property.propertyApproved
                      ? () => _showCreateAnnouncementDialog()
                      : null, // Désactiver le bouton si la propriété n'est pas approuvée
              icon: const Icon(Icons.announcement),
              label: const Text("Créer une annonce"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.color.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                // Griser le bouton si la propriété n'est pas approuvée
                disabledBackgroundColor: Colors.grey[400],
                disabledForegroundColor: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text("Confirmation de suppression"),
            content: const Text(
              "Êtes-vous sûr de vouloir supprimer cette propriété ? Cette action supprimera également toutes les annonces et vidéos associées.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("Annuler"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final propertyVM = Get.find<PropertyViewModel>();
                  final success = await propertyVM.deleteProperty(
                    widget.property.propertyId,
                    widget.accountToken.isNotEmpty
                        ? widget.accountToken
                        : widget.userToken,
                  );
                  if (success) {
                    Get.back(); // Retourner à la liste des biens
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text("Supprimer"),
              ),
            ],
          ),
    );
  }

  Widget _buildVideoSection() {
    if (_videoLoading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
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
        margin: const EdgeInsets.only(bottom: 12),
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
              onPressed: _loadPropertyVideo,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_hlsUrl == null || _hlsUrl!.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.videocam_off_outlined, color: Colors.grey),
            SizedBox(width: 10),
            Expanded(child: Text('Aucune vidéo.')),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => _openVideoDialog(_hlsUrl!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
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
                            (_, __, ___) => Container(color: Colors.black12),
                      )
                    else
                      Container(color: Colors.black12),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.55),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Lire la vidéo',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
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
