class Endpoints {
  static const String registerUser = 'api/account/create-owner';
  static const String loginUser = 'api/account/signin-owner';
  static const String forgotPassword = 'api/account/owner/forgot-password';
  static const String resetPassword = 'api/account/owner/reset-password';
  static const String docType = 'api/account/get-doc-type';
  static const String accountDeletionRequest = 'api/account/delete-request';
  static const String accountDeletionRequestStatus =
      'api/account/delete-request/status';
  static const String getPropertyType = 'api/property/getall-property-type';
  static const String getMyProperty = 'api/property/getmy-property';
  static const String updateProperty = 'api/property/update-property';
  static const String deleteProperty = 'api/property/delete-property';
  static const String createProperty = 'api/property/add-property';
  static const String getPropertyPhotosEndpoint =
      'api/property/get-property-photo';
  static const String getpropertyLevel = 'api/property/getall-level';
  static const String getAllCity = 'api/account/get-all-city';
  static const String getAnnoncementType =
      'api/announcement/getall-announcement-type';
  static const String getAnnoncement = 'api/announcement/getmy-announcement';
  static const String updateAnnoncement =
      'api/announcement/update-announcement';
  static const String deleteAnnoncement =
      'api/announcement/delete-announcement';
  static const String getOwnerVisits = 'api/announcement/visit/get-owner-visit';
  static String updateVisitStatus(int visitId) =>
      'api/announcement/visit/update-status/$visitId';
  static const String unlockContact = 'api/announcement/visit/unlock-contact';
  static const String sendChatMessage = 'api/announcement/visit/chat/send';
  static const String getChatMessages = 'api/announcement/visit/chat/messages';
  static const String walletSubstractBalance = 'api/wallet/subst-balance';
  static const String updateOwnerPhoto = 'api/account/update-owner-photo';
  static const String updateOwnerProfile = 'api/account/update-owner-profile';
  static const String deleteOwnerAccount = 'api/account/delete-owner-account';
}
