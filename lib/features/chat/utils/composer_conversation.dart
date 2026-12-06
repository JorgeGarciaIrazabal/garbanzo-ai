import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import 'package:garbanzo_ai/features/chat/models/chat_attachment.dart';
import 'package:garbanzo_ai/features/chat/models/conversation.dart';
import 'package:garbanzo_ai/features/chat/providers/chat_provider.dart';
import 'package:garbanzo_ai/features/topics/providers/topic_discovery_provider.dart';

/// The topic landing edits settings and attachments for the next thread.
/// The legacy primary remains loaded only as a history and API source.
Conversation? composerConversation(BuildContext context, {bool listen = true}) {
  final conversation = Provider.of<ChatProvider>(
    context,
    listen: listen,
  ).currentConversation;
  if (conversation?.isPrimary == true &&
      Provider.of<TopicDiscoveryProvider?>(
            context,
            listen: listen,
          )?.showLanding ==
          true) {
    return null;
  }
  return conversation;
}

/// Ensures an independent non-primary conversation exists before attaching a
/// virtual folder from the composer.
Future<String> ensureComposerFolderConversation({
  required ChatProvider chatProvider,
  required TopicDiscoveryProvider topicDiscovery,
}) async {
  var conversation = chatProvider.currentConversation;
  if (conversation == null ||
      (conversation.isPrimary && topicDiscovery.showLanding)) {
    conversation = await chatProvider.createConversation();
    if (conversation == null) {
      throw StateError(chatProvider.error ?? 'Could not create conversation');
    }
    topicDiscovery.conversationStarted();
  }
  return conversation.id;
}

Future<void> submitChatComposerMessage({
  required ChatProvider chatProvider,
  required TopicDiscoveryProvider topicDiscovery,
  required String message,
  required List<ChatAttachment> attachments,
}) async {
  if (topicDiscovery.startingTopic || chatProvider.isSending) return;
  // The landing map is the "no topic chosen yet" surface: every explicit
  // selection closes it (setSelectedTopic/activate set showLanding false), so
  // while it is visible a send starts a clean regular thread. Do not key this
  // on `selectedTopic` — the delayed server sync (synchronizeSelectedTopic)
  // repopulates it from the primary's persisted active topic without closing
  // the landing, which would append the message to the primary's loaded
  // history instead of opening an empty thread (user report 41c79409).
  final startsRegularThread =
      chatProvider.currentConversation?.isPrimary == true &&
      topicDiscovery.showLanding;
  if (startsRegularThread) {
    await chatProvider.createConversation(
      initialMessage: message,
      initialAttachments: attachments,
    );
    return;
  }
  await chatProvider.sendMessage(message, attachments: attachments);
}
