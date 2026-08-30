

import '../utils/appTheme.dart';

class Dispositive {
  final String imageUrl;
  final String title;
  final String description;

  Dispositive({
    required this.imageUrl,
    required this.description,
    required this.title,
  });
}

final DispositiveList = [
  Dispositive(
    title: 'Gestion des Biens Immobiliers',
    imageUrl: AppTheme.asset.couverture,
    description:
        'Ajoutez, modifiez et supprimez vos biens immobiliers. Consultez tous vos biens classés par type pour une gestion simplifiée.',
  ),
  Dispositive(
    title: 'Suivi des Visites',
    imageUrl: AppTheme.asset.couverture,
    description:
        'Accédez à la liste des visites planifiées pour vos biens. Consultez les détails et restez informé en temps réel.',
  ),
  Dispositive(
    title: 'Signalements de Pannes',
    imageUrl: AppTheme.asset.couverture,
    description:
        'Recevez des signalements des locataires pour les pannes ou problèmes. Suivez leur résolution efficacement.',
  ),
  Dispositive(
    title: 'Suggestions des Clients',
    imageUrl: AppTheme.asset.couverture,
    description:
        'Analysez les suggestions des clients pour améliorer la qualité et l\'attractivité de vos biens.',
  ),
  Dispositive(
    title: 'Tableau de Bord',
    imageUrl: AppTheme.asset.couverture,
    description:
        'Visualisez les statistiques de vos biens : revenus générés, signalements traités et visites effectuées.',
  ),
];

