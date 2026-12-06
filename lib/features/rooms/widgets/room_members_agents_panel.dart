import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:garbanzo_ai/core/widgets/animated_dialog.dart';
import 'package:garbanzo_ai/core/widgets/user_avatar.dart';
import 'package:garbanzo_ai/features/chat/models/thinking_level.dart';
import 'package:garbanzo_ai/features/friends/providers/friends_provider.dart';
import 'package:garbanzo_ai/features/friends/widgets/friend_picker_field.dart';
import 'package:garbanzo_ai/features/rooms/models/room_models.dart';
import 'package:garbanzo_ai/features/rooms/providers/room_provider.dart';
import 'package:garbanzo_ai/features/rooms/widgets/add_agent_dialog.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

/// Modal sheet listing room members and AI agents with invite, edit, and
/// removal actions.
class RoomMembersAgentsPanel extends StatelessWidget {
  const RoomMembersAgentsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoomProvider>();
    final room = provider.currentRoom;
    if (room == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      shrinkWrap: true,
      children: [
        Text(l10n.titleRoomMembers, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        for (final m in room.members)
          ListTile(
            leading: UserAvatar(
              profilePictureB64: m.profilePictureB64,
              displayName: m.displayName,
              backgroundColor: provider.onlineUsers.contains(m.userId)
                  ? Colors.green
                  : Colors.grey,
              foregroundColor: Colors.white,
              radius: 20,
            ),
            title: Text(m.displayName),
            subtitle: Text(_memberSubtitle(m)),
            trailing: m.role == 'owner'
                ? null
                : IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: l10n.titleRemoveMember,
                    onPressed: () => _confirmRemoveMember(context, provider, m),
                  ),
          ),
        TextButton.icon(
          onPressed: () => _showInviteDialog(context, provider),
          icon: const Icon(Icons.person_add),
          label: Text(l10n.labelInviteMembers),
        ),
        const Divider(height: 32),
        Text(l10n.titleRoomAgents, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        for (final a in room.agents)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.tertiaryContainer,
              foregroundColor: theme.colorScheme.onTertiaryContainer,
              child: a.avatar != null && a.avatar!.isNotEmpty
                  ? Text(a.avatar!, style: const TextStyle(fontSize: 18))
                  : const Icon(Icons.smart_toy, size: 18),
            ),
            title: Text(a.name),
            subtitle: Text(_agentSubtitle(a)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n.editAgentTitle,
                  onPressed: () =>
                      showAddAgentDialog(context, provider, existing: a),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.titleDeleteAgent,
                  onPressed: () => _confirmDeleteAgent(context, provider, a),
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: () => showAddAgentDialog(context, provider),
          icon: const Icon(Icons.smart_toy_outlined),
          label: Text(l10n.addAgentTitle),
        ),
      ],
    );
  }

  String _memberSubtitle(RoomMember m) {
    final hasName = m.fullName != null && m.fullName!.trim().isNotEmpty;
    return hasName ? '${m.userId} · ${m.role}' : m.role;
  }

  String _agentSubtitle(RoomAgent a) {
    final parts = <String>[a.model, _modeLabel(a.responseMode)];
    if (a.thinkingLevel != null) {
      parts.add('thinking ${a.thinkingLevel!.label.toLowerCase()}');
    }
    if (a.isModerator) parts.add('moderator');
    return parts.join(' · ');
  }

  String _modeLabel(String mode) {
    switch (mode) {
      case 'mention':
        return 'on @mention';
      case 'always':
        return 'always replies';
      case 'round_robin':
        return 'round-robin';
      case 'auto':
        return 'auto (smart)';
      default:
        return mode;
    }
  }

  Future<void> _confirmRemoveMember(
    BuildContext context,
    RoomProvider provider,
    RoomMember member,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showAnimatedDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.titleRemoveMember),
        content: Text(l10n.removeMemberFromRoomMessage(member.userId)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await provider.removeMember(member.userId);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToRemoveMember('$e'))),
        );
      }
    }
  }

  Future<void> _confirmDeleteAgent(
    BuildContext context,
    RoomProvider provider,
    RoomAgent agent,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showAnimatedDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.titleDeleteAgent),
        content: Text(l10n.deleteAgentConfirmation(agent.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await provider.deleteAgent(agent.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.failedToDeleteAgent('$e'))));
      }
    }
  }

  Future<void> _showInviteDialog(
    BuildContext context,
    RoomProvider provider,
  ) async {
    final pickerKey = GlobalKey<FriendPickerFieldState>();
    final memberEmails =
        provider.currentRoom?.members.map((m) => m.userId).toSet() ?? {};
    final l10n = AppLocalizations.of(context)!;
    unawaited(context.read<FriendsProvider>().refresh());

    await showAnimatedDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.labelInviteMembers),
        content: SizedBox(
          width: 420,
          child: Consumer<FriendsProvider>(
            builder: (_, friends, _) => FriendPickerField(
              key: pickerKey,
              friends: friends.friends,
              label: 'Friends or any email',
              excludeEmails: memberEmails,
              onChanged: (_) {},
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              pickerKey.currentState?.commitPendingText();
              final emails = pickerKey.currentState?.selectedEmails ?? const [];
              if (emails.isEmpty) return;
              try {
                for (final email in emails) {
                  await provider.addMember(email);
                }
                if (ctx.mounted) Navigator.of(ctx).pop();
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(
                    ctx,
                  ).showSnackBar(SnackBar(content: Text('Failed: $e')));
                }
              }
            },
            child: Text(l10n.invite),
          ),
        ],
      ),
    );
  }
}
