// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get ticketSamplePreviewAction => 'Aperçu du ticket';

  @override
  String get ticketSampleName => 'Prénom Nom';

  @override
  String get ticketSampleValue => 'Exemple';

  @override
  String get eventFormShowOnTicketLabel => 'Affiché sur le ticket';

  @override
  String get appTitle => 'DIF Pass';

  @override
  String get eventsListTitle => 'Événements';

  @override
  String get eventsArchiveAction => 'Archives';

  @override
  String get eventsArchiveEventAction => 'Archiver';

  @override
  String get eventsMoreActions => 'Plus d\'actions';

  @override
  String get eventsBeneficiariesAction => 'Bénéficiaires';

  @override
  String get eventsCheckInAction => 'Contrôle';

  @override
  String get eventsTicketsAction => 'Tickets';

  @override
  String get eventsEmptyState =>
      'Aucun événement pour l\'instant. Créez-en un pour commencer.';

  @override
  String get eventsNewAction => 'Nouvel événement';

  @override
  String get eventsLoadError =>
      'Un problème est survenu lors du chargement des événements.';

  @override
  String get eventsArchiveError => 'Impossible d\'archiver cet événement.';

  @override
  String get eventsArchivedMessage => 'Événement archivé.';

  @override
  String get eventFormTitleCreate => 'Nouvel événement';

  @override
  String get eventFormTitleEdit => 'Modifier l\'événement';

  @override
  String get eventFormNameLabel => 'Nom';

  @override
  String get eventFormNameRequired => 'Le nom est obligatoire';

  @override
  String get eventFormDateLabel => 'Date';

  @override
  String get eventFormLocationLabel => 'Lieu';

  @override
  String get eventFormLogoAction => 'Choisir un logo';

  @override
  String get eventFormPresenceModeLabel => 'Mode de présence';

  @override
  String get eventFormPresenceModeSimple => 'Présence simple';

  @override
  String get eventFormPresenceModeMultiple => 'Entrées et sorties multiples';

  @override
  String get eventFormCustomFieldsLabel => 'Champs personnalisés';

  @override
  String get eventFormAddFieldAction => 'Ajouter un champ';

  @override
  String get eventFormFieldLabelHint => 'Libellé';

  @override
  String get eventFormFieldLabelRequired =>
      'Le libellé du champ est obligatoire';

  @override
  String get eventFormCustomFieldsLocked =>
      'Verrouillé : des tickets existent déjà pour cet événement';

  @override
  String get eventFormSaveAction => 'Enregistrer';

  @override
  String get eventFormLoadError => 'Impossible de charger cet événement.';

  @override
  String get eventFormSaveError => 'Impossible d\'enregistrer cet événement.';

  @override
  String get eventsArchiveTitle => 'Archives';

  @override
  String get eventsArchiveEmptyState => 'Aucun événement archivé';

  @override
  String get eventsRestoreAction => 'Restaurer';

  @override
  String get eventsRestoreError => 'Impossible de restaurer cet événement.';

  @override
  String get eventsRestoredMessage => 'Événement restauré.';

  @override
  String get eventsDeletePermanentlyAction => 'Supprimer définitivement';

  @override
  String get eventsDeleteConfirmTitle => 'Supprimer définitivement ?';

  @override
  String get eventsDeleteConfirmBody => 'Cette action est irréversible.';

  @override
  String get eventsDeletePermanentlyError =>
      'Impossible de supprimer cet événement.';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonUndo => 'Annuler';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetryAction => 'Réessayer';

  @override
  String get beneficiariesListTitle => 'Bénéficiaires';

  @override
  String get beneficiariesImportAction => 'Importer un CSV';

  @override
  String get beneficiariesEmptyState =>
      'Aucun bénéficiaire pour l\'instant. Ajoutez-en un ou importez un fichier CSV.';

  @override
  String get beneficiariesNewAction => 'Nouveau bénéficiaire';

  @override
  String get beneficiariesLoadError =>
      'Un problème est survenu lors du chargement des bénéficiaires.';

  @override
  String get beneficiariesDeleteError =>
      'Impossible de supprimer ce bénéficiaire.';

  @override
  String get beneficiariesDeleteConfirmTitle => 'Supprimer ce bénéficiaire ?';

  @override
  String get beneficiariesDeleteConfirmBodyWithTicket =>
      'Ce bénéficiaire a déjà un ticket généré. Le supprimer supprimera aussi ce ticket ; toute copie déjà imprimée ou partagée deviendra invalide.';

  @override
  String get beneficiaryFormTitleCreate => 'Nouveau bénéficiaire';

  @override
  String get beneficiaryFormTitleEdit => 'Modifier le bénéficiaire';

  @override
  String get beneficiaryFormFieldNumberInvalid => 'Entrez un nombre';

  @override
  String get beneficiaryFormPhotoAction => 'Ajouter une photo';

  @override
  String get beneficiaryFormPhotoRemoveAction => 'Retirer la photo';

  @override
  String get beneficiaryFormPhotoSourceCameraAction => 'Prendre une photo';

  @override
  String get beneficiaryFormPhotoSourceGalleryAction =>
      'Choisir dans la galerie';

  @override
  String get beneficiaryFormLoadError =>
      'Impossible de charger ce bénéficiaire.';

  @override
  String get beneficiaryFormSaveError =>
      'Impossible d\'enregistrer ce bénéficiaire.';

  @override
  String get beneficiaryFormEditConfirmTitle => 'Modifier ce bénéficiaire ?';

  @override
  String get beneficiaryFormEditConfirmBody =>
      'Ce bénéficiaire a déjà un ticket généré. Le modifier peut rendre les informations du ticket incohérentes avec les données réelles.';

  @override
  String get csvImportTitle => 'Importer des bénéficiaires';

  @override
  String get csvImportPickFileAction => 'Choisir un fichier CSV';

  @override
  String get csvImportMappingNameLabel => 'Colonne Nom';

  @override
  String get csvImportIgnoreColumn => 'Ignorer';

  @override
  String get csvImportImportAction => 'Importer';

  @override
  String csvImportResult(int imported, int skipped) {
    return '$imported bénéficiaires importés, $skipped ignorés';
  }

  @override
  String get csvImportPickError => 'Impossible de lire ce fichier CSV.';

  @override
  String get csvImportSaveError => 'Impossible d\'importer les bénéficiaires.';

  @override
  String csvImportFieldsHint(String fields) {
    return 'Vous pourrez associer les colonnes de votre fichier à : Nom, $fields';
  }

  @override
  String get csvImportFieldsHintNameOnly =>
      'Vous pourrez associer les colonnes de votre fichier au champ Nom.';

  @override
  String csvImportPreviewMoreRows(int count) {
    return '+ $count lignes';
  }

  @override
  String get csvImportSchemaPreviewTitle => 'Format attendu';

  @override
  String get csvImportSchemaNameColumn => 'Nom';

  @override
  String get csvImportLoadingLabel => 'Lecture du fichier...';

  @override
  String get ticketsScreenTitle => 'Tickets';

  @override
  String get ticketsTemplateLabel => 'Modèle de ticket';

  @override
  String get ticketsTemplateCompact => 'Compact';

  @override
  String get ticketsTemplateStandard => 'Standard';

  @override
  String get ticketsTemplateElegant => 'Élégant';

  @override
  String get ticketsGenerateAction => 'Générer les tickets';

  @override
  String get ticketsGenerateGenericAction => 'Ajouter des tickets génériques';

  @override
  String get ticketsGenerateGenericDialogTitle => 'Combien de tickets ?';

  @override
  String get ticketsGenerateGenericCountLabel => 'Nombre de tickets';

  @override
  String get ticketsGenerateGenericCountInvalid =>
      'Entrez un nombre entre 1 et 500';

  @override
  String ticketsGenerateGenericSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets génériques ajoutés',
      one: '1 ticket générique ajouté',
    );
    return '$_temp0';
  }

  @override
  String get ticketsGenerateGenericError =>
      'Échec de l\'ajout des tickets génériques';

  @override
  String get ticketsGenerateNoBeneficiariesHint =>
      'Ajoutez des bénéficiaires avant de générer les tickets.';

  @override
  String get ticketsGenerateAllDoneHint =>
      'Tous les tickets ont déjà été générés.';

  @override
  String get ticketsEmptyState => 'Aucun ticket pour l\'instant.';

  @override
  String get ticketsCheckedInBadge => 'Présent';

  @override
  String ticketsCheckInCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages',
      one: '1 passage',
    );
    return '$_temp0';
  }

  @override
  String get ticketsLoadError =>
      'Un problème est survenu lors du chargement des tickets.';

  @override
  String get ticketsGenerateConfirmTitle => 'Générer les tickets ?';

  @override
  String get ticketsGenerateConfirmBody =>
      'Cette action verrouillera la modification des champs personnalisés pour cet événement. Cette action est irréversible.';

  @override
  String ticketsGeneratedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets créés',
      one: '1 ticket créé',
    );
    return '$_temp0';
  }

  @override
  String get ticketsExportAction => 'Exporter les tickets';

  @override
  String get ticketsExportError => 'Impossible d\'exporter les tickets.';

  @override
  String get ticketsShareAction => 'Partager en PDF';

  @override
  String get ticketsPrintAction => 'Imprimer';

  @override
  String get ticketsShowDateLabel => 'Date et lieu sur le ticket';

  @override
  String get customFieldTypeText => 'Texte';

  @override
  String get customFieldTypeNumber => 'Nombre';

  @override
  String get ticketsExportSuccess => 'Tickets exportés.';

  @override
  String get ticketsTemplateUpdateError =>
      'Impossible de changer le modèle de ticket.';

  @override
  String get ticketsGenerateError => 'Impossible de générer les tickets.';

  @override
  String get ticketPreviewTitle => 'Ticket';

  @override
  String get ticketPreviewShareAction => 'Partager le ticket';

  @override
  String get ticketPreviewShareError => 'Impossible de partager le ticket.';

  @override
  String get ticketPreviewShareSuccess => 'Ticket partagé.';

  @override
  String get ticketPreviewGeneratedByLabel => 'Généré par';

  @override
  String get checkinManualEntryLabel => 'Nom ou identifiant du ticket';

  @override
  String get checkinManualEntryAction => 'Enregistrer';

  @override
  String get checkinScreenTitle => 'Contrôle de présence';

  @override
  String get checkinManualEntryToggleAction => 'Saisie manuelle';

  @override
  String get checkinBackToScanAction => 'Revenir au scan';

  @override
  String checkinCounterLabel(int checkedIn, int total) {
    return '$checkedIn/$total arrivés';
  }

  @override
  String checkinAlreadyRecordedMessage(String time) {
    return 'Déjà enregistré à $time';
  }

  @override
  String get checkinNotFoundMessage => 'Ticket introuvable';

  @override
  String get checkinUnexpectedError =>
      'Un problème est survenu lors de l\'enregistrement de la présence.';

  @override
  String get checkinSkipAction => 'Passer';

  @override
  String get checkinHistoryAction => 'Historique';

  @override
  String get checkinHistoryTitle => 'Historique des passages';

  @override
  String get checkinHistoryEmptyState => 'Aucun passage enregistré.';

  @override
  String get checkinHistoryLoadError => 'Impossible de charger l\'historique.';

  @override
  String get settingsAction => 'Réglages';

  @override
  String get settingsImportAction => 'Importer une sauvegarde';

  @override
  String get settingsImportConfirmTitle => 'Importer cette sauvegarde ?';

  @override
  String get settingsImportConfirmBody =>
      'Cette action remplacera toutes les données actuelles. Cette action est irréversible.';

  @override
  String get settingsScreenTitle => 'Réglages';

  @override
  String get settingsExportAction => 'Exporter la sauvegarde';

  @override
  String get settingsExportError => 'Impossible d\'exporter la sauvegarde.';

  @override
  String get settingsExportSuccess => 'Sauvegarde exportée.';

  @override
  String get settingsCheckinDelayLabel => 'Délai de confirmation check-in';

  @override
  String get settingsLanguageLabel => 'Langue';

  @override
  String get settingsLanguageAuto => 'Auto';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsLanguageEnglish => 'Anglais';

  @override
  String get settingsImportError =>
      'Impossible d\'importer ce fichier. Vérifiez qu\'il s\'agit bien d\'une sauvegarde DIF Pass valide.';

  @override
  String get settingsAuditSectionTitle => 'Statistiques d\'utilisation';

  @override
  String get settingsAuditExplanation =>
      'Enregistre localement les scans et les principales actions (création d\'événement, génération de tickets, import, sauvegarde) pour améliorer l\'application plus tard. Aucun nom, aucune donnée personnelle. Reste sur cet appareil sauf si vous exportez le fichier vous-même ou activez le partage ci-dessous. Désactivable et supprimable à tout moment.';

  @override
  String get settingsAuditToggleLabel =>
      'Activer les statistiques d\'utilisation';

  @override
  String get settingsAuditExportAction => 'Exporter les données d\'audit';

  @override
  String get settingsAuditDeleteAction => 'Supprimer les données d\'audit';

  @override
  String get settingsAuditDeleteConfirmTitle =>
      'Supprimer les données d\'audit ?';

  @override
  String get settingsAuditDeleteConfirmBody =>
      'Cette action supprime définitivement le journal d\'utilisation enregistré sur cet appareil.';

  @override
  String get settingsAuditDeleteSuccess => 'Données d\'audit supprimées';

  @override
  String get settingsAuditDeleteError =>
      'Échec de la suppression des données d\'audit';

  @override
  String get settingsAuditExportError =>
      'Échec de l\'export des données d\'audit';

  @override
  String get settingsAuditCloudToggleLabel =>
      'Partager des statistiques d\'usage anonymes';

  @override
  String get settingsAuditCloudExplanation =>
      'En plus de rester sur cet appareil, ces mêmes événements sont aussi envoyés à Google Analytics pour Firebase afin d\'améliorer l\'application pour tous les utilisateurs. Google Analytics enregistre alors aussi automatiquement l\'ouverture de l\'application, les sessions, les écrans et des informations sur l\'appareil. Utilise un identifiant d\'installation anonyme, jamais votre nom ou vos données. Nécessite que les statistiques d\'utilisation ci-dessus soient activées. Désactivable à tout moment. La réinitialisation change l\'identifiant sur cet appareil sans effacer les données déjà envoyées.';

  @override
  String get settingsAuditCloudDeleteAction =>
      'Réinitialiser les statistiques cloud';

  @override
  String get settingsAuditCloudDeleteSuccess =>
      'Identifiant statistique réinitialisé';

  @override
  String get settingsAuditCloudDeleteError =>
      'Échec de la réinitialisation des statistiques cloud';

  @override
  String get settingsPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get checkinTorchAction => 'Lampe torche';

  @override
  String get eventScanAction => 'Scanner les tickets';

  @override
  String get eventEditAction => 'Modifier l\'événement';

  @override
  String get ticketsSearchLabel => 'Rechercher par nom ou identifiant';

  @override
  String get ticketsOptionsLabel => 'Modèle et génération';
}
