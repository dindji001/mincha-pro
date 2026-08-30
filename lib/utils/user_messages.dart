class UserMessages {
  // ===== MESSAGES DE CONNEXION RÉSEAU =====

  static const String noConnection = 'Pas de connexion Internet';
  static const String noConnectionDesc =
      'Vérifiez votre connexion Wi-Fi ou données mobiles';

  static const String connectionRestored = 'Connexion rétablie';
  static const String connectionRestoredDesc = 'Vous êtes maintenant connecté';

  static const String checkingConnection = 'Vérification de la connexion...';

  static const String retryConnection = 'Réessayer';
  static const String openNetworkSettings = 'Ouvrir les paramètres réseau';

  // ===== MESSAGES D'ERREUR GÉNÉRAUX =====

  static const String genericError = 'Une erreur est survenue';
  static const String tryAgain = 'Réessayer';
  static const String contactSupport = 'Contacter l\'équipe technique';

  // ===== MESSAGES D'ERREUR SERVEUR =====

  static const String serverError = 'Problème de serveur';
  static const String serverErrorDesc =
      'Nos serveurs rencontrent des difficultés.\nVeuillez contacter l\'équipe technique Mincha.';

  static const String apiError = 'Service temporairement indisponible';
  static const String apiErrorDesc =
      'Le service est en cours de maintenance.\nContactez l\'équipe technique si le problème persiste.';

  static const String timeoutError = 'Délai d\'attente dépassé';
  static const String timeoutErrorDesc =
      'La connexion prend trop de temps.\nVérifiez votre connexion ou contactez l\'équipe technique.';

  // ===== MESSAGES SPÉCIFIQUES PAR FONCTIONNALITÉ =====

  // Annonces
  static const String noAnnouncements = 'Aucune annonce trouvée';
  static const String noAnnouncementsDesc =
      'Vous n\'avez pas encore créé d\'annonces';
  static const String createFirstAnnouncement = 'Créer votre première annonce';

  static const String announcementsLoadError =
      'Impossible de charger vos annonces';
  static const String announcementsLoadErrorDesc =
      'Vérifiez votre connexion ou contactez l\'équipe technique Mincha';

  static const String announcementSaveError =
      'Impossible d\'enregistrer l\'annonce';
  static const String announcementSaveErrorDesc =
      'Vérifiez vos données ou contactez l\'équipe technique';

  // Propriétés
  static const String noProperties = 'Aucun bien immobilier';
  static const String noPropertiesDesc =
      'Vous n\'avez pas encore ajouté de biens';
  static const String addFirstProperty = 'Ajouter votre premier bien';

  static const String propertiesLoadError = 'Impossible de charger vos biens';
  static const String propertiesLoadErrorDesc =
      'Vérifiez votre connexion ou contactez l\'équipe technique Mincha';

  static const String propertySaveError = 'Impossible d\'enregistrer le bien';
  static const String propertySaveErrorDesc =
      'Vérifiez vos informations ou contactez l\'équipe technique';

  // Authentification
  static const String loginError = 'Connexion impossible';
  static const String loginErrorDesc =
      'Vérifiez vos identifiants ou contactez l\'équipe technique';

  static const String registerError = 'Inscription impossible';
  static const String registerErrorDesc =
      'Vérifiez vos informations ou contactez l\'équipe technique';

  static const String sessionExpired = 'Session expirée';
  static const String sessionExpiredDesc =
      'Veuillez vous reconnecter pour continuer';

  // Visites
  static const String noVisits = 'Aucune visite programmée';
  static const String noVisitsDesc = 'Aucune demande de visite pour le moment';

  static const String visitsLoadError = 'Impossible de charger les visites';
  static const String visitsLoadErrorDesc =
      'Vérifiez votre connexion ou contactez l\'équipe technique Mincha';

  // Images et fichiers
  static const String imageLoadError = 'Image non disponible';
  static const String imageUploadError = 'Impossible d\'envoyer l\'image';
  static const String imageUploadErrorDesc =
      'Vérifiez votre connexion ou contactez l\'équipe technique';

  // ===== MESSAGES DE CONTACT SUPPORT =====

  static const String supportContact = 'Contacter le support Mincha';
  static const String supportEmail = 'mincha.contact@gmail.com';
  static const String supportPhone = '0710515508';
  static const String supportWhatsApp = '0595813391';

  static const String supportMessage = '''
Besoin d'aide ?

📧 Email: mincha.contact@gmail.com
📞 Téléphone: 0710515508
💬 WhatsApp: 0595813391
💬 Chat: Disponible dans l'app

Notre équipe technique vous répondra rapidement !
  ''';

  // ===== MÉTHODES UTILITAIRES =====

  static String getServerErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Données invalides';
      case 401:
        return 'Non autorisé - Reconnectez-vous';
      case 403:
        return 'Accès refusé - Contactez l\'équipe technique';
      case 404:
        return 'Service non trouvé - Contactez l\'équipe technique';
      case 500:
        return 'Erreur serveur - Contactez l\'équipe technique Mincha';
      case 502:
      case 503:
      case 504:
        return 'Service temporairement indisponible';
      default:
        return serverErrorDesc;
    }
  }

  static String getNetworkErrorMessage(String originalError) {
    if (originalError.toLowerCase().contains('timeout')) {
      return timeoutErrorDesc;
    }
    if (originalError.toLowerCase().contains('connection')) {
      return 'Problème de connexion\nVérifiez votre réseau ou contactez l\'équipe technique';
    }
    if (originalError.toLowerCase().contains('server')) {
      return serverErrorDesc;
    }
    return 'Erreur réseau\nContactez l\'équipe technique Mincha si le problème persiste';
  }

  static Map<String, String> getErrorWithSolution(String error) {
    if (error.toLowerCase().contains('network') ||
        error.toLowerCase().contains('connexion')) {
      return {
        'title': 'Problème de connexion',
        'message': 'Vérifiez votre connexion Internet',
        'action': 'Réessayer',
      };
    }

    if (error.toLowerCase().contains('server') ||
        error.toLowerCase().contains('http')) {
      return {
        'title': 'Problème technique',
        'message': 'Nos serveurs rencontrent des difficultés',
        'action': 'Contacter l\'équipe technique',
      };
    }

    if (error.toLowerCase().contains('token') ||
        error.toLowerCase().contains('auth')) {
      return {
        'title': 'Session expirée',
        'message': 'Veuillez vous reconnecter',
        'action': 'Se reconnecter',
      };
    }

    return {
      'title': 'Erreur inattendue',
      'message': 'Une erreur s\'est produite',
      'action': 'Contacter l\'équipe technique',
    };
  }
}
