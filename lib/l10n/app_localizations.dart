import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @ticketSamplePreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview ticket'**
  String get ticketSamplePreviewAction;

  /// No description provided for @ticketSampleName.
  ///
  /// In en, this message translates to:
  /// **'First Last'**
  String get ticketSampleName;

  /// No description provided for @ticketSampleValue.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get ticketSampleValue;

  /// No description provided for @eventFormShowOnTicketLabel.
  ///
  /// In en, this message translates to:
  /// **'Shown on ticket'**
  String get eventFormShowOnTicketLabel;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DIF Pass'**
  String get appTitle;

  /// No description provided for @eventsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsListTitle;

  /// No description provided for @eventsArchiveAction.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get eventsArchiveAction;

  /// No description provided for @eventsArchiveEventAction.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get eventsArchiveEventAction;

  /// No description provided for @eventsMoreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get eventsMoreActions;

  /// No description provided for @eventsBeneficiariesAction.
  ///
  /// In en, this message translates to:
  /// **'Beneficiaries'**
  String get eventsBeneficiariesAction;

  /// No description provided for @eventsCheckInAction.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get eventsCheckInAction;

  /// No description provided for @eventsTicketsAction.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get eventsTicketsAction;

  /// No description provided for @eventsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No events yet. Create one to get started.'**
  String get eventsEmptyState;

  /// No description provided for @eventsNewAction.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventsNewAction;

  /// No description provided for @eventsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading events.'**
  String get eventsLoadError;

  /// No description provided for @eventsArchiveError.
  ///
  /// In en, this message translates to:
  /// **'Could not archive this event.'**
  String get eventsArchiveError;

  /// No description provided for @eventsArchivedMessage.
  ///
  /// In en, this message translates to:
  /// **'Event archived.'**
  String get eventsArchivedMessage;

  /// No description provided for @eventFormTitleCreate.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventFormTitleCreate;

  /// No description provided for @eventFormTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventFormTitleEdit;

  /// No description provided for @eventFormNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eventFormNameLabel;

  /// No description provided for @eventFormNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get eventFormNameRequired;

  /// No description provided for @eventFormDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get eventFormDateLabel;

  /// No description provided for @eventFormLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get eventFormLocationLabel;

  /// No description provided for @eventFormLogoAction.
  ///
  /// In en, this message translates to:
  /// **'Choose a logo'**
  String get eventFormLogoAction;

  /// No description provided for @eventFormPresenceModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Presence mode'**
  String get eventFormPresenceModeLabel;

  /// No description provided for @eventFormPresenceModeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple presence'**
  String get eventFormPresenceModeSimple;

  /// No description provided for @eventFormPresenceModeMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple entries'**
  String get eventFormPresenceModeMultiple;

  /// No description provided for @eventFormCustomFieldsLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom fields'**
  String get eventFormCustomFieldsLabel;

  /// No description provided for @eventFormAddFieldAction.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get eventFormAddFieldAction;

  /// No description provided for @eventFormFieldLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get eventFormFieldLabelHint;

  /// No description provided for @eventFormFieldLabelRequired.
  ///
  /// In en, this message translates to:
  /// **'Field label is required'**
  String get eventFormFieldLabelRequired;

  /// No description provided for @eventFormCustomFieldsLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked: tickets already exist for this event'**
  String get eventFormCustomFieldsLocked;

  /// No description provided for @eventFormSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventFormSaveAction;

  /// No description provided for @eventFormLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this event.'**
  String get eventFormLoadError;

  /// No description provided for @eventFormSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save this event.'**
  String get eventFormSaveError;

  /// No description provided for @eventsArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archives'**
  String get eventsArchiveTitle;

  /// No description provided for @eventsArchiveEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No archived events'**
  String get eventsArchiveEmptyState;

  /// No description provided for @eventsRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get eventsRestoreAction;

  /// No description provided for @eventsRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Could not restore this event.'**
  String get eventsRestoreError;

  /// No description provided for @eventsRestoredMessage.
  ///
  /// In en, this message translates to:
  /// **'Event restored.'**
  String get eventsRestoredMessage;

  /// No description provided for @eventsDeletePermanentlyAction.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get eventsDeletePermanentlyAction;

  /// No description provided for @eventsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently?'**
  String get eventsDeleteConfirmTitle;

  /// No description provided for @eventsDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get eventsDeleteConfirmBody;

  /// No description provided for @eventsDeletePermanentlyError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this event.'**
  String get eventsDeletePermanentlyError;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetryAction;

  /// No description provided for @beneficiariesListTitle.
  ///
  /// In en, this message translates to:
  /// **'Beneficiaries'**
  String get beneficiariesListTitle;

  /// No description provided for @beneficiariesImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get beneficiariesImportAction;

  /// No description provided for @beneficiariesEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No beneficiaries yet. Add one or import a CSV file.'**
  String get beneficiariesEmptyState;

  /// No description provided for @beneficiariesNewAction.
  ///
  /// In en, this message translates to:
  /// **'New beneficiary'**
  String get beneficiariesNewAction;

  /// No description provided for @beneficiariesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading beneficiaries.'**
  String get beneficiariesLoadError;

  /// No description provided for @beneficiariesDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this beneficiary.'**
  String get beneficiariesDeleteError;

  /// No description provided for @beneficiariesDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this beneficiary?'**
  String get beneficiariesDeleteConfirmTitle;

  /// No description provided for @beneficiariesDeleteConfirmBodyWithTicket.
  ///
  /// In en, this message translates to:
  /// **'This beneficiary already has a generated ticket. Deleting them will also delete that ticket; any printed or shared copy will become invalid.'**
  String get beneficiariesDeleteConfirmBodyWithTicket;

  /// No description provided for @beneficiaryFormTitleCreate.
  ///
  /// In en, this message translates to:
  /// **'New beneficiary'**
  String get beneficiaryFormTitleCreate;

  /// No description provided for @beneficiaryFormTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit beneficiary'**
  String get beneficiaryFormTitleEdit;

  /// No description provided for @beneficiaryFormFieldNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get beneficiaryFormFieldNumberInvalid;

  /// No description provided for @beneficiaryFormPhotoAction.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get beneficiaryFormPhotoAction;

  /// No description provided for @beneficiaryFormPhotoRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get beneficiaryFormPhotoRemoveAction;

  /// No description provided for @beneficiaryFormPhotoSourceCameraAction.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get beneficiaryFormPhotoSourceCameraAction;

  /// No description provided for @beneficiaryFormPhotoSourceGalleryAction.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get beneficiaryFormPhotoSourceGalleryAction;

  /// No description provided for @beneficiaryFormLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this beneficiary.'**
  String get beneficiaryFormLoadError;

  /// No description provided for @beneficiaryFormSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save this beneficiary.'**
  String get beneficiaryFormSaveError;

  /// No description provided for @beneficiaryFormEditConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit this beneficiary?'**
  String get beneficiaryFormEditConfirmTitle;

  /// No description provided for @beneficiaryFormEditConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This beneficiary already has a generated ticket. Editing them may make that ticket\'s information inconsistent with their real details.'**
  String get beneficiaryFormEditConfirmBody;

  /// No description provided for @csvImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import beneficiaries'**
  String get csvImportTitle;

  /// No description provided for @csvImportPickFileAction.
  ///
  /// In en, this message translates to:
  /// **'Choose a CSV file'**
  String get csvImportPickFileAction;

  /// No description provided for @csvImportMappingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name column'**
  String get csvImportMappingNameLabel;

  /// No description provided for @csvImportIgnoreColumn.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get csvImportIgnoreColumn;

  /// No description provided for @csvImportImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get csvImportImportAction;

  /// No description provided for @csvImportResult.
  ///
  /// In en, this message translates to:
  /// **'{imported} beneficiaries imported, {skipped} skipped'**
  String csvImportResult(int imported, int skipped);

  /// No description provided for @csvImportPickError.
  ///
  /// In en, this message translates to:
  /// **'Could not read this CSV file.'**
  String get csvImportPickError;

  /// No description provided for @csvImportSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not import beneficiaries.'**
  String get csvImportSaveError;

  /// No description provided for @csvImportFieldsHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be able to map your file\'s columns to: Name, {fields}'**
  String csvImportFieldsHint(String fields);

  /// No description provided for @csvImportFieldsHintNameOnly.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be able to map your file\'s columns to the Name field.'**
  String get csvImportFieldsHintNameOnly;

  /// No description provided for @csvImportPreviewMoreRows.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more rows'**
  String csvImportPreviewMoreRows(int count);

  /// No description provided for @csvImportSchemaPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Expected format'**
  String get csvImportSchemaPreviewTitle;

  /// No description provided for @csvImportSchemaNameColumn.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get csvImportSchemaNameColumn;

  /// No description provided for @csvImportLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Reading the file...'**
  String get csvImportLoadingLabel;

  /// No description provided for @ticketsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get ticketsScreenTitle;

  /// No description provided for @ticketsTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Ticket template'**
  String get ticketsTemplateLabel;

  /// No description provided for @ticketsTemplateCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get ticketsTemplateCompact;

  /// No description provided for @ticketsTemplateStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get ticketsTemplateStandard;

  /// No description provided for @ticketsTemplateElegant.
  ///
  /// In en, this message translates to:
  /// **'Elegant'**
  String get ticketsTemplateElegant;

  /// No description provided for @ticketsGenerateAction.
  ///
  /// In en, this message translates to:
  /// **'Generate tickets'**
  String get ticketsGenerateAction;

  /// No description provided for @ticketsGenerateGenericAction.
  ///
  /// In en, this message translates to:
  /// **'Add generic tickets'**
  String get ticketsGenerateGenericAction;

  /// No description provided for @ticketsGenerateGenericDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'How many tickets?'**
  String get ticketsGenerateGenericDialogTitle;

  /// No description provided for @ticketsGenerateGenericCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of tickets'**
  String get ticketsGenerateGenericCountLabel;

  /// No description provided for @ticketsGenerateGenericCountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and 500'**
  String get ticketsGenerateGenericCountInvalid;

  /// No description provided for @ticketsGenerateGenericSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 generic ticket added} other{{count} generic tickets added}}'**
  String ticketsGenerateGenericSuccess(int count);

  /// No description provided for @ticketsGenerateGenericError.
  ///
  /// In en, this message translates to:
  /// **'Failed to add generic tickets'**
  String get ticketsGenerateGenericError;

  /// No description provided for @ticketsGenerateNoBeneficiariesHint.
  ///
  /// In en, this message translates to:
  /// **'Add beneficiaries before generating tickets.'**
  String get ticketsGenerateNoBeneficiariesHint;

  /// No description provided for @ticketsGenerateAllDoneHint.
  ///
  /// In en, this message translates to:
  /// **'All tickets have already been generated.'**
  String get ticketsGenerateAllDoneHint;

  /// No description provided for @ticketsEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet.'**
  String get ticketsEmptyState;

  /// No description provided for @ticketsCheckedInBadge.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get ticketsCheckedInBadge;

  /// No description provided for @ticketsCheckInCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 check-in} other{{count} check-ins}}'**
  String ticketsCheckInCount(int count);

  /// No description provided for @ticketsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong loading tickets.'**
  String get ticketsLoadError;

  /// No description provided for @ticketsGenerateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate tickets?'**
  String get ticketsGenerateConfirmTitle;

  /// No description provided for @ticketsGenerateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will lock custom-field editing for this event. This action cannot be undone.'**
  String get ticketsGenerateConfirmBody;

  /// No description provided for @ticketsGeneratedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ticket created} other{{count} tickets created}}'**
  String ticketsGeneratedCount(int count);

  /// No description provided for @ticketsExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export tickets'**
  String get ticketsExportAction;

  /// No description provided for @ticketsExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not export the tickets.'**
  String get ticketsExportError;

  /// No description provided for @ticketsShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get ticketsShareAction;

  /// No description provided for @ticketsPrintAction.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get ticketsPrintAction;

  /// No description provided for @ticketsShowDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date and place on the ticket'**
  String get ticketsShowDateLabel;

  /// No description provided for @customFieldTypeText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get customFieldTypeText;

  /// No description provided for @customFieldTypeNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get customFieldTypeNumber;

  /// No description provided for @ticketsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tickets exported.'**
  String get ticketsExportSuccess;

  /// No description provided for @ticketsTemplateUpdateError.
  ///
  /// In en, this message translates to:
  /// **'Could not change the ticket template.'**
  String get ticketsTemplateUpdateError;

  /// No description provided for @ticketsGenerateError.
  ///
  /// In en, this message translates to:
  /// **'Could not generate tickets.'**
  String get ticketsGenerateError;

  /// No description provided for @ticketPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ticketPreviewTitle;

  /// No description provided for @ticketPreviewShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share ticket'**
  String get ticketPreviewShareAction;

  /// No description provided for @ticketPreviewShareError.
  ///
  /// In en, this message translates to:
  /// **'Could not share the ticket.'**
  String get ticketPreviewShareError;

  /// No description provided for @ticketPreviewShareSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ticket shared.'**
  String get ticketPreviewShareSuccess;

  /// No description provided for @ticketPreviewGeneratedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Generated by'**
  String get ticketPreviewGeneratedByLabel;

  /// No description provided for @checkinManualEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Name or ticket ID'**
  String get checkinManualEntryLabel;

  /// No description provided for @checkinManualEntryAction.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkinManualEntryAction;

  /// No description provided for @checkinScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkinScreenTitle;

  /// No description provided for @checkinManualEntryToggleAction.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get checkinManualEntryToggleAction;

  /// No description provided for @checkinBackToScanAction.
  ///
  /// In en, this message translates to:
  /// **'Back to scanning'**
  String get checkinBackToScanAction;

  /// No description provided for @checkinCounterLabel.
  ///
  /// In en, this message translates to:
  /// **'{checkedIn}/{total} arrived'**
  String checkinCounterLabel(int checkedIn, int total);

  /// No description provided for @checkinAlreadyRecordedMessage.
  ///
  /// In en, this message translates to:
  /// **'Already checked in at {time}'**
  String checkinAlreadyRecordedMessage(String time);

  /// No description provided for @checkinNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Ticket not found'**
  String get checkinNotFoundMessage;

  /// No description provided for @checkinUnexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong recording the check-in.'**
  String get checkinUnexpectedError;

  /// No description provided for @checkinSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get checkinSkipAction;

  /// No description provided for @checkinHistoryAction.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get checkinHistoryAction;

  /// No description provided for @checkinHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance history'**
  String get checkinHistoryTitle;

  /// No description provided for @checkinHistoryEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No check-ins recorded yet.'**
  String get checkinHistoryEmptyState;

  /// No description provided for @checkinHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the history.'**
  String get checkinHistoryLoadError;

  /// No description provided for @settingsAction.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsAction;

  /// No description provided for @settingsImportAction.
  ///
  /// In en, this message translates to:
  /// **'Import backup'**
  String get settingsImportAction;

  /// No description provided for @settingsImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import this backup?'**
  String get settingsImportConfirmTitle;

  /// No description provided for @settingsImportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will replace all current data. This action cannot be undone.'**
  String get settingsImportConfirmBody;

  /// No description provided for @settingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsScreenTitle;

  /// No description provided for @settingsExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get settingsExportAction;

  /// No description provided for @settingsExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not export the backup.'**
  String get settingsExportError;

  /// No description provided for @settingsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported.'**
  String get settingsExportSuccess;

  /// No description provided for @settingsCheckinDelayLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-in confirmation delay'**
  String get settingsCheckinDelayLabel;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get settingsLanguageAuto;

  /// No description provided for @settingsLanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get settingsLanguageFrench;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsImportError.
  ///
  /// In en, this message translates to:
  /// **'Could not import this file. Make sure it is a valid DIF Pass backup.'**
  String get settingsImportError;

  /// No description provided for @settingsAuditSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics'**
  String get settingsAuditSectionTitle;

  /// No description provided for @settingsAuditExplanation.
  ///
  /// In en, this message translates to:
  /// **'Locally records scans and the main actions (event creation, ticket generation, import, backup) to improve the app later. No names, no personal data. Stays on this device unless you export the file yourself or turn on sharing below. Can be turned off and deleted at any time.'**
  String get settingsAuditExplanation;

  /// No description provided for @settingsAuditToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable usage statistics'**
  String get settingsAuditToggleLabel;

  /// No description provided for @settingsAuditExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export audit data'**
  String get settingsAuditExportAction;

  /// No description provided for @settingsAuditDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete audit data'**
  String get settingsAuditDeleteAction;

  /// No description provided for @settingsAuditDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete audit data?'**
  String get settingsAuditDeleteConfirmTitle;

  /// No description provided for @settingsAuditDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes the usage log recorded on this device.'**
  String get settingsAuditDeleteConfirmBody;

  /// No description provided for @settingsAuditDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Audit data deleted'**
  String get settingsAuditDeleteSuccess;

  /// No description provided for @settingsAuditDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete audit data'**
  String get settingsAuditDeleteError;

  /// No description provided for @settingsAuditExportError.
  ///
  /// In en, this message translates to:
  /// **'Failed to export audit data'**
  String get settingsAuditExportError;

  /// No description provided for @settingsAuditCloudToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Share anonymous usage statistics'**
  String get settingsAuditCloudToggleLabel;

  /// No description provided for @settingsAuditCloudExplanation.
  ///
  /// In en, this message translates to:
  /// **'In addition to staying on this device, these same events are also sent to Google Analytics for Firebase to help improve the app for everyone. Google Analytics then also automatically records app opens, sessions, screens and device information. Uses an anonymous installation identifier, never your name or your data. Requires the usage statistics toggle above to be on. Can be turned off at any time. Resetting changes the identifier on this device; it does not erase data already sent.'**
  String get settingsAuditCloudExplanation;

  /// No description provided for @settingsAuditCloudDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Reset cloud statistics'**
  String get settingsAuditCloudDeleteAction;

  /// No description provided for @settingsAuditCloudDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Statistics identifier reset'**
  String get settingsAuditCloudDeleteSuccess;

  /// No description provided for @settingsAuditCloudDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Failed to reset cloud statistics'**
  String get settingsAuditCloudDeleteError;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @checkinTorchAction.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get checkinTorchAction;

  /// No description provided for @eventScanAction.
  ///
  /// In en, this message translates to:
  /// **'Scan tickets'**
  String get eventScanAction;

  /// No description provided for @eventEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEditAction;

  /// No description provided for @ticketsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search by name or ticket ID'**
  String get ticketsSearchLabel;

  /// No description provided for @ticketsOptionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Template and generation'**
  String get ticketsOptionsLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
