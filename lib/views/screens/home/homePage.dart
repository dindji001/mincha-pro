import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/services/auth/session/sessionService.dart';
import 'package:minchapro/utils/navigation_service.dart';
import 'package:minchapro/utils/user_messages.dart';
import 'package:minchapro/services/ui/error_service.dart';
import '../../widgets/network/network_status_bar.dart';
import 'package:minchapro/views/screens/propertyImmobilier/detailPropertyImmobilerPage.dart';
import 'package:minchapro/views/screens/propertyImmobilier/propertyImmobilierPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/annoncement/annoncementModal.dart';
import '../../../utils/appTheme.dart';
import '../../../utils/app_constants.dart';
import '../../../viewModels/annoncement/myAnnouncementsViewModel.dart';
import '../../../viewModels/balance/balanceViewModel.dart';
import '../../../viewModels/format/formatNumberViewModel.dart';
import '../../../viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';
import '../../../viewModels/paiement/paiementViewModel.dart';
import '../../../viewModels/panne/panneViewModel.dart';
import '../../../viewModels/visite/visiteApiViewModel.dart';
import '../../widgets/Panne/panneWidget.dart';
import '../../widgets/loadingDialog.dart';
import '../../widgets/propertyImmobilier/propertyWidget.dart';
import '../../widgets/paiement/progressionBarWidget.dart';
import '../../widgets/visite/visiteCardWidget.dart';
import '../../widgets/visite/visiteApiCardWidget.dart';
import '../../widgets/annoncement/announcementCardWidget.dart';
import '../annonce/announcementDetailPage.dart';
import '../annonce/myAnnouncementsPage.dart';
import '../paiement/paiementPage.dart';
import '../pointSectionUser/userPoint.dart';
import '../visites/listesVisites.dart';
import '../visites/visitesApiPage.dart';
import 'homeMenu.dart';
import '../setting/editProfilePage.dart';
import '../auth/authPage.dart';
import '../setting/parametres.dart';
import '../notification/notification-page.dart';

class HomePage extends StatefulWidget {
  final String userToken;
  final String accountToken;

  const HomePage({
    super.key,
    required this.userToken,
    required this.accountToken,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late String userToken;
  late Future<void> _loadDataFuture;
  bool isLoading = true;
  String errorMessage = "";
  Timer? _sessionCheckTimer;
  final ValueNotifier<String> _immobilierFilter = ValueNotifier('all');
  final TextEditingController _searchController = TextEditingController();
  int _navIndex = 0;

  late final PanneController _panneController;
  late final PropertyViewModel _propertyViewModel;
  late final PaiementViewModel _paiementViewModel;
  late final BalanceViewModel _balanceViewModel;

  @override
  void initState() {
    super.initState();
    userToken = widget.userToken;

    _panneController = Get.put(PanneController());
    _propertyViewModel = Get.put(PropertyViewModel());
    _paiementViewModel = Get.put(PaiementViewModel());
    _balanceViewModel = Get.put(BalanceViewModel());

    _loadDataFuture = _loadInitialData();
    // Initialiser le ViewModel des visites API seulement si connecté
    if (widget.accountToken.isNotEmpty) {
      final visiteApiViewModel = Get.put(VisiteApiViewModel());
      visiteApiViewModel.fetchOwnerVisits(widget.accountToken);
      print("VISITES API CHARGÉES");
    }

    // Configurer un timer pour vérifier la validité de la session toutes les heures
    _sessionCheckTimer = Timer.periodic(Duration(hours: 1), (timer) async {
      await SessionService.checkInactivityAndLogoutIfNeeded();
    });
  }

  Future<void> _loadInitialData() async {
    try {
      final propertyViewModel = _propertyViewModel;
      _panneController.loadIssues();
      if (userToken.isNotEmpty) {
        await propertyViewModel.loadProperties(userToken);
        final announcementsViewModel = Get.put(MyAnnouncementsViewModel());

        // Utiliser le meilleur token disponible
        final tokenForAnnouncements =
            widget.accountToken.isNotEmpty ? widget.accountToken : userToken;

        await announcementsViewModel.loadRecentAnnouncements(
          tokenForAnnouncements,
        );
      } else {
        propertyViewModel.properties.clear();
      }
      if (propertyViewModel.errorMessage.isNotEmpty) {
        throw Exception(propertyViewModel.errorMessage);
      }
    } catch (e) {
      errorMessage = "Erreur : $e";
      print(errorMessage);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _sessionCheckTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Rafraîchir les données des visites lorsque l'utilisateur revient sur la page
    if (widget.accountToken.isNotEmpty &&
        Get.isRegistered<VisiteApiViewModel>()) {
      final visiteApiViewModel = Get.find<VisiteApiViewModel>();
      visiteApiViewModel.fetchOwnerVisits(widget.accountToken);
    }
  }

  Future<void> _loadProperties() async {
    try {
      final propertyViewModel = Get.find<PropertyViewModel>();
      if (userToken.isNotEmpty) {
        await propertyViewModel.loadProperties(userToken);
      } else {
        // Utilisateur non connecté : ne pas déclencher de chargement protégé
        propertyViewModel.properties.clear();
      }
      if (propertyViewModel.errorMessage.isNotEmpty) {
        throw Exception(propertyViewModel.errorMessage);
      }
    } catch (e) {
      errorMessage = "Erreur : $e";
      print(errorMessage);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // Méthode pour rafraîchir toutes les données
  Future<void> _refreshAllData() async {
    print("RAFRAÎCHISSEMENT DES DONNÉES");
    setState(() {
      isLoading = true;
    });

    try {
      // Rafraîchir les propriétés
      final propertyViewModel = Get.find<PropertyViewModel>();
      await propertyViewModel.loadProperties(userToken);

      // Ne pas charger les visites fictives
      // final visiteViewModel = Get.find<VisiteViewModel>();
      // visiteViewModel.loadVisites();

      // Rafraîchir les visites API
      final visiteApiViewModel = Get.find<VisiteApiViewModel>();
      await visiteApiViewModel.fetchOwnerVisits(widget.accountToken);
      print("VISITES API RAFRAÎCHIES: ${visiteApiViewModel.visits.length}");

      // Rafraîchir les pannes
      final panneController = Get.find<PanneController>();
      panneController.loadIssues();

      // Rafraîchir la balance (Mes points)
      final balanceViewModel = Get.find<BalanceViewModel>();
      await balanceViewModel.loadBalance();
      final msg = balanceViewModel.lastMessage.value;
      if (msg != null && msg.isNotEmpty) {
        Get.snackbar(
          "Balance",
          msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blue,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }

      // Rafraîchir les annonces
      final announcementsViewModel = Get.put(MyAnnouncementsViewModel());
      final tokenForAnnouncements =
          widget.accountToken.isNotEmpty ? widget.accountToken : userToken;
      await announcementsViewModel.loadRecentAnnouncements(
        tokenForAnnouncements,
      );
    } catch (e) {
      errorMessage = "Erreur lors du rafraîchissement des données: $e";
      print(errorMessage);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    print("CONSTRUCTION DE LA PAGE D'ACCUEIL");
    final panneController = _panneController;
    final paiementViewModel = _paiementViewModel;
    final balanceViewModel = _balanceViewModel;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context),
      drawer: CustomDrawer(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.color.primaryColor,
        unselectedItemColor: Colors.grey[600],
        onTap: (index) async {
          setState(() {
            _navIndex = index;
          });

          if (index == 0) {
            return;
          }

          final prefs = await SharedPreferences.getInstance();
          final userToken = prefs.getString('userToken') ?? '';
          final accountToken = prefs.getString('accountToken') ?? '';

          if ((index == 1 || index == 2) && userToken.isEmpty) {
            Get.snackbar(
              "Connexion requise",
              "Connectez-vous pour accéder à cette section",
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
            Get.to(() => AuthPage());
            return;
          }

          if (index == 3 && accountToken.isEmpty) {
            Get.snackbar(
              "Connexion requise",
              "Connectez-vous pour accéder aux visites",
              snackPosition: SnackPosition.TOP,
              backgroundColor: Colors.orange,
              colorText: Colors.white,
            );
            Get.to(() => AuthPage());
            return;
          }

          switch (index) {
            case 1:
              routeAnimation(context, PropertyPage(userToken: userToken));
              break;
            case 2:
              routeAnimation(
                context,
                MyAnnouncementsPage(userToken: userToken),
              );
              break;
            case 3:
              routeAnimation(
                context,
                VisitesApiPage(accountToken: accountToken),
              );
              break;
            case 4:
              Get.to(() => const EditProfilePage());
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Biens',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.campaign_outlined),
            activeIcon: Icon(Icons.campaign),
            label: 'Annonces',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event),
            label: 'Visites',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      body: Column(
        children: [
          const NetworkStatusBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshAllData,
              child: FutureBuilder<void>(
                future: _loadDataFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: LoadingDialog());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red.shade300,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Problème de chargement',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Impossible de charger vos données.\nContactez l\'équipe technique Mincha si le problème persiste.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _refreshAllData,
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
                                      originalError: snapshot.error.toString(),
                                      onRetry: _refreshAllData,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.support_agent,
                                    size: 18,
                                  ),
                                  label: const Text("Support"),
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
                  } else {
                    return _buildMainContent(
                      balanceViewModel,
                      panneController,
                      context,
                    );
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(
    BalanceViewModel balanceViewModel,
    PanneController panneController,
    BuildContext context,
  ) {
    print("CONSTRUCTION DU CONTENU PRINCIPAL");
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(context),
            const SizedBox(height: 16),
            _buildQuickActions(context),
            const SizedBox(height: 16),
            _buildSearchBar(context),
            const SizedBox(height: 16),
            UserPointSection(balanceViewModel: balanceViewModel),
            const SizedBox(height: 16),
            _buildAnnouncementsSection(context),
            const SizedBox(height: 16),
            _buildImmobilierSection(
              Get.find<PropertyViewModel>(),
              context,
              widget.userToken,
              widget.accountToken,
            ),
            const SizedBox(height: 16),
            // Utiliser uniquement _buildVisiteApiSection, pas _buildVisiteSection
            _buildVisiteApiSection(context, widget.accountToken),
            // Ajouter un log pour vérifier
            Builder(
              builder: (context) {
                print("SECTION VISITES API CONSTRUITE");
                return SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: AppTheme.color.primaryColor.withValues(alpha: 0.12),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Trouvez votre prochain bien",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Explorez, comparez et ajoutez vos propriétés pour vendre ou louer",
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              final userToken = prefs.getString('userToken') ?? '';
              if (userToken.isEmpty) {
                Get.to(() => AuthPage());
              } else {
                routeAnimation(context, PropertyPage(userToken: userToken));
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.color.primaryColor,
              side: BorderSide(color: AppTheme.color.primaryColor),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.search),
            label: const Text("Explorer"),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final accountToken = prefs.getString('accountToken') ?? '';
              if (accountToken.isEmpty) {
                Get.to(() => AuthPage());
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => VisitesApiPage(accountToken: accountToken),
                  ),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.color.primaryColor.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.event_available, color: Colors.black87),
                  SizedBox(height: 8),
                  Text(
                    "Visites",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "Demandes et état",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final userToken = prefs.getString('userToken') ?? '';
              if (userToken.isEmpty) {
                Get.to(() => AuthPage());
              } else {
                routeAnimation(
                  context,
                  MyAnnouncementsPage(userToken: userToken),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.color.primaryColor.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.campaign, color: Colors.black87),
                  SizedBox(height: 8),
                  Text(
                    "Mes annonces",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "Créer et gérer",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              final userToken = prefs.getString('userToken') ?? '';
              if (userToken.isEmpty) {
                Get.to(() => AuthPage());
              } else {
                routeAnimation(context, PropertyPage(userToken: userToken));
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.color.primaryColor.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.add_home_work, color: Colors.black87),
                  SizedBox(height: 8),
                  Text(
                    "Ajouter un bien",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    "Publier rapidement",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: "Ville ou type de propriété",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.color.primaryColor),
        ),
      ),
      onSubmitted: (value) {
        setState(() {});
      },
    );
  }

  Widget _buildAnnouncementsSection(BuildContext context) {
    final viewModel = Get.put(MyAnnouncementsViewModel());
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Mes annonces récentes",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () async {
                  if (userToken.isEmpty) {
                    Get.snackbar(
                      "Connexion requise",
                      "Connectez-vous pour accéder à vos annonces",
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: Colors.orange,
                      colorText: Colors.white,
                    );
                    Get.to(() => AuthPage());
                  } else {
                    routeAnimation(
                      context,
                      MyAnnouncementsPage(userToken: userToken),
                    );
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.color.primaryColor,
                ),
                child: const Text("Voir tous"),
              ),
            ],
          ),
          Obx(() {
            if (viewModel.isLoading.value && viewModel.announcements.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (viewModel.errorMessage.isNotEmpty &&
                viewModel.announcements.isEmpty) {
              return Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Erreur: ${viewModel.errorMessage.value}",
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: _refreshAllData,
                      child: const Text("Réessayer"),
                    ),
                  ],
                ),
              );
            }

            final announcements = viewModel.announcements;
            log(
              "DEBUG: HomePage - GetX Builder - Nb Annonces: ${announcements.length}",
            );

            if (announcements.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(
                        Icons.announcement_outlined,
                        size: 50,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Aucune annonce récente",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _refreshAllData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          foregroundColor: Colors.black87,
                          elevation: 0,
                        ),
                        child: const Text("Actualiser"),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Afficher seulement les 3 premières annonces
            final displayedAnnouncements =
                announcements.length > 3
                    ? announcements.sublist(0, 3)
                    : announcements;

            return Column(
              children:
                  displayedAnnouncements.map((announcement) {
                    return AnnouncementCard(
                      announcement: announcement,
                      userToken: userToken,
                    );
                  }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAnnouncementCard(Announcement announcement) {
    final formatViewModel = Get.find<FormatNumberViewModel>();
    final property = announcement.property;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2, // Augmenter l'élévation pour plus de visibilité
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.white,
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image de la propriété
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child:
                      property.propertyPhotos.isNotEmpty
                          ? Image.network(
                            _buildPhotoUrl(
                              property.propertyPhotos[0].propertyPhotoName,
                            ),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.home,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          )
                          : Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.home, color: Colors.grey),
                          ),
                ),
              ),

              const SizedBox(width: 12),

              // Informations de l'annonce
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (announcement
                            .announcementType
                            .announcementTypeName
                            .isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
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
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              announcement.announcementStatusID,
                            ).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 6,
                                color: _getStatusColor(
                                  announcement.announcementStatusID,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getStatusText(
                                  announcement.announcementStatusID,
                                ),
                                style: TextStyle(
                                  color: _getStatusColor(
                                    announcement.announcementStatusID,
                                  ),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Type de propriété et localisation
                    Text(
                      "${property.propertyType.propertyTypeName} - ${property.ville.villeName}",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Prix
                    Text(
                      "${formatViewModel.formatPrice(announcement.propertyPrice.toInt())} FCFA",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.color.primaryColor,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // Caractéristiques
                    Row(
                      children: [
                        _buildFeatureSmall(Icons.bed, "${property.bedroom}"),
                        _buildFeatureSmall(
                          Icons.bathtub,
                          "${property.bathroom}",
                        ),
                        _buildFeatureSmall(
                          Icons.square_foot,
                          "${property.propertyArea}m²",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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

  Widget _buildFeatureSmall(IconData icon, String text) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Row(
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 2),
          Text(text, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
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

  Future<void> _loadRecentAnnouncements() async {
    final viewModel = Get.put(MyAnnouncementsViewModel());
    // Utiliser loadRecentAnnouncements au lieu de fetchMyAnnouncements
    await viewModel.loadRecentAnnouncements(widget.accountToken);
  }
}

AppBar _buildAppBar(BuildContext context) {
  return AppBar(
    toolbarHeight: 90,
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: true,
    flexibleSpace: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.color.primaryColor, AppTheme.color.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FutureBuilder<SharedPreferences>(
                future: SharedPreferences.getInstance(),
                builder: (context, snapshot) {
                  final prefs = snapshot.data;
                  final firstName = prefs?.getString('userFirstname') ?? '';
                  final lastName = prefs?.getString('userLastname') ?? '';
                  final displayName =
                      (firstName.isNotEmpty || lastName.isNotEmpty)
                          ? '$firstName $lastName'
                          : 'MINCHA PRO';
                  final hour = DateTime.now().hour;
                  final greet =
                      (hour >= 18 || hour < 6) ? 'Bonsoir' : 'Bonjour';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        displayName.trim(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "$greet ${displayName.trim()}, Bienvenue sur Mincha Pro",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  );
                },
              ),
              IconButton(
                onPressed: () {
                  routeAnimation(context, const NotificationsPage());
                },
                icon: const Icon(Icons.notifications),
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _buildPaiementSection(
  BalanceViewModel balanceViewModel,
  BuildContext context,
) {
  return Obx(() {
    final balance = balanceViewModel.balance.value;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.color.primaryColor, AppTheme.color.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance_wallet, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    "Votre solde",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  // Action pour gérer le solde
                },
                child: Text(
                  "Gérer",
                  style: TextStyle(
                    color: Colors.yellowAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Balance actuelle",
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  Text(
                    "$balance Pts",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.visibility, color: Colors.white),
              ),
            ],
          ),
          // const SizedBox(height: 20),
          // ProgressionBarWidget(),
        ],
      ),
    );
  });
}

Widget _buildIssuesSection() {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Pannes signalées",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                // Navigation vers la page complète des pannes
              },
              child: Text("Voir tous"),
            ),
          ],
        ),
        Obx(() {
          final issues = Get.find<PanneController>().panne;
          if (issues.isEmpty) {
            return Center(child: Text("Aucune panne signalée"));
          }
          return PanneCarousel(issues: issues);
        }),
      ],
    ),
  );
}

Widget _buildImmobilierSection(
  PropertyViewModel propertyViewModel,
  BuildContext context,
  String userToken,
  String accountToken,
) {
  final isLoggedIn = userToken.isNotEmpty && accountToken.isNotEmpty;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Biens immobiliers",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          TextButton(
            onPressed: () async {
              if (!isLoggedIn) {
                Get.snackbar(
                  "Connexion requise",
                  "Connectez-vous pour voir tous vos biens",
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
                Get.to(() => AuthPage());
              } else {
                final prefs = await SharedPreferences.getInstance();
                final userToken = prefs.getString('userToken') ?? '';
                routeAnimation(context, PropertyPage(userToken: userToken));
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.color.primaryColor,
            ),
            child: const Text("Voir tous"),
          ),
        ],
      ),
      Obx(() {
        final properties = propertyViewModel.properties;
        if (properties.isEmpty) {
          return isLoggedIn
              ? Center(
                child: Column(
                  children: [
                    Icon(Icons.house, size: 50, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      "Aucun bien ajouté récemment",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
              : Center(
                child: Column(
                  children: [
                    Icon(Icons.lock_open, size: 50, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      "Connectez-vous pour afficher vos biens",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
        }

        final approved = properties.where((p) => p.propertyApproved).toList();
        final pending = properties.where((p) => !p.propertyApproved).toList();
        final approvedCount = approved.length;
        final pendingCount = pending.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Approuvés",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    approved.map((property) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: SizedBox(
                          width: 360,
                          child: PropertyCard(
                            property: property,
                            onTap: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              final userToken =
                                  prefs.getString('userToken') ?? '';
                              final accountToken =
                                  prefs.getString('accountToken') ?? '';
                              Get.to(
                                () => DetailPropertyPage(
                                  property: property,
                                  userToken: userToken,
                                  accountToken: accountToken,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Non approuvés",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    pending.map((property) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: SizedBox(
                          width: 360,
                          child: PropertyCard(
                            property: property,
                            onTap: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              final userToken =
                                  prefs.getString('userToken') ?? '';
                              final accountToken =
                                  prefs.getString('accountToken') ?? '';
                              Get.to(
                                () => DetailPropertyPage(
                                  property: property,
                                  userToken: userToken,
                                  accountToken: accountToken,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ),
          ],
        );
      }),
    ],
  );
}

Widget _buildVisiteApiSection(BuildContext context, String accountToken) {
  print("CONSTRUCTION DE LA SECTION VISITES API");
  final visiteApiViewModel = Get.find<VisiteApiViewModel>();

  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Demandes de visites",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => VisitesApiPage(accountToken: accountToken),
                ),
              );
            },
            child: Text("Voir tous"),
          ),
        ],
      ),
      Obx(() {
        print("OBTENEZ LES VISITES API: ${visiteApiViewModel.visits.length}");
        if (visiteApiViewModel.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (visiteApiViewModel.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              children: [
                Icon(Icons.error_outline, size: 50, color: Colors.red),
                SizedBox(height: 8),
                Text(
                  "Erreur de chargement des visites: ${visiteApiViewModel.errorMessage.value}",
                  style: TextStyle(color: Colors.red),
                ),
              ],
            ),
          );
        }

        // Récupérer les 3 prochaines visites
        final upcomingVisits = visiteApiViewModel.getUpcomingVisits(3);
        print("VISITES À VENIR: ${upcomingVisits.length}");

        if (upcomingVisits.isEmpty) {
          return Center(
            child: Column(
              children: [
                Icon(Icons.calendar_today, size: 50, color: Colors.grey),
                SizedBox(height: 8),
                Text(
                  "Aucune visite programmée",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children:
                upcomingVisits.map((visite) {
                  return SizedBox(
                    width: 300,
                    child: VisiteApiCard(
                      visite: visite,
                      accountToken: accountToken,
                    ),
                  );
                }).toList(),
          ),
        );
      }),
    ],
  );
}
