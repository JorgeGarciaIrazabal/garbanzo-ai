import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('es'),
  ];

  /// Application name shown in the window/tab title.
  ///
  /// In en, this message translates to:
  /// **'Garbanzo AI'**
  String get appTitle;

  /// Label for the language settings section.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language name for English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Language name for Spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// Use the system language setting.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:713 (Text)
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// features/memory/widgets/memory_item_tile.dart:71 (Active)
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// features/rooms/widgets/add_agent_dialog.dart:264 (Text)
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// features/rooms/widgets/room_chat_view.dart:678 (Text); features/rooms/widgets/add_agent_dialog.dart:177 (Text)
  ///
  /// In en, this message translates to:
  /// **'Add agent'**
  String get addAgentTitle;

  /// features/rooms/widgets/room_chat_view.dart:645 (Text)
  ///
  /// In en, this message translates to:
  /// **'Agents'**
  String get agents;

  /// features/rooms/widgets/add_agent_dialog.dart:217 (Text)
  ///
  /// In en, this message translates to:
  /// **'Always respond'**
  String get alwaysRespond;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:613 (Text)
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// pages/login_page.dart:61 (Incorrect)
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password'**
  String get authErrorIncorrectEmailOrPassword;

  /// features/rooms/widgets/add_agent_dialog.dart:225 (Text)
  ///
  /// In en, this message translates to:
  /// **'Auto — jump in when relevant (LLM)'**
  String get autoJumpInWhenRelevantLlm;

  /// features/friends/pages/friends_page.dart:81 (Text); features/friends/pages/friends_page.dart:355 (Text)
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// features/friends/pages/friends_page.dart:314 (Text); features/friends/pages/friends_page.dart:355 (Text)
  ///
  /// In en, this message translates to:
  /// **'block'**
  String get blockLowercase;

  /// features/friends/pages/friends_page.dart:314 (Text)
  ///
  /// In en, this message translates to:
  /// **'Block sender'**
  String get blockSender;

  /// features/reports/widgets/submit_report_dialog.dart:158 (Text); features/memory/pages/memory_page.dart:50 (Text); features/memory/pages/memory_page.dart:85 (Text); and 31 more
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// features/settings/widgets/change_password_dialog.dart:144 (Text)
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// features/chat/widgets/style_picker.dart:169 (Chat); features/chat/widgets/style_picker.dart:687 (Text)
  ///
  /// In en, this message translates to:
  /// **'Chat style'**
  String get chatStyle;

  /// features/settings/widgets/update_section.dart:69 (Text)
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:600 (Text)
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// features/settings/widgets/update_dialog.dart:95 (Text)
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// features/microapps/widgets/micro_app_panel.dart:163 (Text)
  ///
  /// In en, this message translates to:
  /// **'Commit and deploy to GitHub Pages.'**
  String get commitAndDeployToGithubPages;

  /// features/chat/widgets/action_proposal_card.dart:241 (Text)
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// features/memory/pages/memory_page.dart:59 (Text); features/scheduled_actions/pages/scheduled_actions_page.dart:498 (Text); features/rooms/widgets/create_room_dialog.dart:95 (Text); and 2 more
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// features/memory/pages/memory_page.dart:123 (Text); features/scheduled_actions/pages/scheduled_actions_page.dart:284 (Text); features/chat/widgets/system_prompt_editor_dialog.dart:133 (Text); and 7 more
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// features/rooms/widgets/room_chat_view.dart:762 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete agent {name}? This cannot be undone.'**
  String deleteAgentConfirmation(String name);

  /// features/chat/widgets/system_prompt_editor_dialog.dart:125 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteTemplateTitle(String name);

  /// features/chat/widgets/system_prompt_editor_dialog.dart:718 (Text)
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// features/settings/widgets/update_section.dart:78 (Text)
  ///
  /// In en, this message translates to:
  /// **'Download & install'**
  String get downloadInstall;

  /// features/chat/widgets/style_picker.dart:1076 (Text)
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get edit;

  /// features/rooms/widgets/add_agent_dialog.dart:177 (Text)
  ///
  /// In en, this message translates to:
  /// **'Edit agent'**
  String get editAgentTitle;

  /// features/chat/widgets/style_picker.dart:1076 (Text)
  ///
  /// In en, this message translates to:
  /// **'Edit…'**
  String get editEllipsis;

  /// features/rooms/widgets/room_chat_view.dart:785 (Text)
  ///
  /// In en, this message translates to:
  /// **'Failed to delete agent: {error}'**
  String failedToDeleteAgent(String error);

  /// features/rooms/widgets/room_chat_view.dart:748 (Text)
  ///
  /// In en, this message translates to:
  /// **'Failed to remove member: {error}'**
  String failedToRemoveMember(String error);

  /// features/chat/widgets/system_prompt_editor_dialog.dart:688 (Text)
  ///
  /// In en, this message translates to:
  /// **'Feedback to apply:'**
  String get feedbackToApply;

  /// features/chat/widgets/chat_message_widget.dart:235 (From)
  ///
  /// In en, this message translates to:
  /// **'From your knowledge base'**
  String get fromYourKnowledgeBase;

  /// pages/login_page.dart:79 (Sign)
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get headingSignIn;

  /// features/admin/widgets/create_user_dialog.dart:116 (Text)
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get hintAtLeast6Characters;

  /// features/admin/widgets/mcp_server_dialog.dart:272 (Text)
  ///
  /// In en, this message translates to:
  /// **'Bearer …'**
  String get hintBearer;

  /// features/chat/widgets/style_picker.dart:1548 (Text)
  ///
  /// In en, this message translates to:
  /// **'Deep work, Quick answers…'**
  String get hintDeepWorkQuickAnswers;

  /// features/admin/widgets/mcp_server_dialog.dart:173 (Text)
  ///
  /// In en, this message translates to:
  /// **'e.g. filesystem'**
  String get hintEGFilesystem;

  /// features/settings/widgets/location_section.dart:159 (Text)
  ///
  /// In en, this message translates to:
  /// **'e.g. Madrid, Spain'**
  String get hintEGMadridSpain;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:695 (Text)
  ///
  /// In en, this message translates to:
  /// **'e.g. Make it friendlier'**
  String get hintEGMakeItFriendlier;

  /// features/rooms/widgets/create_room_dialog.dart:36 (Text)
  ///
  /// In en, this message translates to:
  /// **'e.g. Product brainstorm'**
  String get hintEGProductBrainstorm;

  /// features/memory/pages/memory_page.dart:41 (Text); features/memory/pages/memory_page.dart:76 (Text)
  ///
  /// In en, this message translates to:
  /// **'Enter memory content'**
  String get hintEnterMemoryContent;

  /// features/friends/pages/friends_page.dart:251 (Text)
  ///
  /// In en, this message translates to:
  /// **'friend@example.com'**
  String get hintFriendExampleCom;

  /// features/admin/widgets/create_user_dialog.dart:85 (Text)
  ///
  /// In en, this message translates to:
  /// **'Jane Doe'**
  String get hintJaneDoe;

  /// features/chat/widgets/remember_this_button.dart:78 (Text)
  ///
  /// In en, this message translates to:
  /// **'Memory content'**
  String get hintMemoryContent;

  /// features/rooms/widgets/room_chat_view.dart:230 (Text)
  ///
  /// In en, this message translates to:
  /// **'Message the room… (use @AgentName or @all)'**
  String get hintMessageTheRoomUseAgentnameOr;

  /// features/reports/widgets/submit_report_dialog.dart:125 (Text)
  ///
  /// In en, this message translates to:
  /// **'One-line summary'**
  String get hintOneLineSummary;

  /// features/chat/widgets/search_widget.dart:46 (Text)
  ///
  /// In en, this message translates to:
  /// **'Search conversations...'**
  String get hintSearchConversations;

  /// features/tools/pages/skills_library_page.dart:117 (Text)
  ///
  /// In en, this message translates to:
  /// **'Search tools…'**
  String get hintSearchTools;

  /// features/admin/widgets/mcp_server_dialog.dart:238 (Text)
  ///
  /// In en, this message translates to:
  /// **'/usr/bin/python3'**
  String get hintUsrBinPython3;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:435 (Text)
  ///
  /// In en, this message translates to:
  /// **'What should the assistant do?'**
  String get hintWhatShouldTheAssistantDo;

  /// features/rooms/widgets/add_agent_dialog.dart:202 (Text)
  ///
  /// In en, this message translates to:
  /// **'You are a friendly product strategist…'**
  String get hintYouAreAFriendlyProductStrategist;

  /// features/admin/widgets/create_user_dialog.dart:98 (Text); pages/login_page.dart:119 (Text)
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get hintYouExampleCom;

  /// features/memory/widgets/memory_item_tile.dart:71 (Active)
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// features/rooms/widgets/room_chat_view.dart:839 (Text)
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// features/rooms/widgets/add_agent_dialog.dart:186 (Text)
  ///
  /// In en, this message translates to:
  /// **'Agent name'**
  String get labelAgentName;

  /// features/admin/widgets/reports_tab.dart:153 (Text)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get labelAll;

  /// features/admin/widgets/reports_tab.dart:153 (Text)
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get labelAllLowercase;

  /// features/admin/widgets/mcp_server_dialog.dart:252 (Text)
  ///
  /// In en, this message translates to:
  /// **'Args (one per line)'**
  String get labelArgsOnePerLine;

  /// features/admin/widgets/mcp_server_dialog.dart:271 (Text)
  ///
  /// In en, this message translates to:
  /// **'Auth header'**
  String get labelAuthHeader;

  /// features/reports/widgets/submit_report_dialog.dart:104 (Text)
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get labelBug;

  /// features/settings/widgets/location_section.dart:158 (Text)
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get labelCity;

  /// features/microapps/widgets/micro_app_panel.dart:168 (Text)
  ///
  /// In en, this message translates to:
  /// **'Commit message (optional)'**
  String get labelCommitMessageOptional;

  /// features/settings/widgets/change_password_dialog.dart:113 (Text)
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get labelConfirmNewPassword;

  /// features/microapps/widgets/micro_app_view_native.dart:86 (Text)
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get labelCopyUrl;

  /// features/rooms/widgets/rooms_list_view.dart:365 (Text)
  ///
  /// In en, this message translates to:
  /// **'Create a room'**
  String get labelCreateARoom;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:525 (Text)
  ///
  /// In en, this message translates to:
  /// **'Create with AI'**
  String get labelCreateWithAi;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:461 (Text)
  ///
  /// In en, this message translates to:
  /// **'Cron expression'**
  String get labelCronExpression;

  /// features/settings/widgets/change_password_dialog.dart:71 (Text)
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get labelCurrentPassword;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:51 (Text); features/settings/pages/settings_page.dart:200 (Text)
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get labelDark;

  /// features/reports/widgets/submit_report_dialog.dart:139 (Text); features/admin/widgets/mcp_server_dialog.dart:185 (Text)
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get labelDescription;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:177 (Text); features/chat/widgets/system_prompt_editor_dialog.dart:337 (Text); features/rooms/widgets/create_room_dialog.dart:44 (Text)
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get labelDescriptionOptional;

  /// features/admin/widgets/users_tab.dart:129 (Text)
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get labelDisabled;

  /// features/settings/widgets/edit_profile_dialog.dart:106 (Text); features/admin/widgets/create_user_dialog.dart:97 (Text); pages/login_page.dart:118 (Text)
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get labelEmail;

  /// features/admin/widgets/mcp_server_dialog.dart:261 (Text)
  ///
  /// In en, this message translates to:
  /// **'Env (KEY=VALUE, one per line)'**
  String get labelEnvKeyValueOnePerLine;

  /// features/reports/widgets/submit_report_dialog.dart:109 (Text)
  ///
  /// In en, this message translates to:
  /// **'Feature'**
  String get labelFeature;

  /// features/settings/widgets/edit_profile_dialog.dart:97 (Text)
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get labelFullName;

  /// features/admin/widgets/create_user_dialog.dart:84 (Text)
  ///
  /// In en, this message translates to:
  /// **'Full name (optional)'**
  String get labelFullNameOptional;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:707 (Text)
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get labelGenerate;

  /// features/admin/widgets/mcp_server_dialog.dart:198 (Text)
  ///
  /// In en, this message translates to:
  /// **'HTTP'**
  String get labelHttp;

  /// features/rooms/widgets/room_chat_view.dart:642 (Text); features/rooms/widgets/room_chat_view.dart:803 (Text)
  ///
  /// In en, this message translates to:
  /// **'Invite members'**
  String get labelInviteMembers;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:46 (Text); features/settings/pages/settings_page.dart:195 (Text)
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get labelLight;

  /// features/notifications/pages/notifications_page.dart:39 (Text)
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get labelMarkAllRead;

  /// features/rooms/widgets/add_agent_dialog.dart:274 (Text); features/rooms/widgets/add_agent_dialog.dart:295 (Text); features/rooms/widgets/add_agent_dialog.dart:318 (Text)
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get labelModel;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:168 (Text); features/chat/widgets/system_prompt_editor_dialog.dart:328 (Text); features/chat/widgets/style_picker.dart:1547 (Text); and 2 more
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get labelName;

  /// Title and button label for starting a new conversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get labelNewChat;

  /// features/settings/widgets/change_password_dialog.dart:90 (Text)
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get labelNewPassword;

  /// features/chat/widgets/mobile_drawer.dart:294 (Text); features/chat/widgets/chat_sidebar.dart:204 (Text)
  ///
  /// In en, this message translates to:
  /// **'New Room'**
  String get labelNewRoom;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:449 (Text)
  ///
  /// In en, this message translates to:
  /// **'One-off'**
  String get labelOneOff;

  /// features/admin/widgets/create_user_dialog.dart:115 (Text)
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get labelPassword;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:434 (Text); features/chat/widgets/style_picker.dart:1426 (Text)
  ///
  /// In en, this message translates to:
  /// **'Prompt'**
  String get labelPrompt;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:186 (Text)
  ///
  /// In en, this message translates to:
  /// **'Prompt content'**
  String get labelPromptContent;

  /// features/rooms/widgets/add_agent_dialog.dart:392 (Text)
  ///
  /// In en, this message translates to:
  /// **'Prompt template'**
  String get labelPromptTemplate;

  /// features/microapps/widgets/micro_app_panel.dart:148 (Text); features/microapps/widgets/micro_app_panel.dart:180 (Text)
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get labelPublish;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:444 (Text)
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get labelRecurring;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:707 (Text)
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get labelRefine;

  /// features/chat/widgets/mobile_drawer.dart:165 (Text); features/chat/widgets/chat_sidebar.dart:154 (Text)
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get labelRooms;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:471 (Text)
  ///
  /// In en, this message translates to:
  /// **'Run at'**
  String get labelRunAt;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:560 (Text)
  ///
  /// In en, this message translates to:
  /// **'Save to library'**
  String get labelSaveToLibrary;

  /// features/friends/pages/friends_page.dart:269 (Text)
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get labelSend;

  /// features/tools/pages/skills_library_page.dart:265 (Text)
  ///
  /// In en, this message translates to:
  /// **'Show schema'**
  String get labelShowSchema;

  /// features/admin/widgets/mcp_server_dialog.dart:202 (Text)
  ///
  /// In en, this message translates to:
  /// **'SSE'**
  String get labelSse;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:533 (Text)
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get labelStop;

  /// features/chat/widgets/style_picker.dart:707 (Text)
  ///
  /// In en, this message translates to:
  /// **'Styles'**
  String get labelStyles;

  /// Header above the built-in/predefined styles section in the style picker.
  ///
  /// In en, this message translates to:
  /// **'Predefined'**
  String get labelPredefinedStyles;

  /// Header above the user-saved styles section in the style picker.
  ///
  /// In en, this message translates to:
  /// **'Your styles'**
  String get labelYourStyles;

  /// features/chat/widgets/style_picker.dart Prompts segment: create a new template.
  ///
  /// In en, this message translates to:
  /// **'New prompt'**
  String get labelNewPrompt;

  /// features/chat/widgets/style_picker.dart Prompts segment empty state.
  ///
  /// In en, this message translates to:
  /// **'No saved prompts yet. Tap \"New prompt\" to create one, or \"Create with AI\" to draft one.'**
  String get messageNoTemplatesYet;

  /// features/admin/widgets/models_tab.dart:165 (Text)
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get labelSync;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:56 (Text); features/settings/pages/settings_page.dart:205 (Text)
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get labelSystem;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:505 (Text)
  ///
  /// In en, this message translates to:
  /// **'System prompt'**
  String get labelSystemPrompt;

  /// features/rooms/widgets/add_agent_dialog.dart:201 (Text)
  ///
  /// In en, this message translates to:
  /// **'System prompt (optional)'**
  String get labelSystemPromptOptional;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:428 (Text)
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get labelTemplate;

  /// features/reports/widgets/submit_report_dialog.dart:124 (Text)
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get labelTitle;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:426 (Text)
  ///
  /// In en, this message translates to:
  /// **'Title (optional)'**
  String get labelTitleOptional;

  /// features/knowledge_base/pages/knowledge_base_page.dart:179 (Text)
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get labelUpload;

  /// features/admin/widgets/mcp_server_dialog.dart:222 (Text)
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get labelUrl;

  /// features/rooms/widgets/add_agent_dialog.dart:209 (Text)
  ///
  /// In en, this message translates to:
  /// **'When to respond'**
  String get labelWhenToRespond;

  /// features/usage/pages/usage_page.dart:41 (Text)
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get last12Months;

  /// features/usage/pages/usage_page.dart:39 (Text)
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// features/usage/pages/usage_page.dart:38 (Text)
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get last7Days;

  /// features/usage/pages/usage_page.dart:40 (Text)
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get last90Days;

  /// features/settings/widgets/update_banner.dart:51 (Text)
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// features/settings/widgets/update_section.dart:48 (Text)
  ///
  /// In en, this message translates to:
  /// **'Latest release: v{releaseVersion}'**
  String latestReleaseVersion(String releaseVersion);

  /// features/rooms/widgets/add_agent_dialog.dart:285 (Text)
  ///
  /// In en, this message translates to:
  /// **'Loading models…'**
  String get loadingModels;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:342 (Text)
  ///
  /// In en, this message translates to:
  /// **'Loading preferences…'**
  String get loadingPreferences;

  /// features/settings/widgets/drawer_sections/tools_picker.dart:86 (Text); features/rooms/widgets/add_agent_dialog.dart:447 (Text)
  ///
  /// In en, this message translates to:
  /// **'Loading tools…'**
  String get loadingTools;

  /// features/rooms/widgets/room_chat_view.dart:616 (Text)
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// features/chat/widgets/memory_toggle_widget.dart:63 (Text)
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory;

  /// features/microapps/widgets/micro_app_panel.dart:231 (Text)
  ///
  /// In en, this message translates to:
  /// **'Changes reverted'**
  String get messageChangesReverted;

  /// features/chat/widgets/chat_page.dart:422 (Text)
  ///
  /// In en, this message translates to:
  /// **'Conversation deleted'**
  String get messageConversationDeleted;

  /// features/settings/widgets/profile_section.dart:249 (Text)
  ///
  /// In en, this message translates to:
  /// **'Failed to remove profile picture'**
  String get messageFailedToRemoveProfilePicture;

  /// features/settings/widgets/profile_section.dart:230 (Text)
  ///
  /// In en, this message translates to:
  /// **'Failed to upload profile picture'**
  String get messageFailedToUploadProfilePicture;

  /// features/settings/widgets/change_password_dialog.dart:54 (Text)
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get messagePasswordUpdated;

  /// features/settings/widgets/profile_section.dart:243 (Text)
  ///
  /// In en, this message translates to:
  /// **'Profile picture removed'**
  String get messageProfilePictureRemoved;

  /// features/settings/widgets/profile_section.dart:224 (Text)
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated'**
  String get messageProfilePictureUpdated;

  /// features/tools/pages/skills_library_page.dart:226 (Text)
  ///
  /// In en, this message translates to:
  /// **'Schema copied'**
  String get messageSchemaCopied;

  /// features/chat/widgets/chat_page.dart:447 (Text)
  ///
  /// In en, this message translates to:
  /// **'Start a conversation first'**
  String get messageStartAConversationFirst;

  /// features/reports/widgets/submit_report_dialog.dart:75 (Text)
  ///
  /// In en, this message translates to:
  /// **'Thanks! Your report was submitted.'**
  String get messageThanksYourReportWasSubmitted;

  /// features/chat/widgets/style_picker.dart:535 (Text)
  ///
  /// In en, this message translates to:
  /// **'This removes the saved style, not any chats.'**
  String get messageThisRemovesTheSavedStyleNot;

  /// features/microapps/widgets/micro_app_panel.dart:43 (Text)
  ///
  /// In en, this message translates to:
  /// **'No app to display'**
  String get noAppToDisplay;

  /// features/usage/pages/usage_page.dart:255 (Text)
  ///
  /// In en, this message translates to:
  /// **'No daily data'**
  String get noDailyData;

  /// features/knowledge_base/pages/knowledge_base_page.dart:199 (Text)
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get noDocumentsYet;

  /// features/admin/widgets/models_tab.dart:77 (Text)
  ///
  /// In en, this message translates to:
  /// **'No models synced yet'**
  String get noModelsSyncedYet;

  /// features/chat/widgets/style_picker.dart:1448 (Text)
  ///
  /// In en, this message translates to:
  /// **'No template'**
  String get noTemplate;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:435 (Text); features/rooms/widgets/add_agent_dialog.dart:396 (Text)
  ///
  /// In en, this message translates to:
  /// **'— None —'**
  String get none;

  /// features/microapps/widgets/micro_app_panel.dart:260 (Text)
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// features/rooms/widgets/add_agent_dialog.dart:213 (Text)
  ///
  /// In en, this message translates to:
  /// **'On @mention only'**
  String get onMentionOnly;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:271 (Text)
  ///
  /// In en, this message translates to:
  /// **'Only switch between these — none means any'**
  String get onlySwitchBetweenTheseNoneMeans;

  /// features/settings/widgets/update_dialog.dart:91 (Text)
  ///
  /// In en, this message translates to:
  /// **'Release page'**
  String get releasePage;

  /// features/rooms/widgets/room_chat_view.dart:736 (Text); features/friends/pages/friends_page.dart:108 (Text)
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// features/friends/pages/friends_page.dart:354 (Text)
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get removeFriend;

  /// features/rooms/widgets/room_chat_view.dart:725 (Text)
  ///
  /// In en, this message translates to:
  /// **'Remove {userId} from this room?'**
  String removeMemberFromRoomMessage(String userId);

  /// features/tools/pages/skills_library_page.dart:73 (Text); features/usage/pages/usage_page.dart:73 (Text); features/rooms/widgets/add_agent_dialog.dart:309 (Text); and 4 more
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// features/microapps/widgets/micro_app_panel.dart:220 (Text)
  ///
  /// In en, this message translates to:
  /// **'Revert'**
  String get revert;

  /// features/rooms/widgets/add_agent_dialog.dart:221 (Text)
  ///
  /// In en, this message translates to:
  /// **'Round-robin (take turns)'**
  String get roundRobinTakeTurns;

  /// features/memory/pages/memory_page.dart:97 (Text); features/scheduled_actions/pages/scheduled_actions_page.dart:498 (Text); features/settings/widgets/edit_profile_dialog.dart:143 (Text); and 7 more
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// features/chat/widgets/message/edit_button.dart:46 (Text)
  ///
  /// In en, this message translates to:
  /// **'Save & rerun'**
  String get saveAndRerun;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:370 (Text)
  ///
  /// In en, this message translates to:
  /// **'Saved \"{name}\" to your library'**
  String savedToLibrary(String name);

  /// features/settings/widgets/settings_drawer.dart:43 (Text); features/settings/pages/settings_page.dart:92 (AppBar)
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// features/chat/widgets/style_picker.dart:1079 (Text)
  ///
  /// In en, this message translates to:
  /// **'Share with a friend…'**
  String get shareWithAFriend;

  /// features/reports/widgets/submit_report_dialog.dart:169 (Text)
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// features/admin/pages/admin_page.dart:42 (Tab)
  ///
  /// In en, this message translates to:
  /// **'MCP Servers'**
  String get tabMcpServers;

  /// features/admin/pages/admin_page.dart:43 (Tab)
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// features/admin/pages/admin_page.dart:40 (Tab)
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get tabUsers;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:406 (Text)
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// features/chat/widgets/style_picker.dart:1340 (Text); features/rooms/widgets/add_agent_dialog.dart:364 (Text)
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get thinking;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:367 (Text); features/settings/pages/settings_page.dart:479 (Text)
  ///
  /// In en, this message translates to:
  /// **'Account and system notifications'**
  String get titleAccountAndSystemNotifications;

  /// features/settings/widgets/profile_section.dart:78 (Text); features/settings/widgets/drawer_sections/pages_section.dart:80 (Text); features/admin/widgets/users_tab.dart:119 (Text); and 1 more
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get titleAdmin;

  /// features/admin/widgets/create_user_dialog.dart:144 (Text)
  ///
  /// In en, this message translates to:
  /// **'Admin privileges'**
  String get titleAdminPrivileges;

  /// features/settings/widgets/drawer_sections/tools_picker.dart:119 (Text); features/rooms/widgets/add_agent_dialog.dart:461 (Text)
  ///
  /// In en, this message translates to:
  /// **'All tools'**
  String get titleAllTools;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:39 (SectionHeader)
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get titleAppearance;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:214 (Text); features/settings/pages/settings_page.dart:403 (Text)
  ///
  /// In en, this message translates to:
  /// **'Auto-play responses'**
  String get titleAutoPlayResponses;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:221 (Text); features/settings/pages/settings_page.dart:410 (Text)
  ///
  /// In en, this message translates to:
  /// **'Auto-send after transcription'**
  String get titleAutoSendAfterTranscription;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:257 (Text)
  ///
  /// In en, this message translates to:
  /// **'Automatic language switching'**
  String get titleAutomaticLanguageSwitching;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:222 (Text)
  ///
  /// In en, this message translates to:
  /// **'Automatically send when voice input finishes'**
  String get titleAutomaticallySendWhenVoiceInputFinishes;

  /// features/friends/pages/friends_page.dart:64 (Text)
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get titleBlockUser;

  /// features/settings/widgets/drawer_sections/pages_section.dart:41 (Text)
  ///
  /// In en, this message translates to:
  /// **'Browse available MCP tools'**
  String get titleBrowseAvailableMcpTools;

  /// features/settings/widgets/change_password_dialog.dart:60 (Text); features/settings/widgets/profile_section.dart:101 (Text)
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get titleChangePassword;

  /// features/settings/widgets/drawer_sections/pages_section.dart:62 (Text); features/settings/pages/settings_page.dart:344 (Text)
  ///
  /// In en, this message translates to:
  /// **'Charts by model, conversation, day'**
  String get titleChartsByModelConversationDay;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:348 (Text); features/settings/pages/settings_page.dart:460 (Text)
  ///
  /// In en, this message translates to:
  /// **'Chat responses'**
  String get titleChatResponses;

  /// features/settings/widgets/profile_section.dart:133 (Text)
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get titleChoosePhoto;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:117 (Conversation); features/chat/widgets/system_prompt_banner.dart:51 (Conversation)
  ///
  /// In en, this message translates to:
  /// **'Conversation system prompt'**
  String get titleConversationSystemPrompt;

  /// features/admin/widgets/create_user_dialog.dart:69 (Text)
  ///
  /// In en, this message translates to:
  /// **'Create user'**
  String get titleCreateUser;

  /// features/settings/widgets/update_section.dart:24 (Text)
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get titleCurrentVersion;

  /// features/settings/pages/settings_page.dart:288 (Text)
  ///
  /// In en, this message translates to:
  /// **'Default model'**
  String get titleDefaultModel;

  /// features/rooms/widgets/room_chat_view.dart:761 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete agent?'**
  String get titleDeleteAgent;

  /// features/chat/widgets/conversation_list_widget.dart:157 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete Conversation?'**
  String get titleDeleteConversation;

  /// features/knowledge_base/pages/knowledge_base_page.dart:120 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete document'**
  String get titleDeleteDocument;

  /// features/admin/widgets/mcp_servers_tab.dart:72 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete MCP server?'**
  String get titleDeleteMcpServer;

  /// features/rooms/widgets/rooms_list_view.dart:97 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete room?'**
  String get titleDeleteRoom;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:272 (Text)
  ///
  /// In en, this message translates to:
  /// **'Delete scheduled action'**
  String get titleDeleteScheduledAction;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:83 (Text); features/settings/pages/settings_page.dart:237 (Text)
  ///
  /// In en, this message translates to:
  /// **'Display token counts and response time'**
  String get titleDisplayTokenCountsAndResponseTime;

  /// features/chat/widgets/message/edit_button.dart:28 (Text)
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get titleEditMessage;

  /// features/settings/widgets/profile_section.dart:88 (Text); features/settings/widgets/edit_profile_dialog.dart:87 (Text)
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get titleEditProfile;

  /// Dialog title for editing a saved style.
  ///
  /// In en, this message translates to:
  /// **'Edit style'**
  String get titleEditStyle;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:375 (Text); features/settings/pages/settings_page.dart:487 (Text)
  ///
  /// In en, this message translates to:
  /// **'Friend requests and accepts'**
  String get titleFriendRequestsAndAccepts;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:374 (Text); features/settings/pages/settings_page.dart:486 (Text)
  ///
  /// In en, this message translates to:
  /// **'Friend updates'**
  String get titleFriendUpdates;

  /// features/settings/widgets/drawer_sections/pages_section.dart:47 (Text); features/friends/pages/friends_page.dart:126 (Text)
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get titleFriends;

  /// features/settings/widgets/drawer_sections/pages_section.dart:33 (Text)
  ///
  /// In en, this message translates to:
  /// **'Knowledge base'**
  String get titleKnowledgeBase;

  /// features/knowledge_base/pages/knowledge_base_page.dart:145 (Text)
  ///
  /// In en, this message translates to:
  /// **'Knowledge Base'**
  String get titleKnowledgeBasePage;

  /// features/memory/pages/memory_page.dart:135 (Text); features/settings/widgets/drawer_sections/pages_section.dart:26 (Text)
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get titleMemories;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:239 (Text)
  ///
  /// In en, this message translates to:
  /// **'Memory & knowledge base'**
  String get titleMemoryKnowledgeBase;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:55 (SectionHeader)
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get titleModel;

  /// features/rooms/widgets/add_agent_dialog.dart:235 (Text)
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get titleModerator;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:267 (Text)
  ///
  /// In en, this message translates to:
  /// **'My languages'**
  String get titleMyLanguages;

  /// features/rooms/widgets/create_room_dialog.dart:26 (Text)
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get titleNewRoom;

  /// features/settings/widgets/settings_drawer.dart:173 (Text); features/settings/widgets/drawer_sections/app_settings_section.dart:329 (Notifications); features/notifications/pages/notifications_page.dart:31 (Text)
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get titleNotifications;

  /// features/settings/widgets/settings_drawer.dart:61 (Text)
  ///
  /// In en, this message translates to:
  /// **'Open full settings'**
  String get titleOpenFullSettings;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:118 (Overrides); features/chat/widgets/system_prompt_banner.dart:52 (Overrides)
  ///
  /// In en, this message translates to:
  /// **'Overrides your global default for this conversation only.'**
  String get titleOverridesYourGlobalDefaultForThis;

  /// features/settings/widgets/settings_drawer.dart:76 (GroupHeader)
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get titlePages;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:213 (SectionHeader)
  ///
  /// In en, this message translates to:
  /// **'Personal context'**
  String get titlePersonalContext;

  /// features/settings/widgets/settings_drawer.dart:62 (Text)
  ///
  /// In en, this message translates to:
  /// **'Profile, appearance, models, and more'**
  String get titleProfileAppearanceModelsAndMore;

  /// features/microapps/widgets/micro_app_panel.dart:159 (Text)
  ///
  /// In en, this message translates to:
  /// **'Publish changes'**
  String get titlePublishChanges;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:215 (Text); features/settings/pages/settings_page.dart:404 (Text)
  ///
  /// In en, this message translates to:
  /// **'Read aloud new assistant messages'**
  String get titleReadAloudNewAssistantMessages;

  /// features/chat/widgets/remember_this_button.dart:65 (Text)
  ///
  /// In en, this message translates to:
  /// **'Remember This'**
  String get titleRememberThis;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:358 (Text); features/settings/pages/settings_page.dart:470 (Text)
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get titleReminders;

  /// features/settings/widgets/drawer_sections/pages_section.dart:55 (Text)
  ///
  /// In en, this message translates to:
  /// **'Reminders and recurring prompts'**
  String get titleRemindersAndRecurringPrompts;

  /// features/friends/pages/friends_page.dart:92 (Text)
  ///
  /// In en, this message translates to:
  /// **'Remove Friend'**
  String get titleRemoveFriend;

  /// features/rooms/widgets/room_chat_view.dart:724 (Text)
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get titleRemoveMember;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:258 (Text)
  ///
  /// In en, this message translates to:
  /// **'Reply in the language you speak (Talk Mode)'**
  String get titleReplyInTheLanguageYouSpeak;

  /// features/settings/widgets/drawer_sections/pages_section.dart:69 (Text)
  ///
  /// In en, this message translates to:
  /// **'Report a bug or idea'**
  String get titleReportABugOrIdea;

  /// features/reports/widgets/submit_report_dialog.dart:93 (Text)
  ///
  /// In en, this message translates to:
  /// **'Report a bug or request a feature'**
  String get titleReportABugOrRequestA;

  /// features/friends/pages/friends_page.dart:328 (Text)
  ///
  /// In en, this message translates to:
  /// **'request pending'**
  String get titleRequestPending;

  /// features/microapps/widgets/micro_app_panel.dart:209 (Text)
  ///
  /// In en, this message translates to:
  /// **'Revert all changes?'**
  String get titleRevertAllChanges;

  /// features/chat/widgets/system_prompt_editor_dialog.dart:321 (Text)
  ///
  /// In en, this message translates to:
  /// **'Save prompt to library'**
  String get titleSavePromptToLibrary;

  /// features/chat/widgets/style_picker.dart:1535 (Text)
  ///
  /// In en, this message translates to:
  /// **'Save style'**
  String get titleSaveStyle;

  /// features/settings/pages/settings_page.dart:428 (Text)
  ///
  /// In en, this message translates to:
  /// **'Saved memories'**
  String get titleSavedMemories;

  /// features/scheduled_actions/pages/scheduled_actions_page.dart:30 (Text); features/settings/widgets/drawer_sections/pages_section.dart:54 (Text)
  ///
  /// In en, this message translates to:
  /// **'Scheduled actions'**
  String get titleScheduledActions;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:359 (Text); features/settings/pages/settings_page.dart:471 (Text)
  ///
  /// In en, this message translates to:
  /// **'Scheduled reminders and check-ins'**
  String get titleScheduledRemindersAndCheckIns;

  /// features/settings/widgets/drawer_sections/pages_section.dart:70 (Text)
  ///
  /// In en, this message translates to:
  /// **'Send feedback straight to the admins'**
  String get titleSendFeedbackStraightToTheAdmins;

  /// features/settings/widgets/drawer_sections/pages_section.dart:48 (Text)
  ///
  /// In en, this message translates to:
  /// **'Send requests and manage your friends'**
  String get titleSendRequestsAndManageYourFriends;

  /// features/settings/widgets/location_section.dart:152 (Text)
  ///
  /// In en, this message translates to:
  /// **'Set your location'**
  String get titleSetYourLocation;

  /// features/settings/widgets/location_section.dart:50 (Text)
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get titleShareCoarseLocation;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:82 (Text); features/settings/pages/settings_page.dart:236 (Text)
  ///
  /// In en, this message translates to:
  /// **'Show message metadata'**
  String get titleShowMessageMetadata;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:89 (Text); features/settings/pages/settings_page.dart:243 (Text)
  ///
  /// In en, this message translates to:
  /// **'Show system prompt in thread'**
  String get titleShowSystemPromptInThread;

  /// features/settings/widgets/profile_section.dart:112 (Text)
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get titleSignOut;

  /// features/tools/pages/skills_library_page.dart:109 (Text); features/settings/widgets/drawer_sections/pages_section.dart:40 (Text)
  ///
  /// In en, this message translates to:
  /// **'Skills library'**
  String get titleSkillsLibrary;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:197 (Text); features/settings/pages/settings_page.dart:390 (Text)
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get titleSpeed;

  /// features/settings/widgets/drawer_sections/tools_picker.dart:30 (Text)
  ///
  /// In en, this message translates to:
  /// **'Start a conversation to pick tools'**
  String get titleStartAConversationToPickTools;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:240 (Text)
  ///
  /// In en, this message translates to:
  /// **'Start a conversation to toggle injection'**
  String get titleStartAConversationToToggleInjection;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:366 (Text); features/settings/pages/settings_page.dart:478 (Text)
  ///
  /// In en, this message translates to:
  /// **'System alerts'**
  String get titleSystemAlerts;

  /// features/settings/widgets/profile_section.dart:142 (Text)
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get titleTakePhoto;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:231 (Text)
  ///
  /// In en, this message translates to:
  /// **'Talk over the AI to interrupt (Talk Mode)'**
  String get titleTalkOverTheAiToInterrupt;

  /// features/settings/widgets/location_section.dart:66 (Text)
  ///
  /// In en, this message translates to:
  /// **'Tap to update or correct'**
  String get titleTapToUpdateOrCorrect;

  /// features/settings/widgets/settings_drawer.dart:79 (GroupHeader); features/settings/widgets/drawer_sections/conversation_section.dart:156 (Text)
  ///
  /// In en, this message translates to:
  /// **'This conversation'**
  String get titleThisConversation;

  /// features/settings/widgets/drawer_sections/pages_section.dart:61 (Text); features/settings/pages/settings_page.dart:343 (Text); features/usage/pages/usage_page.dart:30 (Text)
  ///
  /// In en, this message translates to:
  /// **'Token usage'**
  String get titleTokenUsage;

  /// features/settings/widgets/drawer_sections/tools_picker.dart:27 (SectionHeader); features/settings/widgets/drawer_sections/tools_picker.dart:29 (Text); features/settings/widgets/drawer_sections/tools_picker.dart:74 (SectionHeader); and 1 more
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get titleTools;

  /// features/settings/widgets/profile_section.dart:89 (Text)
  ///
  /// In en, this message translates to:
  /// **'Update name and email'**
  String get titleUpdateNameAndEmail;

  /// features/settings/widgets/drawer_sections/pages_section.dart:34 (Text)
  ///
  /// In en, this message translates to:
  /// **'Upload documents for retrieval across chats'**
  String get titleUploadDocumentsForRetrievalAcrossChats;

  /// features/chat/widgets/style_picker.dart:1557 (Text)
  ///
  /// In en, this message translates to:
  /// **'Use for new chats'**
  String get titleUseForNewChats;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:227 (Text)
  ///
  /// In en, this message translates to:
  /// **'Use knowledge base'**
  String get titleUseKnowledgeBase;

  /// features/settings/widgets/drawer_sections/conversation_section.dart:216 (Text)
  ///
  /// In en, this message translates to:
  /// **'Use memory'**
  String get titleUseMemory;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:162 (SectionHeader); features/settings/widgets/drawer_sections/app_settings_section.dart:165 (Text); features/settings/pages/settings_page.dart:360 (Text)
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get titleVoice;

  /// features/settings/widgets/drawer_sections/app_settings_section.dart:230 (Text)
  ///
  /// In en, this message translates to:
  /// **'Voice interruption'**
  String get titleVoiceInterruption;

  /// features/settings/widgets/drawer_sections/pages_section.dart:27 (Text)
  ///
  /// In en, this message translates to:
  /// **'What the assistant has learned about you'**
  String get titleWhatTheAssistantHasLearnedAbout;

  /// features/rooms/widgets/room_message_bubble.dart:348 (You); features/admin/widgets/users_tab.dart:139 (Text)
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get titleYou;

  /// features/admin/widgets/mcp_server_dialog.dart:191 (Text)
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// features/rooms/widgets/room_chat_view.dart:460 (Text)
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// features/settings/pages/settings_page.dart:399 (Text)
  ///
  /// In en, this message translates to:
  /// **'{speed}x'**
  String ttsSpeedValue(String speed);

  /// features/friends/pages/friends_page.dart:409 (Text)
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// features/settings/widgets/update_banner.dart:64 (Text)
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// features/settings/widgets/update_dialog.dart:33 (Text)
  ///
  /// In en, this message translates to:
  /// **'Update to v{releaseVersion}'**
  String updateToVersion(String releaseVersion);

  /// features/chat/widgets/style_picker.dart:1016 (Used)
  ///
  /// In en, this message translates to:
  /// **'Used for new chats'**
  String get usedForNewChats;

  /// features/settings/widgets/change_password_dialog.dart:83 (Required)
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get validationErrorRequired;

  /// features/friends/pages/friends_page.dart:296 (Text)
  ///
  /// In en, this message translates to:
  /// **'wants to be your friend'**
  String get wantsToBeYourFriend;

  /// Tooltip for password visibility toggle (show).
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip for password visibility toggle (hide).
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Validator message when password field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get validatorEnterPassword;

  /// Validator message when password is too short.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {length} characters'**
  String validatorPasswordMinLength(String length);

  /// Validator message when email field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get validatorEnterEmail;

  /// Validator message when email is invalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get validatorEnterValidEmail;

  /// Tooltip for refresh icon button.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get tooltipRefresh;

  /// Generic more-options tooltip.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tooltipMore;

  /// Tooltip for report status menu.
  ///
  /// In en, this message translates to:
  /// **'Set status'**
  String get tooltipSetStatus;

  /// Tooltip for style card popup menu.
  ///
  /// In en, this message translates to:
  /// **'Style options'**
  String get tooltipStyleOptions;

  /// Tooltip for MCP server test button.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get tooltipTestConnection;

  /// Tooltip for edit button.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tooltipEdit;

  /// Tooltip for delete button requiring long press.
  ///
  /// In en, this message translates to:
  /// **'Delete (long-press)'**
  String get tooltipDeleteLongPress;

  /// Tooltip for style picker close button.
  ///
  /// In en, this message translates to:
  /// **'Close panel'**
  String get tooltipClosePanel;

  /// Tooltip for new scheduled action FAB.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get tooltipNew;

  /// Tooltip for settings close button.
  ///
  /// In en, this message translates to:
  /// **'Close settings'**
  String get tooltipCloseSettings;

  /// Tooltip for friend tile popup menu.
  ///
  /// In en, this message translates to:
  /// **'Friend actions'**
  String get tooltipFriendActions;

  /// Tooltip for outgoing request cancel button.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get tooltipCancelRequest;

  /// Tooltip for accept share button.
  ///
  /// In en, this message translates to:
  /// **'Accept share'**
  String get tooltipAcceptShare;

  /// Tooltip for decline share button.
  ///
  /// In en, this message translates to:
  /// **'Decline share'**
  String get tooltipDeclineShare;

  /// Tooltip for accept friend request button.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get tooltipAccept;

  /// Tooltip for decline friend request button.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get tooltipDecline;

  /// Label for thinking level Medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get labelMedium;

  /// New model badge in admin models tab.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get labelNewBadge;

  /// Empty state for MCP servers tab.
  ///
  /// In en, this message translates to:
  /// **'No MCP servers configured'**
  String get messageNoMcpServersConfigured;

  /// Hint for adding MCP server.
  ///
  /// In en, this message translates to:
  /// **'Use the + button to add one.'**
  String get messageUsePlusButtonToAddOne;

  /// Hint for syncing models in admin.
  ///
  /// In en, this message translates to:
  /// **'Tap the sync button to discover models from the provider.'**
  String get messageTapSyncToDiscoverModels;

  /// Tooltip for unmute in Talk Mode.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get messageUnmute;

  /// Tooltip for hang-up in Talk Mode.
  ///
  /// In en, this message translates to:
  /// **'End call'**
  String get messageEndCall;

  /// Ephemeral system instruction sent only with Talk Mode turns.
  ///
  /// In en, this message translates to:
  /// **'You are responding in Talk Mode, a live spoken conversation. Write for listening: be concise, natural, and direct. Avoid formatting that sounds awkward aloud—Markdown, tables, long lists, raw URLs, or code—unless the user explicitly asks for it. Keep any necessary source attribution brief and natural. Reply in the language the user is speaking. Do not mention these instructions or Talk Mode.'**
  String get talkModeSystemInstruction;

  /// Talk Mode retry hint.
  ///
  /// In en, this message translates to:
  /// **'Tap the circle to retry'**
  String get messageTapCircleToRetry;

  /// Talk Mode language menu Auto item.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get messageAuto;

  /// Talk Mode language tooltip when auto.
  ///
  /// In en, this message translates to:
  /// **'Call language: Auto'**
  String get messageCallLanguageAuto;

  /// Talk Mode language tooltip when pinned.
  ///
  /// In en, this message translates to:
  /// **'Call language: {language}'**
  String messageCallLanguageNamed(String language);

  /// Fallback when test result error is missing.
  ///
  /// In en, this message translates to:
  /// **'unknown error'**
  String get messageUnknownError;

  /// Snackbar while models are syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing models from provider…'**
  String get messageSyncingModels;

  /// Capability badge label.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get labelTools;

  /// Capability badge label.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get labelThinking;

  /// Usage page messages label.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get labelMessages;

  /// Usage page section by model.
  ///
  /// In en, this message translates to:
  /// **'By model'**
  String get titleUsageByModel;

  /// Generic enabled label.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get labelEnabled;

  /// MCP transport stdio.
  ///
  /// In en, this message translates to:
  /// **'stdio'**
  String get labelStdio;

  /// MCP server command label.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get labelCommand;

  /// Subtitle for admin page in settings drawer.
  ///
  /// In en, this message translates to:
  /// **'Users, models, MCP servers, reports'**
  String get messageAdminPanelSubtitle;

  /// Create user admin privileges subtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow this user to manage users and MCP servers'**
  String get messageAllowAdminPrivileges;

  /// MCP server enabled switch subtitle.
  ///
  /// In en, this message translates to:
  /// **'Disabled servers are ignored by the agent'**
  String get messageDisabledServersIgnored;

  /// Settings page section label.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get titleProfile;

  /// Settings page section label.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get titleModels;

  /// Settings page section label.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get titleMemory;

  /// Settings page section label.
  ///
  /// In en, this message translates to:
  /// **'Software update'**
  String get titleSoftwareUpdate;

  /// Hint text in memory settings section.
  ///
  /// In en, this message translates to:
  /// **'Memories are managed from the chat screen via the memory page. Open the chat to review, edit, or delete them.'**
  String get messageSavedMemoriesHint;

  /// Thinking control unsupported hint.
  ///
  /// In en, this message translates to:
  /// **'Not supported by this model'**
  String get messageNotSupportedByThisModel;

  /// Empty state when no models at all.
  ///
  /// In en, this message translates to:
  /// **'No models available.'**
  String get messageNoModelsAvailable;

  /// Style picker segmented button label.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get labelCustomize;

  /// Label above AI prompt generator intent field.
  ///
  /// In en, this message translates to:
  /// **'Describe what you want the prompt to do:'**
  String get messageGenerateHint;

  /// Title of AI refine panel.
  ///
  /// In en, this message translates to:
  /// **'Refine draft'**
  String get messageRefineDraft;

  /// Hint for AI prompt generator intent field.
  ///
  /// In en, this message translates to:
  /// **'e.g. A sarcastic coding mentor that keeps answers short'**
  String get hintSarcasticCodingMentor;

  /// Label shown while AI generates a prompt.
  ///
  /// In en, this message translates to:
  /// **'Generating…'**
  String get messageGenerating;

  /// Generic network/connection error message.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server — check your connection and try again.'**
  String get messageCouldNotReachServer;

  /// Snackbar after email change.
  ///
  /// In en, this message translates to:
  /// **'Email updated. Please sign in again with the new address.'**
  String get messageEmailUpdatedSignInAgain;

  /// Edit profile email warning.
  ///
  /// In en, this message translates to:
  /// **'Changing email signs you out'**
  String get messageChangingEmailSignsYouOut;

  /// Empty friends list hint.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Send a request by email above.'**
  String get messageNoFriendsYet;

  /// Card title in friends page.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get messageAddAFriend;

  /// Talk mode language always label.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get labelAlways;

  /// App bar back label in some contexts.
  ///
  /// In en, this message translates to:
  /// **'Back to chat'**
  String get messageBackToChat;

  /// Hint to start chatting.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get messageStartAConversation;

  /// Chat input placeholder example.
  ///
  /// In en, this message translates to:
  /// **'Explain quantum computing in simple terms'**
  String get messageExplainQuantumComputing;

  /// Attachment menu camera/gallery option.
  ///
  /// In en, this message translates to:
  /// **'Attach photos or files'**
  String get messageAttachPhotosOrFiles;

  /// Update banner message.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available'**
  String get messageNewerVersionAvailable;

  /// Update status checking label.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get messageCheckingForUpdates;

  /// Update status downloading label.
  ///
  /// In en, this message translates to:
  /// **'Downloading update…'**
  String get messageDownloadingUpdate;

  /// Update install failure label.
  ///
  /// In en, this message translates to:
  /// **'Install failed'**
  String get messageInstallFailed;

  /// Dismiss button label.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get labelDismiss;

  /// Generic copy tooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get tooltipCopy;

  /// Message branch tooltip.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get tooltipBranch;

  /// Copy message tooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy message to clipboard'**
  String get tooltipCopyMessage;

  /// Regenerate confirmation dialog content.
  ///
  /// In en, this message translates to:
  /// **'Delete this response and generate a new one'**
  String get messageDeleteResponseRegenerate;

  /// Regenerate confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get messageRegenerateTitle;

  /// Calm inline room status while a transient socket reconnect is in progress.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get messageRoomReconnecting;

  /// Brief inline room status after a socket reconnect succeeds.
  ///
  /// In en, this message translates to:
  /// **'Back online'**
  String get messageRoomBackOnline;

  /// Inline room status after automatic socket retries are exhausted.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reconnect.'**
  String get messageRoomReconnectFailed;

  /// Inline room status when the server permanently closes the socket.
  ///
  /// In en, this message translates to:
  /// **'Connection ended.'**
  String get messageRoomConnectionEnded;

  /// Memory FAB tooltip.
  ///
  /// In en, this message translates to:
  /// **'Create memory'**
  String get messageCreateMemory;

  /// Memory page app bar title.
  ///
  /// In en, this message translates to:
  /// **'Create Memory'**
  String get titleCreateMemoryAction;

  /// Memory page edit title.
  ///
  /// In en, this message translates to:
  /// **'Edit Memory'**
  String get titleEditMemoryAction;

  /// Memory page delete title.
  ///
  /// In en, this message translates to:
  /// **'Delete Memory'**
  String get titleDeleteMemoryAction;

  /// Memory page empty action.
  ///
  /// In en, this message translates to:
  /// **'Create new memory'**
  String get messageCreateNewMemory;

  /// Memory list empty state.
  ///
  /// In en, this message translates to:
  /// **'No memories yet.'**
  String get messageNoMemoriesYet;

  /// Room members section header.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get titleRoomMembers;

  /// Room agents section header.
  ///
  /// In en, this message translates to:
  /// **'Agents'**
  String get titleRoomAgents;

  /// Room/conversation muted tooltip.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get messageRoomMuted;

  /// Room delete menu item.
  ///
  /// In en, this message translates to:
  /// **'Delete room'**
  String get messageDeleteRoom;

  /// Share prompt template tooltip.
  ///
  /// In en, this message translates to:
  /// **'Share \"{name}\" with a friend'**
  String tooltipSharePromptWithFriend(String name);

  /// Edit template tooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit \"{name}\"'**
  String tooltipEditTemplate(String name);

  /// Delete template tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"'**
  String tooltipDeleteTemplate(String name);

  /// Edit message tooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit this message and rerun the conversation from here'**
  String get messageEditThisMessage;

  /// Edit profile email validator.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get messageEmailRequired;

  /// Change password confirm validator.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get messagePasswordsDoNotMatch;

  /// Fallback edit profile error.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get messageFailedToUpdateProfile;

  /// Fallback change password error.
  ///
  /// In en, this message translates to:
  /// **'Failed to change password'**
  String get messageFailedToChangePassword;

  /// Comma-separated abbreviated month names.
  ///
  /// In en, this message translates to:
  /// **'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec'**
  String get labelMonthNames;

  /// Formatted timestamp string.
  ///
  /// In en, this message translates to:
  /// **'{month} {day}, {year} • {hour}:{minute} {amPm}'**
  String messageMonthDayYearTime(
    String month,
    String day,
    String year,
    String hour,
    String minute,
    String amPm,
  );

  /// Mute duration 1 week.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get labelOneWeek;

  /// Mute duration 8 hours.
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get labelEightHours;

  /// Memory item edit tooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit memory'**
  String get tooltipEditMemory;

  /// Memory item delete tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete memory'**
  String get tooltipDeleteMemory;

  /// Memory item deactivate tooltip.
  ///
  /// In en, this message translates to:
  /// **'Deactivate memory'**
  String get tooltipDeactivateMemory;

  /// Memory item activate tooltip.
  ///
  /// In en, this message translates to:
  /// **'Activate memory'**
  String get tooltipActivateMemory;

  /// Generic tool label.
  ///
  /// In en, this message translates to:
  /// **'tool'**
  String get messageTool;

  /// Drag and drop attachment hint.
  ///
  /// In en, this message translates to:
  /// **'Drop files to attach'**
  String get messageDropFilesHere;

  /// Generic close label.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get labelClose;

  /// Button label to retry loading the micro-app in the WebView panel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get labelRetry;

  /// Geolocation resolve error.
  ///
  /// In en, this message translates to:
  /// **'Could not resolve your location'**
  String get messageCouldNotResolveLocation;

  /// Fallback geolocation error.
  ///
  /// In en, this message translates to:
  /// **'Failed to resolve your location'**
  String get messageFailedToResolveLocation;

  /// Warning shown before discarding all uncommitted microapp changes.
  ///
  /// In en, this message translates to:
  /// **'Discard every uncommitted change in your workspace. This cannot be undone.'**
  String get messageRevertAllChangesWarning;

  /// Label on the remember-this button.
  ///
  /// In en, this message translates to:
  /// **'Remember'**
  String get labelRemember;

  /// Explanation in remember dialog.
  ///
  /// In en, this message translates to:
  /// **'Save this content as a memory for future reference:'**
  String get messageRememberDescription;

  /// Success snackbar after saving memory.
  ///
  /// In en, this message translates to:
  /// **'Memory saved successfully'**
  String get messageMemorySaved;

  /// Error snackbar after saving memory.
  ///
  /// In en, this message translates to:
  /// **'Failed to save memory: {error}'**
  String messageFailedToSaveMemory(String error);

  /// Voice recording duration label.
  ///
  /// In en, this message translates to:
  /// **'Recording {duration}'**
  String messageRecording(String duration);

  /// Room microphone tooltip for starting an audio note.
  ///
  /// In en, this message translates to:
  /// **'Record audio note'**
  String get labelRecordAudioNote;

  /// Room microphone tooltip while an audio note is recording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get labelStopRecording;

  /// Accessible label for a playable room audio note.
  ///
  /// In en, this message translates to:
  /// **'Audio note'**
  String get labelAudioNote;

  /// Audio playback action.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get labelPlay;

  /// Audio playback action.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get labelPause;

  /// Error shown when recording, transcription, or upload fails.
  ///
  /// In en, this message translates to:
  /// **'Could not send the audio note'**
  String get messageAudioNoteSendFailed;

  /// Error shown when raw room audio cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the audio note'**
  String get messageAudioNoteLoadFailed;

  /// Error snackbar after deleting room.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete room: {error}'**
  String messageFailedToDeleteRoom(String error);

  /// Undo action label on snackbar.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get labelUndo;

  /// Empty state in saved styles list.
  ///
  /// In en, this message translates to:
  /// **'No saved styles yet. Create a style with a name and instructions to use it in any chat.'**
  String get messageNoSavedStylesYet;

  /// Error snackbar listing rejected oversized files.
  ///
  /// In en, this message translates to:
  /// **'Files too large:\n{files}'**
  String messageFilesTooLarge(String files);

  /// Theme section title.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get titleTheme;

  /// Subtitle for show-system-prompt toggle.
  ///
  /// In en, this message translates to:
  /// **'Display the active system prompt above the conversation'**
  String get titleDisplaySystemPrompt;

  /// Memory creation timestamp label.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String messageCreatedAt(String date);

  /// Update dialog content.
  ///
  /// In en, this message translates to:
  /// **'You have v{currentVersion}. The app restarts after installing.'**
  String messageUpdateRestartAfterInstall(String currentVersion);

  /// Android update dialog content before launching the system installer.
  ///
  /// In en, this message translates to:
  /// **'You have v{currentVersion}. Android will ask you to confirm the installation.'**
  String messageUpdateAndroidConfirm(String currentVersion);

  /// Status label while Android owns the package installation flow.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Android to finish installing…'**
  String get messageInstallAndroidConfirm;

  /// Instructions after opening Android's per-source package install permission.
  ///
  /// In en, this message translates to:
  /// **'Allow Garbanzo AI to install unknown apps in Android Settings, then tap Download & install again.'**
  String get messageAllowInstallPermission;

  /// Update banner text.
  ///
  /// In en, this message translates to:
  /// **'Garbanzo AI v{version} is available'**
  String messageUpdateAvailable(String version);

  /// Subtitle when precise location sharing is on.
  ///
  /// In en, this message translates to:
  /// **'The assistant knows you are near {location}'**
  String messageAssistantKnowsLocation(String location);

  /// Attach menu option for images.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get titlePhotos;

  /// Attach menu option for files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get titleFiles;

  /// Attach menu option (desktop) for including a folder in the chat.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get titleFolder;

  /// Chip shown in the composer indicating the agent can read files in the attached folder.
  ///
  /// In en, this message translates to:
  /// **'Reading files in {name}'**
  String messageFolderScope(String name);

  /// Error snackbar shown when attaching a folder fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t attach that folder'**
  String get messageFolderAttachFailed;

  /// Status shown the instant a delegated workflow card appears, before the folder walk begins.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get messageWorkflowStarting;

  /// Status while the client walks the attached folder before uploading.
  ///
  /// In en, this message translates to:
  /// **'Scanning folder…'**
  String get messageWorkflowScanning;

  /// Status while the folder snapshot uploads; a percentage is appended.
  ///
  /// In en, this message translates to:
  /// **'Uploading folder…'**
  String get messageWorkflowUploading;

  /// Collapsed header of a running workflow, naming the attached folder.
  ///
  /// In en, this message translates to:
  /// **'Agent is working in {name}…'**
  String messageWorkflowRunningIn(String name);

  /// Status while the delegated workflow runs on the server.
  ///
  /// In en, this message translates to:
  /// **'Agent is working…'**
  String get messageWorkflowRunning;

  /// Reassurance that a delegated workflow survives disconnecting.
  ///
  /// In en, this message translates to:
  /// **'Keeps running if you close the app — you\'ll be notified.'**
  String get messageWorkflowKeepsRunning;

  /// Status when a delegated workflow completed successfully.
  ///
  /// In en, this message translates to:
  /// **'Workflow finished'**
  String get messageWorkflowDone;

  /// Opens the finished background workflow result from the persistent notice.
  ///
  /// In en, this message translates to:
  /// **'View result'**
  String get messageWorkflowViewResult;

  /// Retryable failure loading saved background workflow results.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load workflow results. Try again.'**
  String get messageWorkflowLoadFailed;

  /// Error saving a workflow completion dismissal.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t dismiss the completion notice. Try again.'**
  String get messageWorkflowDismissFailed;

  /// Empty result for a stopped or failed workflow.
  ///
  /// In en, this message translates to:
  /// **'No report was produced.'**
  String get messageWorkflowNoReport;

  /// Status when a delegated workflow ended in an error.
  ///
  /// In en, this message translates to:
  /// **'Workflow failed'**
  String get messageWorkflowFailed;

  /// Button that exports a finished research workflow as markdown.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get messageWorkflowDownload;

  /// Snackbar when exporting a research workflow fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the research report.'**
  String get messageWorkflowDownloadFailed;

  /// Share sheet and save-dialog title for workflow research output.
  ///
  /// In en, this message translates to:
  /// **'Research report'**
  String get messageWorkflowResearchReport;

  /// Title of the /agent composer command.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get messageAgentCommandTitle;

  /// Description of the /agent composer command.
  ///
  /// In en, this message translates to:
  /// **'Run this task with the autonomous agent'**
  String get messageAgentCommandDescription;

  /// Warning that oversized files were left out of the uploaded snapshot.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file was too large to send — the agent won\'t see it} other{{count} files were too large to send — the agent won\'t see them}}'**
  String messageWorkflowFilesSkipped(int count);

  /// Warning that the snapshot hit the file-count or total-size budget.
  ///
  /// In en, this message translates to:
  /// **'The folder is too big to send in full — only part of it was included.'**
  String get messageWorkflowFolderTruncated;

  /// Subtitle for a change the server couldn't send back in full.
  ///
  /// In en, this message translates to:
  /// **'Too large to apply'**
  String get messageWorkflowTooLarge;

  /// Inline status while a finished workflow's diff is being written to the local folder.
  ///
  /// In en, this message translates to:
  /// **'Applying changes to your folder…'**
  String get messageWorkflowApplying;

  /// One-line summary of an auto-applied workflow, shown under the run header.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No files changed} =1{1 file applied to your folder} other{{count} files applied to your folder}}'**
  String messageWorkflowAppliedShort(int count);

  /// Per-file line in the run details for a file skipped because it changed locally.
  ///
  /// In en, this message translates to:
  /// **'Skipped (changed on disk):'**
  String get messageWorkflowConflictsLabel;

  /// Per-file line in the run details for a file that failed to write.
  ///
  /// In en, this message translates to:
  /// **'Could not write:'**
  String get messageWorkflowFailedFilesLabel;

  /// Error when STT service is unavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech-to-text is currently unavailable on the server.'**
  String get messageSttUnavailable;

  /// Generic transcription failure message.
  ///
  /// In en, this message translates to:
  /// **'Transcription failed — please try again.'**
  String get messageTranscriptionFailed;

  /// Empty-state helper in memory list widget.
  ///
  /// In en, this message translates to:
  /// **'Memories store important facts about you\nfor more personalized conversations'**
  String get messageMemoriesStoreFactsHint;

  /// Caption shown on memory tile when it came from a chat.
  ///
  /// In en, this message translates to:
  /// **'Source: Conversation'**
  String get messageSourceConversation;

  /// Subtitle shown in empty chat state.
  ///
  /// In en, this message translates to:
  /// **'Type a message below to begin chatting'**
  String get messageTypeMessageToBegin;

  /// Suggestion chip label in empty chat state.
  ///
  /// In en, this message translates to:
  /// **'Write a Python function'**
  String get messageWriteAPythonFunction;

  /// Prompt sent when the user taps the Python suggestion chip.
  ///
  /// In en, this message translates to:
  /// **'Write a Python function to calculate factorial'**
  String get messageWriteAPythonFunctionPrompt;

  /// Suggestion chip label in empty chat state.
  ///
  /// In en, this message translates to:
  /// **'Help me debug code'**
  String get messageHelpMeDebugCode;

  /// Prompt sent when the user taps the debug suggestion chip.
  ///
  /// In en, this message translates to:
  /// **'I need help debugging some code'**
  String get messageHelpMeDebugCodePrompt;

  /// Onboarding card header in empty chat state.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get titleGettingStarted;

  /// Onboarding tip title.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get tipVoiceInputTitle;

  /// Onboarding tip body.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic to dictate — your speech is transcribed locally.'**
  String get tipVoiceInputBody;

  /// Onboarding tip title.
  ///
  /// In en, this message translates to:
  /// **'Files & images'**
  String get tipFilesAndImagesTitle;

  /// Onboarding tip body.
  ///
  /// In en, this message translates to:
  /// **'Attach or drag in PDFs, spreadsheets, code, and pictures.'**
  String get tipFilesAndImagesBody;

  /// Onboarding tip title.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get tipMemoryTitle;

  /// Onboarding tip body.
  ///
  /// In en, this message translates to:
  /// **'The assistant learns facts about you over time — review them anytime under Settings → Memories.'**
  String get tipMemoryBody;

  /// Onboarding tip title.
  ///
  /// In en, this message translates to:
  /// **'Knowledge base'**
  String get tipKnowledgeBaseTitle;

  /// Onboarding tip body.
  ///
  /// In en, this message translates to:
  /// **'Upload documents once, then ask questions about them in any chat.'**
  String get tipKnowledgeBaseBody;

  /// Onboarding tip title.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get tipRoomsTitle;

  /// Onboarding tip body.
  ///
  /// In en, this message translates to:
  /// **'Create rooms where several AI agents (and people) chat together.'**
  String get tipRoomsBody;

  /// Tooltip for usage page time-range popup menu.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get tooltipTimeRange;

  /// Empty-state title when there is no usage data.
  ///
  /// In en, this message translates to:
  /// **'No usage in the last {days} days'**
  String messageNoUsageInLastDays(int days);

  /// Empty-state helper in usage page.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation to see your token consumption here.'**
  String get messageStartAConversationTokensHint;

  /// Usage page daily chart section title.
  ///
  /// In en, this message translates to:
  /// **'Daily tokens ({days} days)'**
  String messageDailyTokensDays(int days);

  /// Usage page conversations section title.
  ///
  /// In en, this message translates to:
  /// **'Top conversations'**
  String get titleByConversation;

  /// Usage page stat card label.
  ///
  /// In en, this message translates to:
  /// **'Total tokens'**
  String get labelTotalTokens;

  /// Usage page stat card label for generated tokens.
  ///
  /// In en, this message translates to:
  /// **'Generated'**
  String get labelGenerated;

  /// Fallback title for an unnamed conversation.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get messageUntitled;

  /// By-model breakdown subtitle in usage page.
  ///
  /// In en, this message translates to:
  /// **'{prompt} in · {generated} out · {count} msgs'**
  String messageModelBreakdown(String prompt, String generated, int count);

  /// By-conversation breakdown subtitle in usage page.
  ///
  /// In en, this message translates to:
  /// **'{prompt} in · {generated} out'**
  String messagePromptGeneratedInOut(String prompt, String generated);

  /// Tooltip for chat app bar menu button.
  ///
  /// In en, this message translates to:
  /// **'Open conversations'**
  String get tooltipOpenConversations;

  /// Fallback label for a micro-app panel.
  ///
  /// In en, this message translates to:
  /// **'Micro-app'**
  String get labelMicroApp;

  /// Title shown in the WebView panel when the micro-app fails to load (e.g. dev server unreachable, 404).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the micro-app'**
  String get titleMicroAppLoadFailed;

  /// Explanation shown under titleMicroAppLoadFailed in the WebView panel fallback.
  ///
  /// In en, this message translates to:
  /// **'The live preview didn\'t load. The dev server may be starting, unreachable from this device, or the app doesn\'t exist in your workspace yet.'**
  String get messageMicroAppLoadFailed;

  /// Tooltip for reopening a closed micro-app panel.
  ///
  /// In en, this message translates to:
  /// **'Reopen the micro-app panel'**
  String get tooltipReopenMicroAppPanel;

  /// Tooltip for reopening a closed micro-app on narrow screens.
  ///
  /// In en, this message translates to:
  /// **'Reopen {name}'**
  String tooltipReopenApp(String name);

  /// Conversation message count shown in sidebar/drawer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} message} other{{count} messages}}'**
  String messageCount(int count);

  /// Placeholder hint for the system prompt text field.
  ///
  /// In en, this message translates to:
  /// **'e.g. You are a concise, no-nonsense assistant. Give short factual answers with examples.'**
  String get hintSystemPromptExample;

  /// Subtitle shown when coarse location sharing is off.
  ///
  /// In en, this message translates to:
  /// **'Shares your neighbourhood-level area, so \"near me\" questions (like nearby restaurants) work. Your exact coordinates are never stored.'**
  String get messageCityLevelOnlyHint;

  /// Subtitle for the chat-responses notification toggle.
  ///
  /// In en, this message translates to:
  /// **'Notify when assistant replies while app is in background'**
  String get messageNotifyAssistantBackground;

  /// Idle status label in the update section.
  ///
  /// In en, this message translates to:
  /// **'Updates are checked when the app starts'**
  String get messageUpdatesCheckedAtStart;

  /// Status label when no update is available.
  ///
  /// In en, this message translates to:
  /// **'You are up to date'**
  String get messageUpToDate;

  /// Status label while an update is being installed.
  ///
  /// In en, this message translates to:
  /// **'Installing — the app will restart'**
  String get messageInstallAppRestart;

  /// Status label when an update check errored.
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get messageUpdateCheckFailed;

  /// Install button label when no downloadable asset exists.
  ///
  /// In en, this message translates to:
  /// **'No build for this platform'**
  String get messageNoBuildForPlatform;

  /// Tooltip for the re-detect location button.
  ///
  /// In en, this message translates to:
  /// **'Re-detect from device location'**
  String get tooltipRedetectLocation;

  /// Placeholder hint in the message input field.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get hintTypeAMessage;

  /// Empty-state hint in a room chat view.
  ///
  /// In en, this message translates to:
  /// **'Type a message to get started. Use @AgentName to call an agent, or @all to mention everyone.'**
  String get messageRoomEmptyHint;

  /// Settings section title for the user's own MCP tool servers.
  ///
  /// In en, this message translates to:
  /// **'My MCP servers'**
  String get titleMyMcpServers;

  /// Explanatory hint below the personal MCP servers list in settings.
  ///
  /// In en, this message translates to:
  /// **'Connect your own tool servers. Only you can see and use these — admins manage shared servers for everyone.'**
  String get messagePersonalMcpServersHint;

  /// Button label to add a new personal MCP server.
  ///
  /// In en, this message translates to:
  /// **'Add server'**
  String get labelAddServer;

  /// Title of the warning dialog shown when the current model cannot process an image.
  ///
  /// In en, this message translates to:
  /// **'Choose a Vision model'**
  String get titleVisionModelWarning;

  /// Warning explaining that the current model cannot process the attached image.
  ///
  /// In en, this message translates to:
  /// **'{currentModel} can’t analyze this image. Choose a model below and Garbanzo will retry automatically.'**
  String messageVisionModelRequired(String currentModel);

  /// Reassures the user which chat settings are preserved during the model switch.
  ///
  /// In en, this message translates to:
  /// **'Only this conversation’s model changes. Your selected style and its prompt and settings, tools, and image stay in place.'**
  String get messageVisionSettingsPreserved;

  /// Chat error when an image is sent but no compatible model is enabled.
  ///
  /// In en, this message translates to:
  /// **'{currentModel} can’t analyze images, and no enabled Vision model is available. Enable or install a Vision model, then retry.'**
  String errorNoVisionModelAvailable(String currentModel);

  /// Display name for the recommended Vision model choice.
  ///
  /// In en, this message translates to:
  /// **'DeepSeek V4.1 Flash'**
  String get titleVisionModelRecommended;

  /// Tradeoff summary for the recommended Vision model choice.
  ///
  /// In en, this message translates to:
  /// **'Recommended · multimodal · Cloud'**
  String get descriptionVisionModelRecommended;

  /// Tradeoff summary for a fallback Vision model choice.
  ///
  /// In en, this message translates to:
  /// **'Vision-capable model'**
  String get descriptionVisionModelCompatible;

  /// Live step while preparing a micro-app workspace.
  ///
  /// In en, this message translates to:
  /// **'Preparing {name}…'**
  String agentActivityPreparingApp(String name);

  /// Completed step after preparing a micro-app workspace.
  ///
  /// In en, this message translates to:
  /// **'Prepared {name}'**
  String agentActivityPreparedApp(String name);

  /// Agent web-search activity.
  ///
  /// In en, this message translates to:
  /// **'Researching information…'**
  String get agentActivityResearching;

  /// Agent web-fetch activity.
  ///
  /// In en, this message translates to:
  /// **'Gathering source data…'**
  String get agentActivityGatheringData;

  /// Agent file-search activity.
  ///
  /// In en, this message translates to:
  /// **'Exploring app files…'**
  String get agentActivityExploringFiles;

  /// Agent file-read activity.
  ///
  /// In en, this message translates to:
  /// **'Reviewing {file}…'**
  String agentActivityReviewingFile(String file);

  /// Agent file-edit activity.
  ///
  /// In en, this message translates to:
  /// **'Updating {file}…'**
  String agentActivityUpdatingFile(String file);

  /// Agent validation activity.
  ///
  /// In en, this message translates to:
  /// **'Checking the app…'**
  String get agentActivityCheckingApp;

  /// Generic agent command activity.
  ///
  /// In en, this message translates to:
  /// **'Running a build step…'**
  String get agentActivityRunningStep;

  /// Fallback agent tool activity.
  ///
  /// In en, this message translates to:
  /// **'Using {name}…'**
  String agentActivityUsingTool(String name);

  /// Button revealing raw tool activity.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get agentActivityTechnicalDetails;

  /// Generic micro-app name.
  ///
  /// In en, this message translates to:
  /// **'micro-app'**
  String get agentActivityMicroApp;

  /// Generic target for file activity.
  ///
  /// In en, this message translates to:
  /// **'app files'**
  String get agentActivityAppFiles;

  /// Live agent step: opening a file.
  ///
  /// In en, this message translates to:
  /// **'Reading {target}'**
  String agentProgressReading(String target);

  /// Live agent step with no specific file known.
  ///
  /// In en, this message translates to:
  /// **'Reading files'**
  String get agentProgressReadingGeneric;

  /// Live agent step: changing a file.
  ///
  /// In en, this message translates to:
  /// **'Editing {target}'**
  String agentProgressEditing(String target);

  /// Live agent step with no specific file known.
  ///
  /// In en, this message translates to:
  /// **'Making changes'**
  String get agentProgressEditingGeneric;

  /// Live agent step: running a command.
  ///
  /// In en, this message translates to:
  /// **'Running {target}'**
  String agentProgressRunning(String target);

  /// Live agent step with no specific command known.
  ///
  /// In en, this message translates to:
  /// **'Running a command'**
  String get agentProgressRunningGeneric;

  /// Live agent step: searching files or the web.
  ///
  /// In en, this message translates to:
  /// **'Searching for {target}'**
  String agentProgressSearching(String target);

  /// Live agent step with no specific query known.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get agentProgressSearchingGeneric;

  /// Live agent step: a delegated build/app task.
  ///
  /// In en, this message translates to:
  /// **'Working on {target}'**
  String agentProgressBuilding(String target);

  /// Live agent step with no specific app known.
  ///
  /// In en, this message translates to:
  /// **'Working on an app'**
  String get agentProgressBuildingGeneric;

  /// Live agent step: reasoning, no tool running.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get agentProgressThinking;

  /// Live agent step before any work has been observed.
  ///
  /// In en, this message translates to:
  /// **'Getting ready'**
  String get agentProgressStarting;

  /// Live agent step: running validation.
  ///
  /// In en, this message translates to:
  /// **'Checking the work'**
  String get agentProgressVerifying;

  /// Agent run completed successfully.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get agentProgressDone;

  /// Agent run ended with an error.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get agentProgressFailed;

  /// Agent run was stopped by the user.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get agentProgressCancelled;

  /// Count of completed steps in the collapsed agent progress object.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String agentProgressStepsSummary(int count);

  /// Time an agent run has been going.
  ///
  /// In en, this message translates to:
  /// **'{duration} elapsed'**
  String agentProgressElapsed(String duration);

  /// Shown when the agent has reported nothing for a while, so silence is not mistaken for a hang.
  ///
  /// In en, this message translates to:
  /// **'Quiet for {duration} — still working, no new activity yet.'**
  String agentProgressQuiet(String duration);

  /// Last agent signal was moments ago.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get agentProgressSignalNow;

  /// How long since the agent last reported anything.
  ///
  /// In en, this message translates to:
  /// **'Last activity {duration} ago'**
  String agentProgressLastSignal(String duration);

  /// Stops a running agent/workflow.
  ///
  /// In en, this message translates to:
  /// **'Stop the agent'**
  String get agentProgressStop;

  /// Empty state in the expanded agent progress object.
  ///
  /// In en, this message translates to:
  /// **'No steps recorded yet'**
  String get agentProgressNoSteps;

  /// Chat status shown after the connection drops during an AI response.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Your response is still running — we\'ll add it here when you\'re back online.'**
  String get messageResponseWaitingForConnection;

  /// Chat status shown after reconnecting while waiting for the saved AI response.
  ///
  /// In en, this message translates to:
  /// **'Back online. Syncing your response…'**
  String get messageResponseSyncing;

  /// Conversation history navigation tab.
  ///
  /// In en, this message translates to:
  /// **'Threads'**
  String get threads;

  /// Label for the currently active topic.
  ///
  /// In en, this message translates to:
  /// **'Current topic'**
  String get currentTopic;

  /// Topic context preparation status.
  ///
  /// In en, this message translates to:
  /// **'Preparing context'**
  String get preparingContext;

  /// History-derived topic discovery mode.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personal;

  /// Suggested topic discovery mode.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// Starts a free-text Explore topic.
  ///
  /// In en, this message translates to:
  /// **'Something new'**
  String get somethingNew;

  /// Root topic breadcrumb.
  ///
  /// In en, this message translates to:
  /// **'All topics'**
  String get allTopics;

  /// Empty personal topic discovery state.
  ///
  /// In en, this message translates to:
  /// **'Your topics will appear as you keep talking.'**
  String get topicEmpty;

  /// Hint for choosing a topic for a new conversation.
  ///
  /// In en, this message translates to:
  /// **'Choose what Garbanzo should focus on'**
  String get topicFocusHint;

  /// Promoted subtopic parent label.
  ///
  /// In en, this message translates to:
  /// **'Subtopic in {parent}'**
  String subtopicIn(String parent);

  /// Number of child topics.
  ///
  /// In en, this message translates to:
  /// **'{count} subtopics'**
  String subtopicCount(int count);

  /// Current generation context panel title.
  ///
  /// In en, this message translates to:
  /// **'Active context'**
  String get activeContext;

  /// Heading for the expandable context contents sections.
  ///
  /// In en, this message translates to:
  /// **'What\'s included'**
  String get contextIncluded;

  /// Context source type: memories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get sourceTypeMemory;

  /// Context source type: messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get sourceTypeMessage;

  /// Context source type: history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sourceTypeHistory;

  /// Context source type: knowledge base.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get sourceTypeKnowledge;

  /// Context source type: other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sourceTypeOther;

  /// Context item count badge.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String contextItemCount(int count);

  /// Opens preserved sessions for the active topic.
  ///
  /// In en, this message translates to:
  /// **'Earlier sessions'**
  String get earlierSessions;

  /// Explains the topic archive viewer.
  ///
  /// In en, this message translates to:
  /// **'Open a previous conversation for this topic, or continue an archived session.'**
  String get earlierSessionsDescription;

  /// Empty state for topic archives.
  ///
  /// In en, this message translates to:
  /// **'No earlier sessions for this topic yet.'**
  String get noEarlierSessions;

  /// Title for one preserved primary-chat session.
  ///
  /// In en, this message translates to:
  /// **'Archived session'**
  String get archivedSession;

  /// Message count for an archived topic session.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, one {message} other {messages}}'**
  String archiveMessageCount(int count);

  /// Loads the previous page of an archived session.
  ///
  /// In en, this message translates to:
  /// **'Load older messages'**
  String get loadOlderMessages;

  /// Error shown when an archived topic session cannot load.
  ///
  /// In en, this message translates to:
  /// **'Could not load this earlier session.'**
  String get archiveLoadFailed;

  /// User speaker label in an archived session.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get archiveSpeakerYou;

  /// Assistant speaker label in an archived session.
  ///
  /// In en, this message translates to:
  /// **'Garbanzo'**
  String get archiveSpeakerGarbanzo;

  /// Error message when topic switch fails.
  ///
  /// In en, this message translates to:
  /// **'Could not start the topic conversation'**
  String get topicSwitchFailed;

  /// Changes the active topic.
  ///
  /// In en, this message translates to:
  /// **'Switch topic'**
  String get redirect;

  /// Root label in the active topic hierarchy.
  ///
  /// In en, this message translates to:
  /// **'Topic Graph Root'**
  String get topicGraphRoot;

  /// Label beside the topic switch action.
  ///
  /// In en, this message translates to:
  /// **'Change topic focus:'**
  String get changeTopicFocus;

  /// Title for topic drift lock control.
  ///
  /// In en, this message translates to:
  /// **'Lock topic'**
  String get lockTopic;

  /// Explains the effect of pinning/locking the active topic.
  ///
  /// In en, this message translates to:
  /// **'Prevents Garbanzo from automatically switching topics when conversation drifts.'**
  String get lockTopicDescription;

  /// Status text when topic is locked.
  ///
  /// In en, this message translates to:
  /// **'Locked (drift disabled)'**
  String get topicLocked;

  /// Status text when topic is unlocked.
  ///
  /// In en, this message translates to:
  /// **'Auto-drift active'**
  String get topicUnlocked;

  /// Subtopics label.
  ///
  /// In en, this message translates to:
  /// **'Subtopics'**
  String get subtopics;

  /// Pinned state label.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// Summary of context for the next answer.
  ///
  /// In en, this message translates to:
  /// **'Next-turn preview'**
  String get nextTurnPreview;

  /// Adds a source to active context.
  ///
  /// In en, this message translates to:
  /// **'Add source'**
  String get addSource;

  /// Explains why a context source was selected.
  ///
  /// In en, this message translates to:
  /// **'Why included: {reason}'**
  String whyIncluded(String reason);

  /// Non-blocking limited context status.
  ///
  /// In en, this message translates to:
  /// **'Historical context is temporarily limited'**
  String get historicalContextLimited;

  /// Active context background processing status.
  ///
  /// In en, this message translates to:
  /// **'Context is updating in the background. Current valid sources remain available.'**
  String get contextUpdatingInBackground;

  /// Model switch effort adjustment.
  ///
  /// In en, this message translates to:
  /// **'Thinking effort adjusted to {level}'**
  String thinkingEffortAdjusted(String level);

  /// Accessibility label for topic discovery.
  ///
  /// In en, this message translates to:
  /// **'Choose a conversation topic'**
  String get chooseConversationTopic;

  /// Tooltip for cycling the thinking effort control.
  ///
  /// In en, this message translates to:
  /// **'Cycle thinking effort'**
  String get cycleThinkingEffort;

  /// Tooltip for closing the active-context panel.
  ///
  /// In en, this message translates to:
  /// **'Close active context'**
  String get closeActiveContext;

  /// Empty active-context state.
  ///
  /// In en, this message translates to:
  /// **'No active context yet'**
  String get noActiveContext;

  /// Heading above the baseline context preview for a selected topic.
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE TOPIC CONTEXT'**
  String get availableTopicContext;

  /// Message shown when a selected topic truly has no eligible baseline evidence.
  ///
  /// In en, this message translates to:
  /// **'No established context is available for this topic yet. New decisions and preferences will appear here as you chat.'**
  String get noEstablishedTopicContext;

  /// Accessibility label for context token usage.
  ///
  /// In en, this message translates to:
  /// **'Context token usage'**
  String get contextTokenUsage;

  /// Context token count shown in the active-context panel.
  ///
  /// In en, this message translates to:
  /// **'{used} of {budget} context tokens'**
  String contextTokenCount(int used, int budget);

  /// Empty dynamically selected context state.
  ///
  /// In en, this message translates to:
  /// **'No dynamic sources selected'**
  String get noDynamicSources;

  /// Dialog title for selecting an active-context source.
  ///
  /// In en, this message translates to:
  /// **'Choose a recent message'**
  String get selectContextSource;

  /// Empty state for the active-context source picker.
  ///
  /// In en, this message translates to:
  /// **'No recent messages are available to add.'**
  String get noContextSourcesAvailable;

  /// Source name in active context provenance.
  ///
  /// In en, this message translates to:
  /// **'Source: {name}'**
  String contextSourceName(String name);

  /// Source name and date in active context provenance.
  ///
  /// In en, this message translates to:
  /// **'Source: {name} • {date}'**
  String contextSourceNameAndDate(String name, String date);

  /// Opens the conversation that contains a context source.
  ///
  /// In en, this message translates to:
  /// **'Open source'**
  String get openSource;

  /// Action for removing a context item's pin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// Action for pinning a context item.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// Error shown when active context cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Active context is temporarily unavailable'**
  String get activeContextUnavailable;

  /// Error shown when changing a context source fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update this context source'**
  String get contextSourceUpdateFailed;

  /// Error shown when adding a context source fails.
  ///
  /// In en, this message translates to:
  /// **'Could not add this context source'**
  String get contextSourceAddFailed;

  /// Error shown when changing the active topic pin fails.
  ///
  /// In en, this message translates to:
  /// **'Could not update topic pin'**
  String get topicPinUpdateFailed;

  /// Action that starts a new topic session.
  ///
  /// In en, this message translates to:
  /// **'Switch topic'**
  String get switchTopic;

  /// Action that combines two topics.
  ///
  /// In en, this message translates to:
  /// **'Combine topics'**
  String get combineTopics;

  /// Prompt shown for a detected topic shift.
  ///
  /// In en, this message translates to:
  /// **'Shift detected: switch to {topic}?'**
  String topicDriftDetected(String topic);

  /// Short action for combining topics.
  ///
  /// In en, this message translates to:
  /// **'Combine'**
  String get combine;

  /// Short action for switching topics.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchAction;

  /// Tooltip for dismissing a proposal.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// features/chat/widgets/conversation_list_widget.dart: sidebar thread row menu (pin, download, delete).
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get tooltipThreadActions;

  /// features/chat/widgets/conversation_list_widget.dart: pins a conversation to the top of the sidebar.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get labelPin;

  /// features/chat/widgets/conversation_list_widget.dart: unpins a conversation.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get labelUnpin;

  /// features/chat/widgets/conversation_list_widget.dart: deletes a conversation.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get labelDeleteConversation;

  /// features/chat/widgets/conversation_list_widget.dart: exports a conversation transcript as a file.
  ///
  /// In en, this message translates to:
  /// **'Download transcript'**
  String get labelDownloadTranscript;

  /// Export format choice: a Word document.
  ///
  /// In en, this message translates to:
  /// **'Word document (.docx)'**
  String get labelDownloadAsDocx;

  /// Export format choice: plain markdown.
  ///
  /// In en, this message translates to:
  /// **'Markdown (.md)'**
  String get labelDownloadAsMarkdown;

  /// Snackbar confirming a successful transcript export.
  ///
  /// In en, this message translates to:
  /// **'Transcript downloaded'**
  String get messageTranscriptDownloaded;

  /// Snackbar when exporting a transcript fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the transcript.'**
  String get messageTranscriptDownloadFailed;

  /// No description provided for @readAloudListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get readAloudListen;

  /// No description provided for @readAloudListenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Read this message aloud'**
  String get readAloudListenTooltip;

  /// No description provided for @readAloudStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get readAloudStop;

  /// No description provided for @readAloudStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop read-aloud'**
  String get readAloudStopTooltip;

  /// Tooltip for the active message's read-aloud overflow menu.
  ///
  /// In en, this message translates to:
  /// **'More read-aloud controls, including Stop'**
  String get readAloudMoreControls;

  /// No description provided for @readAloudPreparingShort.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get readAloudPreparingShort;

  /// No description provided for @readAloudPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get readAloudPlaying;

  /// No description provided for @readAloudPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get readAloudPaused;

  /// No description provided for @readAloudBuffering.
  ///
  /// In en, this message translates to:
  /// **'Buffering'**
  String get readAloudBuffering;

  /// No description provided for @readAloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud failed'**
  String get readAloudFailed;

  /// No description provided for @readAloudPause.
  ///
  /// In en, this message translates to:
  /// **'Pause read-aloud'**
  String get readAloudPause;

  /// No description provided for @readAloudResume.
  ///
  /// In en, this message translates to:
  /// **'Resume read-aloud'**
  String get readAloudResume;

  /// No description provided for @readAloudPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous prepared paragraph'**
  String get readAloudPrevious;

  /// No description provided for @readAloudNext.
  ///
  /// In en, this message translates to:
  /// **'Next prepared paragraph'**
  String get readAloudNext;

  /// No description provided for @readAloudRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry from this paragraph'**
  String get readAloudRetry;

  /// No description provided for @readAloudRetryShort.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get readAloudRetryShort;

  /// No description provided for @readAloudReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay from the beginning'**
  String get readAloudReplay;

  /// No description provided for @readAloudReplayShort.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get readAloudReplayShort;

  /// No description provided for @readAloudParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph {current} of {total}'**
  String readAloudParagraph(int current, int total);

  /// No description provided for @readAloudEnglishVoice.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud English voice'**
  String get readAloudEnglishVoice;

  /// No description provided for @readAloudVoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud voices'**
  String get readAloudVoicesTitle;

  /// No description provided for @readAloudWebUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud is available in the Android and desktop apps.'**
  String get readAloudWebUnavailable;

  /// No description provided for @readAloudLanguageMode.
  ///
  /// In en, this message translates to:
  /// **'Reading language'**
  String get readAloudLanguageMode;

  /// No description provided for @readAloudAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get readAloudAutomatic;

  /// No description provided for @readAloudEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get readAloudEnglish;

  /// No description provided for @readAloudSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spain Spanish'**
  String get readAloudSpanish;

  /// No description provided for @readAloudSpanishVoice.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud Spain Spanish voice'**
  String get readAloudSpanishVoice;

  /// No description provided for @readAloudPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview voice'**
  String get readAloudPreview;

  /// No description provided for @readAloudVoicesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Read-aloud voices are unavailable. Try again later.'**
  String get readAloudVoicesUnavailable;

  /// No description provided for @talkModeVoice.
  ///
  /// In en, this message translates to:
  /// **'Talk Mode voice'**
  String get talkModeVoice;

  /// Message bookmark action or failure notice.
  ///
  /// In en, this message translates to:
  /// **'Star message'**
  String get starMessage;

  /// Message bookmark action or failure notice.
  ///
  /// In en, this message translates to:
  /// **'Unstar message'**
  String get unstarMessage;

  /// Message bookmark action or failure notice.
  ///
  /// In en, this message translates to:
  /// **'Could not update the message star. Please try again.'**
  String get messageStarUpdateFailed;

  /// Explains opening an archived session as a resumable thread.
  ///
  /// In en, this message translates to:
  /// **'Continue this session as a thread. Its messages and topic context will be preserved.'**
  String get archivedSessionContinueDescription;

  /// Action to open and continue an earlier topic conversation.
  ///
  /// In en, this message translates to:
  /// **'Continue conversation'**
  String get continueTopicConversation;

  /// Visible archive resume failure.
  ///
  /// In en, this message translates to:
  /// **'Could not open this session as a thread. Try again after any active reply has finished.'**
  String get archiveResumeFailed;

  /// Custom style editor: Instructions (optional)
  ///
  /// In en, this message translates to:
  /// **'Instructions (optional)'**
  String get styleInstructions;

  /// Custom style editor: Describe how you want the assistant to respond. For example: Keep answers brief and explain things in plain language.
  ///
  /// In en, this message translates to:
  /// **'Describe how you want the assistant to respond. For example: Keep answers brief and explain things in plain language.'**
  String get styleInstructionsHint;

  /// Custom style editor: Start from an existing prompt
  ///
  /// In en, this message translates to:
  /// **'Start from an existing prompt'**
  String get styleUseExistingPrompt;

  /// Custom style editor: Model and thinking
  ///
  /// In en, this message translates to:
  /// **'Model and thinking'**
  String get styleModelAndThinking;

  /// Custom style editor: Select a model
  ///
  /// In en, this message translates to:
  /// **'Select a model'**
  String get styleSelectModel;

  /// Custom style editor: Could not save your style. Your draft is still here; please try again.
  ///
  /// In en, this message translates to:
  /// **'Could not save your style. Your draft is still here; please try again.'**
  String get styleSaveFailed;

  /// Custom style editor: Style saved, but settings could not be refreshed. Retry to finish.
  ///
  /// In en, this message translates to:
  /// **'Style saved, but settings could not be refreshed. Retry to finish.'**
  String get styleSavedSyncFailed;

  /// Custom style editor: Could not load this style’s instructions. Please try again.
  ///
  /// In en, this message translates to:
  /// **'Could not load this style’s instructions. Please try again.'**
  String get styleInstructionsLoadFailed;

  /// Button and dialog title to create a custom style.
  ///
  /// In en, this message translates to:
  /// **'New style'**
  String get styleNew;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Help with AI'**
  String get styleAiHelp;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'What should this style do?'**
  String get styleAiIdea;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'A patient tutor who explains with examples'**
  String get styleAiIdeaHint;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'What would you like to improve?'**
  String get styleAiChangeRequest;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Make it clearer and friendlier, with shorter answers'**
  String get styleAiChangeHint;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Improve instructions'**
  String get styleAiImprove;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Writing a suggestion… Your instructions are unchanged.'**
  String get styleAiGenerating;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Suggested instructions'**
  String get styleAiSuggestion;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Use these instructions'**
  String get styleAiUse;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'Could not generate instructions. Your draft is unchanged. Please try again.'**
  String get styleAiFailed;

  /// AI assistance in the custom style editor.
  ///
  /// In en, this message translates to:
  /// **'AI can improve up to 8,000 characters. Shorten the instructions to continue.'**
  String get styleAiTooLong;

  /// Virtual folders: foldersTitle
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get foldersTitle;

  /// Virtual folders: foldersSubtitle
  ///
  /// In en, this message translates to:
  /// **'Persistent files you and the assistant can work with'**
  String get foldersSubtitle;

  /// Virtual folders: foldersCreate
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get foldersCreate;

  /// Virtual folders: foldersName
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get foldersName;

  /// Virtual folders: foldersDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete this folder and all its files? This cannot be undone.'**
  String get foldersDeleteConfirm;

  /// Virtual folders: foldersFileDeleteConfirm
  ///
  /// In en, this message translates to:
  /// **'Delete this file? This cannot be undone.'**
  String get foldersFileDeleteConfirm;

  /// Virtual folders: foldersEmpty
  ///
  /// In en, this message translates to:
  /// **'No folders yet. Create one to add files.'**
  String get foldersEmpty;

  /// Virtual folders: foldersAll
  ///
  /// In en, this message translates to:
  /// **'All folders'**
  String get foldersAll;

  /// Virtual folders: foldersFilesEmpty
  ///
  /// In en, this message translates to:
  /// **'No files in this folder'**
  String get foldersFilesEmpty;

  /// Virtual folders: foldersUpload
  ///
  /// In en, this message translates to:
  /// **'Upload files'**
  String get foldersUpload;

  /// Virtual folders: foldersNewText
  ///
  /// In en, this message translates to:
  /// **'New text file'**
  String get foldersNewText;

  /// Virtual folders: foldersPath
  ///
  /// In en, this message translates to:
  /// **'File path (for example notes/todo.md)'**
  String get foldersPath;

  /// Virtual folders: foldersContent
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get foldersContent;

  /// Virtual folders: foldersDownload
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get foldersDownload;

  /// Virtual folders: foldersDownloadZip
  ///
  /// In en, this message translates to:
  /// **'Download folder ZIP'**
  String get foldersDownloadZip;

  /// Virtual folders: foldersPreview
  ///
  /// In en, this message translates to:
  /// **'Read / edit'**
  String get foldersPreview;

  /// Virtual folders: foldersRefresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get foldersRefresh;

  /// Virtual folders: foldersLimits
  ///
  /// In en, this message translates to:
  /// **'Up to 25 MiB per file, 100 MiB and 500 files per folder.'**
  String get foldersLimits;

  /// Virtual folders: foldersLimitExceeded
  ///
  /// In en, this message translates to:
  /// **'Upload exceeds the folder limit: 25 MiB per file, 100 MiB or 500 files per folder.'**
  String get foldersLimitExceeded;

  /// Virtual folders: foldersBytesUnavailable
  ///
  /// In en, this message translates to:
  /// **'Selected file could not be read. Try selecting it again.'**
  String get foldersBytesUnavailable;

  /// Virtual folders: foldersDetach
  ///
  /// In en, this message translates to:
  /// **'Detach folder'**
  String get foldersDetach;

  /// Virtual folders: foldersOpen
  ///
  /// In en, this message translates to:
  /// **'Open folders'**
  String get foldersOpen;

  /// Virtual folders: foldersAttachEmpty
  ///
  /// In en, this message translates to:
  /// **'Create a folder in Folders, then attach it here.'**
  String get foldersAttachEmpty;

  /// Virtual folders: foldersLoadMore
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get foldersLoadMore;

  /// Virtual folders: foldersReadOnly
  ///
  /// In en, this message translates to:
  /// **'Extracted preview. Download the original file to edit it.'**
  String get foldersReadOnly;

  /// Virtual folders: foldersConflict
  ///
  /// In en, this message translates to:
  /// **'This file changed since you opened it. Close and reopen it before saving again.'**
  String get foldersConflict;

  /// Virtual folders: foldersError
  ///
  /// In en, this message translates to:
  /// **'Folder operation failed: {detail}'**
  String foldersError(String detail);

  /// Virtual folders: foldersRevision
  ///
  /// In en, this message translates to:
  /// **'Revision {revision} · {size} bytes'**
  String foldersRevision(int revision, int size);

  /// Virtual folders: foldersAttachSaved
  ///
  /// In en, this message translates to:
  /// **'Attach saved folder'**
  String get foldersAttachSaved;

  /// Virtual folders: foldersEdit
  ///
  /// In en, this message translates to:
  /// **'Edit folder'**
  String get foldersEdit;

  /// Virtual folders: foldersDescription
  ///
  /// In en, this message translates to:
  /// **'Purpose or context (optional)'**
  String get foldersDescription;

  /// Virtual folders: foldersDescriptionHelp
  ///
  /// In en, this message translates to:
  /// **'The AI uses this context to understand the folder and its files when it is attached to a chat.'**
  String get foldersDescriptionHelp;

  /// Title of the duplicate upload decision dialog
  ///
  /// In en, this message translates to:
  /// **'File already exists'**
  String get foldersDuplicateTitle;

  /// Explains the duplicate file upload choices
  ///
  /// In en, this message translates to:
  /// **'“{name}” is already in this folder. Replace it or keep both files?'**
  String foldersDuplicateBody(String name);

  /// Replace the saved file with the uploaded bytes
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get foldersReplace;

  /// Upload a separate copy with a unique filename
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get foldersKeepBoth;

  /// Generated visual chat answer: visualAnswerError
  ///
  /// In en, this message translates to:
  /// **'Could not display or update this visual answer'**
  String get visualAnswerError;

  /// Generated visual chat answer: visualCheckStatus
  ///
  /// In en, this message translates to:
  /// **'Check submission status'**
  String get visualCheckStatus;

  /// Generated visual chat answer: visualAnswerReadOnly
  ///
  /// In en, this message translates to:
  /// **'This answer is available for viewing. Start a new request to make further changes.'**
  String get visualAnswerReadOnly;

  /// Generated visual chat answer: visualFilter
  ///
  /// In en, this message translates to:
  /// **'Filter rows'**
  String get visualFilter;

  /// Generated visual chat answer: visualNoChartData
  ///
  /// In en, this message translates to:
  /// **'No data selected'**
  String get visualNoChartData;

  /// Generated visual chat answer: visualShowData
  ///
  /// In en, this message translates to:
  /// **'Show chart data'**
  String get visualShowData;

  /// Generated visual chat answer: visualActionCompleted
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get visualActionCompleted;

  /// Generated visual chat answer: visualActionFailed
  ///
  /// In en, this message translates to:
  /// **'The action failed. It will not be retried automatically.'**
  String get visualActionFailed;

  /// Generated visual chat answer: visualActionPending
  ///
  /// In en, this message translates to:
  /// **'Submission received. Its outcome is not yet confirmed; it will not be run again.'**
  String get visualActionPending;

  /// Generated visual chat answer: visualRequired
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get visualRequired;

  /// Generated visual chat answer: visualInvalidNumber
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get visualInvalidNumber;

  /// Generated visual chat answer: visualInvalidDate
  ///
  /// In en, this message translates to:
  /// **'Use YYYY-MM-DD'**
  String get visualInvalidDate;

  /// Table sort column selector
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get visualSortBy;

  /// Table sort direction
  ///
  /// In en, this message translates to:
  /// **'Sort ascending'**
  String get visualAscending;

  /// Table sort direction
  ///
  /// In en, this message translates to:
  /// **'Sort descending'**
  String get visualDescending;

  /// Empty table after filtering
  ///
  /// In en, this message translates to:
  /// **'No matching rows'**
  String get visualNoRows;

  /// Reveal the next group of table rows
  ///
  /// In en, this message translates to:
  /// **'Show more rows'**
  String get visualMoreRows;

  /// Talk Mode voice interruption sensitivity: disabled
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get bargeInOff;

  /// Talk Mode voice interruption sensitivity: low
  ///
  /// In en, this message translates to:
  /// **'Low sensitivity'**
  String get bargeInLow;

  /// Talk Mode voice interruption sensitivity: normal
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get bargeInNormal;

  /// Talk Mode voice interruption sensitivity: high
  ///
  /// In en, this message translates to:
  /// **'High sensitivity'**
  String get bargeInHigh;

  /// Error shown in Voice settings when the TTS voice catalog request fails
  ///
  /// In en, this message translates to:
  /// **'Could not load voices'**
  String get failedToLoadVoices;

  /// Error shown when prompt templates cannot be fetched
  ///
  /// In en, this message translates to:
  /// **'Could not load prompt templates'**
  String get failedToLoadPromptTemplates;

  /// Subtitle in Settings -> Models when no explicit default model is pinned
  ///
  /// In en, this message translates to:
  /// **'Server fallback (usually deepseek-v4.1-flash:cloud)'**
  String get defaultModelServerFallback;

  /// Tooltip on the floating button that scrolls the chat transcript to the bottom
  ///
  /// In en, this message translates to:
  /// **'Jump to latest message'**
  String get jumpToLatestMessage;

  /// Subtitle on the desktop drag-and-drop overlay listing supported attachment types
  ///
  /// In en, this message translates to:
  /// **'Images, PDFs, CSVs, and text files'**
  String get dropFilesSupportedFormats;

  /// Action row in Settings -> Memory linking to the saved memories page
  ///
  /// In en, this message translates to:
  /// **'Manage saved memories'**
  String get manageSavedMemories;

  /// Placeholder text in the topic landing search input
  ///
  /// In en, this message translates to:
  /// **'Search topics...'**
  String get searchTopicsHint;

  /// Skeleton placeholder status while a generated visual answer is being prepared
  ///
  /// In en, this message translates to:
  /// **'Building visual answer…'**
  String get visualPreparing;

  /// Action button tooltip/label to view the prose summary of a visual answer
  ///
  /// In en, this message translates to:
  /// **'View as text'**
  String get visualViewText;

  /// Action button tooltip/label to switch back to the interactive visual answer
  ///
  /// In en, this message translates to:
  /// **'View visual'**
  String get visualViewVisual;

  /// Tooltip on table button that copies filtered/sorted table rows as CSV
  ///
  /// In en, this message translates to:
  /// **'Copy CSV'**
  String get visualCopyCsv;

  /// Snackbar confirmation after copying a visual table as CSV
  ///
  /// In en, this message translates to:
  /// **'Table copied as CSV'**
  String get visualCsvCopied;

  /// Tooltip on table button that opens the table in a wide dialog
  ///
  /// In en, this message translates to:
  /// **'Expand table'**
  String get visualExpandTable;

  /// Tooltip on calendar button in generated visual date inputs
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get visualPickDate;

  /// Action button opening the route created by a submitted visual form
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get visualOpenResult;

  /// Progress caption above an interactive visual checklist
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} completed'**
  String visualChecklistProgress(int done, int total);

  /// Compact row counter in visual tables
  ///
  /// In en, this message translates to:
  /// **'{shown} of {total} rows'**
  String visualShowingRows(int shown, int total);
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
