// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Garbanzo AI';

  @override
  String get language => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageSystem => 'System default';

  @override
  String get accept => 'Accept';

  @override
  String get active => 'Active';

  @override
  String get add => 'Add';

  @override
  String get addAgentTitle => 'Add agent';

  @override
  String get agents => 'Agents';

  @override
  String get alwaysRespond => 'Always respond';

  @override
  String get apply => 'Apply';

  @override
  String get authErrorIncorrectEmailOrPassword => 'Incorrect email or password';

  @override
  String get autoJumpInWhenRelevantLlm => 'Auto — jump in when relevant (LLM)';

  @override
  String get block => 'Block';

  @override
  String get blockLowercase => 'block';

  @override
  String get blockSender => 'Block sender';

  @override
  String get cancel => 'Cancel';

  @override
  String get change => 'Change';

  @override
  String get chatStyle => 'Chat style';

  @override
  String get checkNow => 'Check now';

  @override
  String get clear => 'Clear';

  @override
  String get close => 'Close';

  @override
  String get commitAndDeployToGithubPages =>
      'Commit and deploy to GitHub Pages.';

  @override
  String get confirm => 'Confirm';

  @override
  String get create => 'Create';

  @override
  String get delete => 'Delete';

  @override
  String deleteAgentConfirmation(String name) {
    return 'Delete agent $name? This cannot be undone.';
  }

  @override
  String deleteTemplateTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get discard => 'Discard';

  @override
  String get downloadInstall => 'Download & install';

  @override
  String get edit => 'edit';

  @override
  String get editAgentTitle => 'Edit agent';

  @override
  String get editEllipsis => 'Edit…';

  @override
  String failedToDeleteAgent(String error) {
    return 'Failed to delete agent: $error';
  }

  @override
  String failedToRemoveMember(String error) {
    return 'Failed to remove member: $error';
  }

  @override
  String get feedbackToApply => 'Feedback to apply:';

  @override
  String get fromYourKnowledgeBase => 'From your knowledge base';

  @override
  String get headingSignIn => 'Sign in';

  @override
  String get hintAtLeast6Characters => 'At least 6 characters';

  @override
  String get hintBearer => 'Bearer …';

  @override
  String get hintDeepWorkQuickAnswers => 'Deep work, Quick answers…';

  @override
  String get hintEGFilesystem => 'e.g. filesystem';

  @override
  String get hintEGMadridSpain => 'e.g. Madrid, Spain';

  @override
  String get hintEGMakeItFriendlier => 'e.g. Make it friendlier';

  @override
  String get hintEGProductBrainstorm => 'e.g. Product brainstorm';

  @override
  String get hintEnterMemoryContent => 'Enter memory content';

  @override
  String get hintFriendExampleCom => 'friend@example.com';

  @override
  String get hintJaneDoe => 'Jane Doe';

  @override
  String get hintMemoryContent => 'Memory content';

  @override
  String get hintMessageTheRoomUseAgentnameOr =>
      'Message the room… (use @AgentName or @all)';

  @override
  String get hintOneLineSummary => 'One-line summary';

  @override
  String get hintSearchConversations => 'Search conversations...';

  @override
  String get hintSearchTools => 'Search tools…';

  @override
  String get hintUsrBinPython3 => '/usr/bin/python3';

  @override
  String get hintWhatShouldTheAssistantDo => 'What should the assistant do?';

  @override
  String get hintYouAreAFriendlyProductStrategist =>
      'You are a friendly product strategist…';

  @override
  String get hintYouExampleCom => 'you@example.com';

  @override
  String get inactive => 'Inactive';

  @override
  String get invite => 'Invite';

  @override
  String get labelAgentName => 'Agent name';

  @override
  String get labelAll => 'All';

  @override
  String get labelAllLowercase => 'all';

  @override
  String get labelArgsOnePerLine => 'Args (one per line)';

  @override
  String get labelAuthHeader => 'Auth header';

  @override
  String get labelBug => 'Bug';

  @override
  String get labelCity => 'City';

  @override
  String get labelCommitMessageOptional => 'Commit message (optional)';

  @override
  String get labelConfirmNewPassword => 'Confirm new password';

  @override
  String get labelCopyUrl => 'Copy URL';

  @override
  String get labelCreateARoom => 'Create a room';

  @override
  String get labelCreateWithAi => 'Create with AI';

  @override
  String get labelCronExpression => 'Cron expression';

  @override
  String get labelCurrentPassword => 'Current password';

  @override
  String get labelDark => 'Dark';

  @override
  String get labelDescription => 'Description';

  @override
  String get labelDescriptionOptional => 'Description (optional)';

  @override
  String get labelDisabled => 'Disabled';

  @override
  String get labelEmail => 'Email';

  @override
  String get labelEnvKeyValueOnePerLine => 'Env (KEY=VALUE, one per line)';

  @override
  String get labelFeature => 'Feature';

  @override
  String get labelFullName => 'Full name';

  @override
  String get labelFullNameOptional => 'Full name (optional)';

  @override
  String get labelGenerate => 'Generate';

  @override
  String get labelHttp => 'HTTP';

  @override
  String get labelInviteMembers => 'Invite members';

  @override
  String get labelLight => 'Light';

  @override
  String get labelMarkAllRead => 'Mark all read';

  @override
  String get labelModel => 'Model';

  @override
  String get labelName => 'Name';

  @override
  String get labelNewChat => 'New conversation';

  @override
  String get labelNewPassword => 'New password';

  @override
  String get labelNewRoom => 'New Room';

  @override
  String get labelOneOff => 'One-off';

  @override
  String get labelPassword => 'Password';

  @override
  String get labelPrompt => 'Prompt';

  @override
  String get labelPromptContent => 'Prompt content';

  @override
  String get labelPromptTemplate => 'Prompt template';

  @override
  String get labelPublish => 'Publish';

  @override
  String get labelRecurring => 'Recurring';

  @override
  String get labelRefine => 'Refine';

  @override
  String get labelRooms => 'Rooms';

  @override
  String get labelRunAt => 'Run at';

  @override
  String get labelSaveToLibrary => 'Save to library';

  @override
  String get labelSend => 'Send';

  @override
  String get labelShowSchema => 'Show schema';

  @override
  String get labelSse => 'SSE';

  @override
  String get labelStop => 'Stop';

  @override
  String get labelStyles => 'Styles';

  @override
  String get labelPredefinedStyles => 'Predefined';

  @override
  String get labelYourStyles => 'Your styles';

  @override
  String get labelNewPrompt => 'New prompt';

  @override
  String get messageNoTemplatesYet =>
      'No saved prompts yet. Tap \"New prompt\" to create one, or \"Create with AI\" to draft one.';

  @override
  String get labelSync => 'Sync';

  @override
  String get labelSystem => 'System';

  @override
  String get labelSystemPrompt => 'System prompt';

  @override
  String get labelSystemPromptOptional => 'System prompt (optional)';

  @override
  String get labelTemplate => 'Template';

  @override
  String get labelTitle => 'Title';

  @override
  String get labelTitleOptional => 'Title (optional)';

  @override
  String get labelUpload => 'Upload';

  @override
  String get labelUrl => 'URL';

  @override
  String get labelWhenToRespond => 'When to respond';

  @override
  String get last12Months => 'Last 12 months';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get last90Days => 'Last 90 days';

  @override
  String get later => 'Later';

  @override
  String latestReleaseVersion(String releaseVersion) {
    return 'Latest release: v$releaseVersion';
  }

  @override
  String get loadingModels => 'Loading models…';

  @override
  String get loadingPreferences => 'Loading preferences…';

  @override
  String get loadingTools => 'Loading tools…';

  @override
  String get members => 'Members';

  @override
  String get memory => 'Memory';

  @override
  String get messageChangesReverted => 'Changes reverted';

  @override
  String get messageConversationDeleted => 'Conversation deleted';

  @override
  String get messageFailedToRemoveProfilePicture =>
      'Failed to remove profile picture';

  @override
  String get messageFailedToUploadProfilePicture =>
      'Failed to upload profile picture';

  @override
  String get messagePasswordUpdated => 'Password updated';

  @override
  String get messageProfilePictureRemoved => 'Profile picture removed';

  @override
  String get messageProfilePictureUpdated => 'Profile picture updated';

  @override
  String get messageSchemaCopied => 'Schema copied';

  @override
  String get messageStartAConversationFirst => 'Start a conversation first';

  @override
  String get messageThanksYourReportWasSubmitted =>
      'Thanks! Your report was submitted.';

  @override
  String get messageThisRemovesTheSavedStyleNot =>
      'This removes the saved style, not any chats.';

  @override
  String get noAppToDisplay => 'No app to display';

  @override
  String get noDailyData => 'No daily data';

  @override
  String get noDocumentsYet => 'No documents yet';

  @override
  String get noModelsSyncedYet => 'No models synced yet';

  @override
  String get noTemplate => 'No template';

  @override
  String get none => '— None —';

  @override
  String get ok => 'OK';

  @override
  String get onMentionOnly => 'On @mention only';

  @override
  String get onlySwitchBetweenTheseNoneMeans =>
      'Only switch between these — none means any';

  @override
  String get releasePage => 'Release page';

  @override
  String get remove => 'Remove';

  @override
  String get removeFriend => 'Remove friend';

  @override
  String removeMemberFromRoomMessage(String userId) {
    return 'Remove $userId from this room?';
  }

  @override
  String get retry => 'Retry';

  @override
  String get revert => 'Revert';

  @override
  String get roundRobinTakeTurns => 'Round-robin (take turns)';

  @override
  String get save => 'Save';

  @override
  String get saveAndRerun => 'Save & rerun';

  @override
  String savedToLibrary(String name) {
    return 'Saved \"$name\" to your library';
  }

  @override
  String get settings => 'Settings';

  @override
  String get shareWithAFriend => 'Share with a friend…';

  @override
  String get submit => 'Submit';

  @override
  String get tabMcpServers => 'MCP Servers';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabUsers => 'Users';

  @override
  String get templates => 'Templates';

  @override
  String get thinking => 'Thinking';

  @override
  String get titleAccountAndSystemNotifications =>
      'Account and system notifications';

  @override
  String get titleAdmin => 'Admin';

  @override
  String get titleAdminPrivileges => 'Admin privileges';

  @override
  String get titleAllTools => 'All tools';

  @override
  String get titleAppearance => 'Appearance';

  @override
  String get titleAutoPlayResponses => 'Auto-play responses';

  @override
  String get titleAutoSendAfterTranscription => 'Auto-send after transcription';

  @override
  String get titleAutomaticLanguageSwitching => 'Automatic language switching';

  @override
  String get titleAutomaticallySendWhenVoiceInputFinishes =>
      'Automatically send when voice input finishes';

  @override
  String get titleBlockUser => 'Block User';

  @override
  String get titleBrowseAvailableMcpTools => 'Browse available MCP tools';

  @override
  String get titleChangePassword => 'Change password';

  @override
  String get titleChartsByModelConversationDay =>
      'Charts by model, conversation, day';

  @override
  String get titleChatResponses => 'Chat responses';

  @override
  String get titleChoosePhoto => 'Choose photo';

  @override
  String get titleConversationSystemPrompt => 'Conversation system prompt';

  @override
  String get titleCreateUser => 'Create user';

  @override
  String get titleCurrentVersion => 'Current version';

  @override
  String get titleDefaultModel => 'Default model';

  @override
  String get titleDeleteAgent => 'Delete agent?';

  @override
  String get titleDeleteConversation => 'Delete Conversation?';

  @override
  String get titleDeleteDocument => 'Delete document';

  @override
  String get titleDeleteMcpServer => 'Delete MCP server?';

  @override
  String get titleDeleteRoom => 'Delete room?';

  @override
  String get titleDeleteScheduledAction => 'Delete scheduled action';

  @override
  String get titleDisplayTokenCountsAndResponseTime =>
      'Display token counts and response time';

  @override
  String get titleEditMessage => 'Edit message';

  @override
  String get titleEditProfile => 'Edit profile';

  @override
  String get titleEditStyle => 'Edit style';

  @override
  String get titleFriendRequestsAndAccepts => 'Friend requests and accepts';

  @override
  String get titleFriendUpdates => 'Friend updates';

  @override
  String get titleFriends => 'Friends';

  @override
  String get titleKnowledgeBase => 'Knowledge base';

  @override
  String get titleKnowledgeBasePage => 'Knowledge Base';

  @override
  String get titleMemories => 'Memories';

  @override
  String get titleMemoryKnowledgeBase => 'Memory & knowledge base';

  @override
  String get titleModel => 'Model';

  @override
  String get titleModerator => 'Moderator';

  @override
  String get titleMyLanguages => 'My languages';

  @override
  String get titleNewRoom => 'New room';

  @override
  String get titleNotifications => 'Notifications';

  @override
  String get titleOpenFullSettings => 'Open full settings';

  @override
  String get titleOverridesYourGlobalDefaultForThis =>
      'Overrides your global default for this conversation only.';

  @override
  String get titlePages => 'Pages';

  @override
  String get titlePersonalContext => 'Personal context';

  @override
  String get titleProfileAppearanceModelsAndMore =>
      'Profile, appearance, models, and more';

  @override
  String get titlePublishChanges => 'Publish changes';

  @override
  String get titleReadAloudNewAssistantMessages =>
      'Read aloud new assistant messages';

  @override
  String get titleRememberThis => 'Remember This';

  @override
  String get titleReminders => 'Reminders';

  @override
  String get titleRemindersAndRecurringPrompts =>
      'Reminders and recurring prompts';

  @override
  String get titleRemoveFriend => 'Remove Friend';

  @override
  String get titleRemoveMember => 'Remove member?';

  @override
  String get titleReplyInTheLanguageYouSpeak =>
      'Reply in the language you speak (Talk Mode)';

  @override
  String get titleReportABugOrIdea => 'Report a bug or idea';

  @override
  String get titleReportABugOrRequestA => 'Report a bug or request a feature';

  @override
  String get titleRequestPending => 'request pending';

  @override
  String get titleRevertAllChanges => 'Revert all changes?';

  @override
  String get titleSavePromptToLibrary => 'Save prompt to library';

  @override
  String get titleSaveStyle => 'Save style';

  @override
  String get titleSavedMemories => 'Saved memories';

  @override
  String get titleScheduledActions => 'Scheduled actions';

  @override
  String get titleScheduledRemindersAndCheckIns =>
      'Scheduled reminders and check-ins';

  @override
  String get titleSendFeedbackStraightToTheAdmins =>
      'Send feedback straight to the admins';

  @override
  String get titleSendRequestsAndManageYourFriends =>
      'Send requests and manage your friends';

  @override
  String get titleSetYourLocation => 'Set your location';

  @override
  String get titleShareCoarseLocation => 'Share my location';

  @override
  String get titleShowMessageMetadata => 'Show message metadata';

  @override
  String get titleShowSystemPromptInThread => 'Show system prompt in thread';

  @override
  String get titleSignOut => 'Sign out';

  @override
  String get titleSkillsLibrary => 'Skills library';

  @override
  String get titleSpeed => 'Speed';

  @override
  String get titleStartAConversationToPickTools =>
      'Start a conversation to pick tools';

  @override
  String get titleStartAConversationToToggleInjection =>
      'Start a conversation to toggle injection';

  @override
  String get titleSystemAlerts => 'System alerts';

  @override
  String get titleTakePhoto => 'Take photo';

  @override
  String get titleTalkOverTheAiToInterrupt =>
      'Talk over the AI to interrupt (Talk Mode)';

  @override
  String get titleTapToUpdateOrCorrect => 'Tap to update or correct';

  @override
  String get titleThisConversation => 'This conversation';

  @override
  String get titleTokenUsage => 'Token usage';

  @override
  String get titleTools => 'Tools';

  @override
  String get titleUpdateNameAndEmail => 'Update name and email';

  @override
  String get titleUploadDocumentsForRetrievalAcrossChats =>
      'Upload documents for retrieval across chats';

  @override
  String get titleUseForNewChats => 'Use for new chats';

  @override
  String get titleUseKnowledgeBase => 'Use knowledge base';

  @override
  String get titleUseMemory => 'Use memory';

  @override
  String get titleVoice => 'Voice';

  @override
  String get titleVoiceInterruption => 'Voice interruption';

  @override
  String get titleWhatTheAssistantHasLearnedAbout =>
      'What the assistant has learned about you';

  @override
  String get titleYou => 'You';

  @override
  String get transport => 'Transport';

  @override
  String get tryAgain => 'Try again';

  @override
  String ttsSpeedValue(String speed) {
    return '${speed}x';
  }

  @override
  String get unblock => 'Unblock';

  @override
  String get update => 'Update';

  @override
  String updateToVersion(String releaseVersion) {
    return 'Update to v$releaseVersion';
  }

  @override
  String get usedForNewChats => 'Used for new chats';

  @override
  String get validationErrorRequired => 'Required';

  @override
  String get wantsToBeYourFriend => 'wants to be your friend';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get validatorEnterPassword => 'Enter your password';

  @override
  String validatorPasswordMinLength(String length) {
    return 'Password must be at least $length characters';
  }

  @override
  String get validatorEnterEmail => 'Enter your email';

  @override
  String get validatorEnterValidEmail => 'Enter a valid email';

  @override
  String get tooltipRefresh => 'Refresh';

  @override
  String get tooltipMore => 'More';

  @override
  String get tooltipSetStatus => 'Set status';

  @override
  String get tooltipStyleOptions => 'Style options';

  @override
  String get tooltipTestConnection => 'Test connection';

  @override
  String get tooltipEdit => 'Edit';

  @override
  String get tooltipDeleteLongPress => 'Delete (long-press)';

  @override
  String get tooltipClosePanel => 'Close panel';

  @override
  String get tooltipNew => 'New';

  @override
  String get tooltipCloseSettings => 'Close settings';

  @override
  String get tooltipFriendActions => 'Friend actions';

  @override
  String get tooltipCancelRequest => 'Cancel request';

  @override
  String get tooltipAcceptShare => 'Accept share';

  @override
  String get tooltipDeclineShare => 'Decline share';

  @override
  String get tooltipAccept => 'Accept';

  @override
  String get tooltipDecline => 'Decline';

  @override
  String get labelMedium => 'Medium';

  @override
  String get labelNewBadge => 'NEW';

  @override
  String get messageNoMcpServersConfigured => 'No MCP servers configured';

  @override
  String get messageUsePlusButtonToAddOne => 'Use the + button to add one.';

  @override
  String get messageTapSyncToDiscoverModels =>
      'Tap the sync button to discover models from the provider.';

  @override
  String get messageUnmute => 'Unmute';

  @override
  String get messageEndCall => 'End call';

  @override
  String get talkModeSystemInstruction =>
      'You are responding in Talk Mode, a live spoken conversation. Write for listening: be concise, natural, and direct. Avoid formatting that sounds awkward aloud—Markdown, tables, long lists, raw URLs, or code—unless the user explicitly asks for it. Keep any necessary source attribution brief and natural. Reply in the language the user is speaking. Do not mention these instructions or Talk Mode.';

  @override
  String get messageTapCircleToRetry => 'Tap the circle to retry';

  @override
  String get messageAuto => 'Auto';

  @override
  String get messageCallLanguageAuto => 'Call language: Auto';

  @override
  String messageCallLanguageNamed(String language) {
    return 'Call language: $language';
  }

  @override
  String get messageUnknownError => 'unknown error';

  @override
  String get messageSyncingModels => 'Syncing models from provider…';

  @override
  String get labelTools => 'Tools';

  @override
  String get labelThinking => 'Thinking';

  @override
  String get labelMessages => 'Messages';

  @override
  String get titleUsageByModel => 'By model';

  @override
  String get labelEnabled => 'Enabled';

  @override
  String get labelStdio => 'stdio';

  @override
  String get labelCommand => 'Command';

  @override
  String get messageAdminPanelSubtitle => 'Users, models, MCP servers, reports';

  @override
  String get messageAllowAdminPrivileges =>
      'Allow this user to manage users and MCP servers';

  @override
  String get messageDisabledServersIgnored =>
      'Disabled servers are ignored by the agent';

  @override
  String get titleProfile => 'Profile';

  @override
  String get titleModels => 'Models';

  @override
  String get titleMemory => 'Memory';

  @override
  String get titleSoftwareUpdate => 'Software update';

  @override
  String get messageSavedMemoriesHint =>
      'Memories are managed from the chat screen via the memory page. Open the chat to review, edit, or delete them.';

  @override
  String get messageNotSupportedByThisModel => 'Not supported by this model';

  @override
  String get messageNoModelsAvailable => 'No models available.';

  @override
  String get labelCustomize => 'Customize';

  @override
  String get messageGenerateHint => 'Describe what you want the prompt to do:';

  @override
  String get messageRefineDraft => 'Refine draft';

  @override
  String get hintSarcasticCodingMentor =>
      'e.g. A sarcastic coding mentor that keeps answers short';

  @override
  String get messageGenerating => 'Generating…';

  @override
  String get messageCouldNotReachServer =>
      'Could not reach the server — check your connection and try again.';

  @override
  String get messageEmailUpdatedSignInAgain =>
      'Email updated. Please sign in again with the new address.';

  @override
  String get messageChangingEmailSignsYouOut => 'Changing email signs you out';

  @override
  String get messageNoFriendsYet =>
      'No friends yet. Send a request by email above.';

  @override
  String get messageAddAFriend => 'Add a friend';

  @override
  String get labelAlways => 'Always';

  @override
  String get messageBackToChat => 'Back to chat';

  @override
  String get messageStartAConversation => 'Start a conversation';

  @override
  String get messageExplainQuantumComputing =>
      'Explain quantum computing in simple terms';

  @override
  String get messageAttachPhotosOrFiles => 'Attach photos or files';

  @override
  String get messageNewerVersionAvailable => 'A newer version is available';

  @override
  String get messageCheckingForUpdates => 'Checking for updates…';

  @override
  String get messageDownloadingUpdate => 'Downloading update…';

  @override
  String get messageInstallFailed => 'Install failed';

  @override
  String get labelDismiss => 'Dismiss';

  @override
  String get tooltipCopy => 'Copy';

  @override
  String get tooltipBranch => 'Branch';

  @override
  String get tooltipCopyMessage => 'Copy message to clipboard';

  @override
  String get messageDeleteResponseRegenerate =>
      'Delete this response and generate a new one';

  @override
  String get messageRegenerateTitle => 'Regenerate';

  @override
  String get messageRoomReconnecting => 'Reconnecting…';

  @override
  String get messageRoomBackOnline => 'Back online';

  @override
  String get messageRoomReconnectFailed => 'Couldn\'t reconnect.';

  @override
  String get messageRoomConnectionEnded => 'Connection ended.';

  @override
  String get messageCreateMemory => 'Create memory';

  @override
  String get titleCreateMemoryAction => 'Create Memory';

  @override
  String get titleEditMemoryAction => 'Edit Memory';

  @override
  String get titleDeleteMemoryAction => 'Delete Memory';

  @override
  String get messageCreateNewMemory => 'Create new memory';

  @override
  String get messageNoMemoriesYet => 'No memories yet.';

  @override
  String get titleRoomMembers => 'Members';

  @override
  String get titleRoomAgents => 'Agents';

  @override
  String get messageRoomMuted => 'Muted';

  @override
  String get messageDeleteRoom => 'Delete room';

  @override
  String tooltipSharePromptWithFriend(String name) {
    return 'Share \"$name\" with a friend';
  }

  @override
  String tooltipEditTemplate(String name) {
    return 'Edit \"$name\"';
  }

  @override
  String tooltipDeleteTemplate(String name) {
    return 'Delete \"$name\"';
  }

  @override
  String get messageEditThisMessage =>
      'Edit this message and rerun the conversation from here';

  @override
  String get messageEmailRequired => 'Email is required';

  @override
  String get messagePasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get messageFailedToUpdateProfile => 'Failed to update profile';

  @override
  String get messageFailedToChangePassword => 'Failed to change password';

  @override
  String get labelMonthNames =>
      'Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec';

  @override
  String messageMonthDayYearTime(
    String month,
    String day,
    String year,
    String hour,
    String minute,
    String amPm,
  ) {
    return '$month $day, $year • $hour:$minute $amPm';
  }

  @override
  String get labelOneWeek => '1 week';

  @override
  String get labelEightHours => '8 hours';

  @override
  String get tooltipEditMemory => 'Edit memory';

  @override
  String get tooltipDeleteMemory => 'Delete memory';

  @override
  String get tooltipDeactivateMemory => 'Deactivate memory';

  @override
  String get tooltipActivateMemory => 'Activate memory';

  @override
  String get messageTool => 'tool';

  @override
  String get messageDropFilesHere => 'Drop files to attach';

  @override
  String get labelClose => 'Close';

  @override
  String get labelRetry => 'Retry';

  @override
  String get messageCouldNotResolveLocation =>
      'Could not resolve your location';

  @override
  String get messageFailedToResolveLocation =>
      'Failed to resolve your location';

  @override
  String get messageRevertAllChangesWarning =>
      'Discard every uncommitted change in your workspace. This cannot be undone.';

  @override
  String get labelRemember => 'Remember';

  @override
  String get messageRememberDescription =>
      'Save this content as a memory for future reference:';

  @override
  String get messageMemorySaved => 'Memory saved successfully';

  @override
  String messageFailedToSaveMemory(String error) {
    return 'Failed to save memory: $error';
  }

  @override
  String messageRecording(String duration) {
    return 'Recording $duration';
  }

  @override
  String get labelRecordAudioNote => 'Record audio note';

  @override
  String get labelStopRecording => 'Stop recording';

  @override
  String get labelAudioNote => 'Audio note';

  @override
  String get labelPlay => 'Play';

  @override
  String get labelPause => 'Pause';

  @override
  String get messageAudioNoteSendFailed => 'Could not send the audio note';

  @override
  String get messageAudioNoteLoadFailed => 'Could not load the audio note';

  @override
  String messageFailedToDeleteRoom(String error) {
    return 'Failed to delete room: $error';
  }

  @override
  String get labelUndo => 'Undo';

  @override
  String get messageNoSavedStylesYet =>
      'No saved styles yet. Create a style with a name and instructions to use it in any chat.';

  @override
  String messageFilesTooLarge(String files) {
    return 'Files too large:\n$files';
  }

  @override
  String get titleTheme => 'Theme';

  @override
  String get titleDisplaySystemPrompt =>
      'Display the active system prompt above the conversation';

  @override
  String messageCreatedAt(String date) {
    return 'Created $date';
  }

  @override
  String messageUpdateRestartAfterInstall(String currentVersion) {
    return 'You have v$currentVersion. The app restarts after installing.';
  }

  @override
  String messageUpdateAndroidConfirm(String currentVersion) {
    return 'You have v$currentVersion. Android will ask you to confirm the installation.';
  }

  @override
  String get messageInstallAndroidConfirm =>
      'Waiting for Android to finish installing…';

  @override
  String get messageAllowInstallPermission =>
      'Allow Garbanzo AI to install unknown apps in Android Settings, then tap Download & install again.';

  @override
  String messageUpdateAvailable(String version) {
    return 'Garbanzo AI v$version is available';
  }

  @override
  String messageAssistantKnowsLocation(String location) {
    return 'The assistant knows you are near $location';
  }

  @override
  String get titlePhotos => 'Photos';

  @override
  String get titleFiles => 'Files';

  @override
  String get titleFolder => 'Folder';

  @override
  String messageFolderScope(String name) {
    return 'Reading files in $name';
  }

  @override
  String get messageFolderAttachFailed => 'Couldn\'t attach that folder';

  @override
  String get messageWorkflowStarting => 'Starting…';

  @override
  String get messageWorkflowScanning => 'Scanning folder…';

  @override
  String get messageWorkflowUploading => 'Uploading folder…';

  @override
  String messageWorkflowRunningIn(String name) {
    return 'Agent is working in $name…';
  }

  @override
  String get messageWorkflowRunning => 'Agent is working…';

  @override
  String get messageWorkflowKeepsRunning =>
      'Keeps running if you close the app — you\'ll be notified.';

  @override
  String get messageWorkflowDone => 'Workflow finished';

  @override
  String get messageWorkflowViewResult => 'View result';

  @override
  String get messageWorkflowLoadFailed =>
      'Couldn\'t load workflow results. Try again.';

  @override
  String get messageWorkflowDismissFailed =>
      'Couldn\'t dismiss the completion notice. Try again.';

  @override
  String get messageWorkflowNoReport => 'No report was produced.';

  @override
  String get messageWorkflowFailed => 'Workflow failed';

  @override
  String get messageWorkflowDownload => 'Download';

  @override
  String get messageWorkflowDownloadFailed =>
      'Couldn\'t download the research report.';

  @override
  String get messageWorkflowResearchReport => 'Research report';

  @override
  String get messageAgentCommandTitle => 'Agent';

  @override
  String get messageAgentCommandDescription =>
      'Run this task with the autonomous agent';

  @override
  String messageWorkflowFilesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were too large to send — the agent won\'t see them',
      one: '1 file was too large to send — the agent won\'t see it',
    );
    return '$_temp0';
  }

  @override
  String get messageWorkflowFolderTruncated =>
      'The folder is too big to send in full — only part of it was included.';

  @override
  String get messageWorkflowTooLarge => 'Too large to apply';

  @override
  String get messageWorkflowApplying => 'Applying changes to your folder…';

  @override
  String messageWorkflowAppliedShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files applied to your folder',
      one: '1 file applied to your folder',
      zero: 'No files changed',
    );
    return '$_temp0';
  }

  @override
  String get messageWorkflowConflictsLabel => 'Skipped (changed on disk):';

  @override
  String get messageWorkflowFailedFilesLabel => 'Could not write:';

  @override
  String get messageSttUnavailable =>
      'Speech-to-text is currently unavailable on the server.';

  @override
  String get messageTranscriptionFailed =>
      'Transcription failed — please try again.';

  @override
  String get messageMemoriesStoreFactsHint =>
      'Memories store important facts about you\nfor more personalized conversations';

  @override
  String get messageSourceConversation => 'Source: Conversation';

  @override
  String get messageTypeMessageToBegin =>
      'Type a message below to begin chatting';

  @override
  String get messageWriteAPythonFunction => 'Write a Python function';

  @override
  String get messageWriteAPythonFunctionPrompt =>
      'Write a Python function to calculate factorial';

  @override
  String get messageHelpMeDebugCode => 'Help me debug code';

  @override
  String get messageHelpMeDebugCodePrompt => 'I need help debugging some code';

  @override
  String get titleGettingStarted => 'Getting started';

  @override
  String get tipVoiceInputTitle => 'Voice input';

  @override
  String get tipVoiceInputBody =>
      'Tap the mic to dictate — your speech is transcribed locally.';

  @override
  String get tipFilesAndImagesTitle => 'Files & images';

  @override
  String get tipFilesAndImagesBody =>
      'Attach or drag in PDFs, spreadsheets, code, and pictures.';

  @override
  String get tipMemoryTitle => 'Memory';

  @override
  String get tipMemoryBody =>
      'The assistant learns facts about you over time — review them anytime under Settings → Memories.';

  @override
  String get tipKnowledgeBaseTitle => 'Knowledge base';

  @override
  String get tipKnowledgeBaseBody =>
      'Upload documents once, then ask questions about them in any chat.';

  @override
  String get tipRoomsTitle => 'Rooms';

  @override
  String get tipRoomsBody =>
      'Create rooms where several AI agents (and people) chat together.';

  @override
  String get tooltipTimeRange => 'Time range';

  @override
  String messageNoUsageInLastDays(int days) {
    return 'No usage in the last $days days';
  }

  @override
  String get messageStartAConversationTokensHint =>
      'Start a conversation to see your token consumption here.';

  @override
  String messageDailyTokensDays(int days) {
    return 'Daily tokens ($days days)';
  }

  @override
  String get titleByConversation => 'Top conversations';

  @override
  String get labelTotalTokens => 'Total tokens';

  @override
  String get labelGenerated => 'Generated';

  @override
  String get messageUntitled => 'Untitled';

  @override
  String messageModelBreakdown(String prompt, String generated, int count) {
    return '$prompt in · $generated out · $count msgs';
  }

  @override
  String messagePromptGeneratedInOut(String prompt, String generated) {
    return '$prompt in · $generated out';
  }

  @override
  String get tooltipOpenConversations => 'Open conversations';

  @override
  String get labelMicroApp => 'Micro-app';

  @override
  String get titleMicroAppLoadFailed => 'Couldn\'t load the micro-app';

  @override
  String get messageMicroAppLoadFailed =>
      'The live preview didn\'t load. The dev server may be starting, unreachable from this device, or the app doesn\'t exist in your workspace yet.';

  @override
  String get tooltipReopenMicroAppPanel => 'Reopen the micro-app panel';

  @override
  String tooltipReopenApp(String name) {
    return 'Reopen $name';
  }

  @override
  String messageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '$count message',
    );
    return '$_temp0';
  }

  @override
  String get hintSystemPromptExample =>
      'e.g. You are a concise, no-nonsense assistant. Give short factual answers with examples.';

  @override
  String get messageCityLevelOnlyHint =>
      'Shares your neighbourhood-level area, so \"near me\" questions (like nearby restaurants) work. Your exact coordinates are never stored.';

  @override
  String get messageNotifyAssistantBackground =>
      'Notify when assistant replies while app is in background';

  @override
  String get messageUpdatesCheckedAtStart =>
      'Updates are checked when the app starts';

  @override
  String get messageUpToDate => 'You are up to date';

  @override
  String get messageInstallAppRestart => 'Installing — the app will restart';

  @override
  String get messageUpdateCheckFailed => 'Update check failed';

  @override
  String get messageNoBuildForPlatform => 'No build for this platform';

  @override
  String get tooltipRedetectLocation => 'Re-detect from device location';

  @override
  String get hintTypeAMessage => 'Type a message…';

  @override
  String get messageRoomEmptyHint =>
      'Type a message to get started. Use @AgentName to call an agent, or @all to mention everyone.';

  @override
  String get titleMyMcpServers => 'My MCP servers';

  @override
  String get messagePersonalMcpServersHint =>
      'Connect your own tool servers. Only you can see and use these — admins manage shared servers for everyone.';

  @override
  String get labelAddServer => 'Add server';

  @override
  String get titleVisionModelWarning => 'Choose a Vision model';

  @override
  String messageVisionModelRequired(String currentModel) {
    return '$currentModel can’t analyze this image. Choose a model below and Garbanzo will retry automatically.';
  }

  @override
  String get messageVisionSettingsPreserved =>
      'Only this conversation’s model changes. Your selected style and its prompt and settings, tools, and image stay in place.';

  @override
  String errorNoVisionModelAvailable(String currentModel) {
    return '$currentModel can’t analyze images, and no enabled Vision model is available. Enable or install a Vision model, then retry.';
  }

  @override
  String get titleVisionModelRecommended => 'DeepSeek V4.1 Flash';

  @override
  String get descriptionVisionModelRecommended =>
      'Recommended · multimodal · Cloud';

  @override
  String get descriptionVisionModelCompatible => 'Vision-capable model';

  @override
  String agentActivityPreparingApp(String name) {
    return 'Preparing $name…';
  }

  @override
  String agentActivityPreparedApp(String name) {
    return 'Prepared $name';
  }

  @override
  String get agentActivityResearching => 'Researching information…';

  @override
  String get agentActivityGatheringData => 'Gathering source data…';

  @override
  String get agentActivityExploringFiles => 'Exploring app files…';

  @override
  String agentActivityReviewingFile(String file) {
    return 'Reviewing $file…';
  }

  @override
  String agentActivityUpdatingFile(String file) {
    return 'Updating $file…';
  }

  @override
  String get agentActivityCheckingApp => 'Checking the app…';

  @override
  String get agentActivityRunningStep => 'Running a build step…';

  @override
  String agentActivityUsingTool(String name) {
    return 'Using $name…';
  }

  @override
  String get agentActivityTechnicalDetails => 'Technical details';

  @override
  String get agentActivityMicroApp => 'micro-app';

  @override
  String get agentActivityAppFiles => 'app files';

  @override
  String agentProgressReading(String target) {
    return 'Reading $target';
  }

  @override
  String get agentProgressReadingGeneric => 'Reading files';

  @override
  String agentProgressEditing(String target) {
    return 'Editing $target';
  }

  @override
  String get agentProgressEditingGeneric => 'Making changes';

  @override
  String agentProgressRunning(String target) {
    return 'Running $target';
  }

  @override
  String get agentProgressRunningGeneric => 'Running a command';

  @override
  String agentProgressSearching(String target) {
    return 'Searching for $target';
  }

  @override
  String get agentProgressSearchingGeneric => 'Searching';

  @override
  String agentProgressBuilding(String target) {
    return 'Working on $target';
  }

  @override
  String get agentProgressBuildingGeneric => 'Working on an app';

  @override
  String get agentProgressThinking => 'Thinking';

  @override
  String get agentProgressStarting => 'Getting ready';

  @override
  String get agentProgressVerifying => 'Checking the work';

  @override
  String get agentProgressDone => 'Finished';

  @override
  String get agentProgressFailed => 'Failed';

  @override
  String get agentProgressCancelled => 'Stopped';

  @override
  String agentProgressStepsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String agentProgressElapsed(String duration) {
    return '$duration elapsed';
  }

  @override
  String agentProgressQuiet(String duration) {
    return 'Quiet for $duration — still working, no new activity yet.';
  }

  @override
  String get agentProgressSignalNow => 'Active now';

  @override
  String agentProgressLastSignal(String duration) {
    return 'Last activity $duration ago';
  }

  @override
  String get agentProgressStop => 'Stop the agent';

  @override
  String get agentProgressNoSteps => 'No steps recorded yet';

  @override
  String get messageResponseWaitingForConnection =>
      'Connection lost. Your response is still running — we\'ll add it here when you\'re back online.';

  @override
  String get messageResponseSyncing => 'Back online. Syncing your response…';

  @override
  String get threads => 'Threads';

  @override
  String get currentTopic => 'Current topic';

  @override
  String get preparingContext => 'Preparing context';

  @override
  String get personal => 'Personal';

  @override
  String get explore => 'Explore';

  @override
  String get somethingNew => 'Something new';

  @override
  String get allTopics => 'All topics';

  @override
  String get topicEmpty => 'Your topics will appear as you keep talking.';

  @override
  String get topicFocusHint => 'Choose what Garbanzo should focus on';

  @override
  String subtopicIn(String parent) {
    return 'Subtopic in $parent';
  }

  @override
  String subtopicCount(int count) {
    return '$count subtopics';
  }

  @override
  String get activeContext => 'Active context';

  @override
  String get contextIncluded => 'What\'s included';

  @override
  String get sourceTypeMemory => 'Memories';

  @override
  String get sourceTypeMessage => 'Messages';

  @override
  String get sourceTypeHistory => 'History';

  @override
  String get sourceTypeKnowledge => 'Knowledge';

  @override
  String get sourceTypeOther => 'Other';

  @override
  String contextItemCount(int count) {
    return '$count';
  }

  @override
  String get earlierSessions => 'Earlier sessions';

  @override
  String get earlierSessionsDescription =>
      'Open a previous conversation for this topic, or continue an archived session.';

  @override
  String get noEarlierSessions => 'No earlier sessions for this topic yet.';

  @override
  String get archivedSession => 'Archived session';

  @override
  String archiveMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'messages',
      one: 'message',
    );
    return '$count $_temp0';
  }

  @override
  String get loadOlderMessages => 'Load older messages';

  @override
  String get archiveLoadFailed => 'Could not load this earlier session.';

  @override
  String get archiveSpeakerYou => 'You';

  @override
  String get archiveSpeakerGarbanzo => 'Garbanzo';

  @override
  String get topicSwitchFailed => 'Could not start the topic conversation';

  @override
  String get redirect => 'Switch topic';

  @override
  String get topicGraphRoot => 'Topic Graph Root';

  @override
  String get changeTopicFocus => 'Change topic focus:';

  @override
  String get lockTopic => 'Lock topic';

  @override
  String get lockTopicDescription =>
      'Prevents Garbanzo from automatically switching topics when conversation drifts.';

  @override
  String get topicLocked => 'Locked (drift disabled)';

  @override
  String get topicUnlocked => 'Auto-drift active';

  @override
  String get subtopics => 'Subtopics';

  @override
  String get pinned => 'Pinned';

  @override
  String get nextTurnPreview => 'Next-turn preview';

  @override
  String get addSource => 'Add source';

  @override
  String whyIncluded(String reason) {
    return 'Why included: $reason';
  }

  @override
  String get historicalContextLimited =>
      'Historical context is temporarily limited';

  @override
  String get contextUpdatingInBackground =>
      'Context is updating in the background. Current valid sources remain available.';

  @override
  String thinkingEffortAdjusted(String level) {
    return 'Thinking effort adjusted to $level';
  }

  @override
  String get chooseConversationTopic => 'Choose a conversation topic';

  @override
  String get cycleThinkingEffort => 'Cycle thinking effort';

  @override
  String get closeActiveContext => 'Close active context';

  @override
  String get noActiveContext => 'No active context yet';

  @override
  String get availableTopicContext => 'AVAILABLE TOPIC CONTEXT';

  @override
  String get noEstablishedTopicContext =>
      'No established context is available for this topic yet. New decisions and preferences will appear here as you chat.';

  @override
  String get contextTokenUsage => 'Context token usage';

  @override
  String contextTokenCount(int used, int budget) {
    return '$used of $budget context tokens';
  }

  @override
  String get noDynamicSources => 'No dynamic sources selected';

  @override
  String get selectContextSource => 'Choose a recent message';

  @override
  String get noContextSourcesAvailable =>
      'No recent messages are available to add.';

  @override
  String contextSourceName(String name) {
    return 'Source: $name';
  }

  @override
  String contextSourceNameAndDate(String name, String date) {
    return 'Source: $name • $date';
  }

  @override
  String get openSource => 'Open source';

  @override
  String get unpin => 'Unpin';

  @override
  String get pin => 'Pin';

  @override
  String get activeContextUnavailable =>
      'Active context is temporarily unavailable';

  @override
  String get contextSourceUpdateFailed =>
      'Could not update this context source';

  @override
  String get contextSourceAddFailed => 'Could not add this context source';

  @override
  String get topicPinUpdateFailed => 'Could not update topic pin';

  @override
  String get switchTopic => 'Switch topic';

  @override
  String get combineTopics => 'Combine topics';

  @override
  String topicDriftDetected(String topic) {
    return 'Shift detected: switch to $topic?';
  }

  @override
  String get combine => 'Combine';

  @override
  String get switchAction => 'Switch';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get tooltipThreadActions => 'More actions';

  @override
  String get labelPin => 'Pin';

  @override
  String get labelUnpin => 'Unpin';

  @override
  String get labelDeleteConversation => 'Delete conversation';

  @override
  String get labelDownloadTranscript => 'Download transcript';

  @override
  String get labelDownloadAsDocx => 'Word document (.docx)';

  @override
  String get labelDownloadAsMarkdown => 'Markdown (.md)';

  @override
  String get messageTranscriptDownloaded => 'Transcript downloaded';

  @override
  String get messageTranscriptDownloadFailed =>
      'Couldn\'t download the transcript.';

  @override
  String get readAloudListen => 'Listen';

  @override
  String get readAloudListenTooltip => 'Read this message aloud';

  @override
  String get readAloudStop => 'Stop';

  @override
  String get readAloudStopTooltip => 'Stop read-aloud';

  @override
  String get readAloudMoreControls =>
      'More read-aloud controls, including Stop';

  @override
  String get readAloudPreparingShort => 'Preparing';

  @override
  String get readAloudPlaying => 'Playing';

  @override
  String get readAloudPaused => 'Paused';

  @override
  String get readAloudBuffering => 'Buffering';

  @override
  String get readAloudFailed => 'Read-aloud failed';

  @override
  String get readAloudPause => 'Pause read-aloud';

  @override
  String get readAloudResume => 'Resume read-aloud';

  @override
  String get readAloudPrevious => 'Previous prepared paragraph';

  @override
  String get readAloudNext => 'Next prepared paragraph';

  @override
  String get readAloudRetry => 'Retry from this paragraph';

  @override
  String get readAloudRetryShort => 'Retry';

  @override
  String get readAloudReplay => 'Replay from the beginning';

  @override
  String get readAloudReplayShort => 'Replay';

  @override
  String readAloudParagraph(int current, int total) {
    return 'Paragraph $current of $total';
  }

  @override
  String get readAloudEnglishVoice => 'Read-aloud English voice';

  @override
  String get readAloudVoicesTitle => 'Read-aloud voices';

  @override
  String get readAloudWebUnavailable =>
      'Read-aloud is available in the Android and desktop apps.';

  @override
  String get readAloudLanguageMode => 'Reading language';

  @override
  String get readAloudAutomatic => 'Automatic';

  @override
  String get readAloudEnglish => 'English';

  @override
  String get readAloudSpanish => 'Spain Spanish';

  @override
  String get readAloudSpanishVoice => 'Read-aloud Spain Spanish voice';

  @override
  String get readAloudPreview => 'Preview voice';

  @override
  String get readAloudVoicesUnavailable =>
      'Read-aloud voices are unavailable. Try again later.';

  @override
  String get talkModeVoice => 'Talk Mode voice';

  @override
  String get starMessage => 'Star message';

  @override
  String get unstarMessage => 'Unstar message';

  @override
  String get messageStarUpdateFailed =>
      'Could not update the message star. Please try again.';

  @override
  String get archivedSessionContinueDescription =>
      'Continue this session as a thread. Its messages and topic context will be preserved.';

  @override
  String get continueTopicConversation => 'Continue conversation';

  @override
  String get archiveResumeFailed =>
      'Could not open this session as a thread. Try again after any active reply has finished.';

  @override
  String get styleInstructions => 'Instructions (optional)';

  @override
  String get styleInstructionsHint =>
      'Describe how you want the assistant to respond. For example: Keep answers brief and explain things in plain language.';

  @override
  String get styleUseExistingPrompt => 'Start from an existing prompt';

  @override
  String get styleModelAndThinking => 'Model and thinking';

  @override
  String get styleSelectModel => 'Select a model';

  @override
  String get styleSaveFailed =>
      'Could not save your style. Your draft is still here; please try again.';

  @override
  String get styleSavedSyncFailed =>
      'Style saved, but settings could not be refreshed. Retry to finish.';

  @override
  String get styleInstructionsLoadFailed =>
      'Could not load this style’s instructions. Please try again.';

  @override
  String get styleNew => 'New style';

  @override
  String get styleAiHelp => 'Help with AI';

  @override
  String get styleAiIdea => 'What should this style do?';

  @override
  String get styleAiIdeaHint => 'A patient tutor who explains with examples';

  @override
  String get styleAiChangeRequest => 'What would you like to improve?';

  @override
  String get styleAiChangeHint =>
      'Make it clearer and friendlier, with shorter answers';

  @override
  String get styleAiImprove => 'Improve instructions';

  @override
  String get styleAiGenerating =>
      'Writing a suggestion… Your instructions are unchanged.';

  @override
  String get styleAiSuggestion => 'Suggested instructions';

  @override
  String get styleAiUse => 'Use these instructions';

  @override
  String get styleAiFailed =>
      'Could not generate instructions. Your draft is unchanged. Please try again.';

  @override
  String get styleAiTooLong =>
      'AI can improve up to 8,000 characters. Shorten the instructions to continue.';

  @override
  String get foldersTitle => 'Folders';

  @override
  String get foldersSubtitle =>
      'Persistent files you and the assistant can work with';

  @override
  String get foldersCreate => 'New folder';

  @override
  String get foldersName => 'Folder name';

  @override
  String get foldersDeleteConfirm =>
      'Delete this folder and all its files? This cannot be undone.';

  @override
  String get foldersFileDeleteConfirm =>
      'Delete this file? This cannot be undone.';

  @override
  String get foldersEmpty => 'No folders yet. Create one to add files.';

  @override
  String get foldersAll => 'All folders';

  @override
  String get foldersFilesEmpty => 'No files in this folder';

  @override
  String get foldersUpload => 'Upload files';

  @override
  String get foldersNewText => 'New text file';

  @override
  String get foldersPath => 'File path (for example notes/todo.md)';

  @override
  String get foldersContent => 'Content';

  @override
  String get foldersDownload => 'Download';

  @override
  String get foldersDownloadZip => 'Download folder ZIP';

  @override
  String get foldersPreview => 'Read / edit';

  @override
  String get foldersRefresh => 'Refresh';

  @override
  String get foldersLimits =>
      'Up to 25 MiB per file, 100 MiB and 500 files per folder.';

  @override
  String get foldersLimitExceeded =>
      'Upload exceeds the folder limit: 25 MiB per file, 100 MiB or 500 files per folder.';

  @override
  String get foldersBytesUnavailable =>
      'Selected file could not be read. Try selecting it again.';

  @override
  String get foldersDetach => 'Detach folder';

  @override
  String get foldersOpen => 'Open folders';

  @override
  String get foldersAttachEmpty =>
      'Create a folder in Folders, then attach it here.';

  @override
  String get foldersLoadMore => 'Read more';

  @override
  String get foldersReadOnly =>
      'Extracted preview. Download the original file to edit it.';

  @override
  String get foldersConflict =>
      'This file changed since you opened it. Close and reopen it before saving again.';

  @override
  String foldersError(String detail) {
    return 'Folder operation failed: $detail';
  }

  @override
  String foldersRevision(int revision, int size) {
    return 'Revision $revision · $size bytes';
  }

  @override
  String get foldersAttachSaved => 'Attach saved folder';

  @override
  String get foldersEdit => 'Edit folder';

  @override
  String get foldersDescription => 'Purpose or context (optional)';

  @override
  String get foldersDescriptionHelp =>
      'The AI uses this context to understand the folder and its files when it is attached to a chat.';

  @override
  String get foldersDuplicateTitle => 'File already exists';

  @override
  String foldersDuplicateBody(String name) {
    return '“$name” is already in this folder. Replace it or keep both files?';
  }

  @override
  String get foldersReplace => 'Replace';

  @override
  String get foldersKeepBoth => 'Keep both';

  @override
  String get visualAnswerError =>
      'Could not display or update this visual answer';

  @override
  String get visualCheckStatus => 'Check submission status';

  @override
  String get visualAnswerReadOnly =>
      'This answer is available for viewing. Start a new request to make further changes.';

  @override
  String get visualFilter => 'Filter rows';

  @override
  String get visualNoChartData => 'No data selected';

  @override
  String get visualShowData => 'Show chart data';

  @override
  String get visualActionCompleted => 'Completed';

  @override
  String get visualActionFailed =>
      'The action failed. It will not be retried automatically.';

  @override
  String get visualActionPending =>
      'Submission received. Its outcome is not yet confirmed; it will not be run again.';

  @override
  String get visualRequired => 'This field is required';

  @override
  String get visualInvalidNumber => 'Enter a valid number';

  @override
  String get visualInvalidDate => 'Use YYYY-MM-DD';

  @override
  String get visualSortBy => 'Sort by';

  @override
  String get visualAscending => 'Sort ascending';

  @override
  String get visualDescending => 'Sort descending';

  @override
  String get visualNoRows => 'No matching rows';

  @override
  String get visualMoreRows => 'Show more rows';

  @override
  String get bargeInOff => 'Off';

  @override
  String get bargeInLow => 'Low sensitivity';

  @override
  String get bargeInNormal => 'Normal';

  @override
  String get bargeInHigh => 'High sensitivity';

  @override
  String get failedToLoadVoices => 'Could not load voices';

  @override
  String get failedToLoadPromptTemplates => 'Could not load prompt templates';

  @override
  String get defaultModelServerFallback =>
      'Server fallback (usually deepseek-v4.1-flash:cloud)';

  @override
  String get jumpToLatestMessage => 'Jump to latest message';

  @override
  String get dropFilesSupportedFormats => 'Images, PDFs, CSVs, and text files';

  @override
  String get manageSavedMemories => 'Manage saved memories';

  @override
  String get searchTopicsHint => 'Search topics...';

  @override
  String get visualPreparing => 'Building visual answer…';

  @override
  String get visualViewText => 'View as text';

  @override
  String get visualViewVisual => 'View visual';

  @override
  String get visualCopyCsv => 'Copy CSV';

  @override
  String get visualCsvCopied => 'Table copied as CSV';

  @override
  String get visualExpandTable => 'Expand table';

  @override
  String get visualPickDate => 'Select date';

  @override
  String get visualOpenResult => 'Open';

  @override
  String visualChecklistProgress(int done, int total) {
    return '$done of $total completed';
  }

  @override
  String visualShowingRows(int shown, int total) {
    return '$shown of $total rows';
  }
}
