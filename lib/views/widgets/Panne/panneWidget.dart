import 'package:flutter/material.dart';
import 'package:minchapro/models/pannes/panneModel.dart'; // Modèle Panne
import 'package:minchapro/utils/appTheme.dart'; // Thème de l'application
import 'package:smooth_page_indicator/smooth_page_indicator.dart'; // Ajout de SmoothPageIndicator
import 'dart:async'; // Pour le Timer

class PanneCarousel extends StatefulWidget {
  final List<Panne> issues;

  const PanneCarousel({super.key, required this.issues});

  @override
  _PanneCarouselState createState() => _PanneCarouselState();
}

class _PanneCarouselState extends State<PanneCarousel> {
  final PageController _controller = PageController(
    viewportFraction: 0.85,
  ); // Contrôleur de page
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    // Démarrage du défilement automatique
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_controller.hasClients) {
        int nextPage = (_controller.page!.toInt() + 1) % widget.issues.length;
        _controller.animateToPage(
          nextPage,
          duration: Duration(seconds: 1),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // Annuler le timer lorsque le widget est détruit
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 140, // Hauteur du carrousel
          child: PageView.builder(
            itemCount: widget.issues.length,
            controller: _controller,
            itemBuilder: (context, index) {
              final issue = widget.issues[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      20,
                    ), // Coins plus arrondis
                  ),
                  elevation: 10, // Ombre plus marquée pour un effet moderne
                  color: Colors.redAccent.shade100, // Fond rouge clair
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Icône d'urgence + Titre
                              Row(
                                children: [
                                  Icon(
                                    Icons
                                        .warning_amber_rounded, // Icône d'avertissement
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Panne Signalée",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              // Description de la panne
                              Text(
                                issue.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.normal,
                                  color: Colors.white70,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 12),
                              // Date de signalement
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  "Signalée le ${issue.timestamp}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.white60,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Les indicateurs de page en dehors du carrousel
        Padding(
          padding: const EdgeInsets.only(
            bottom: 10.0,
            top: 10,
          ), // Espace sous le carrousel
          child: SmoothPageIndicator(
            controller: _controller,
            count: widget.issues.length,
            effect: WormEffect(
              dotColor: AppTheme.color.primaryColor.withOpacity(
                0.5,
              ), // Couleur des points
              activeDotColor:
                  AppTheme.color.primaryColor, // Couleur du point actif
              dotHeight: 8.0,
              dotWidth: 8.0,
              spacing: 4.0,
            ),
          ),
        ),
      ],
    );
  }
}
