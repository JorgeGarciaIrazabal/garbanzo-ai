import 'package:garbanzo_ai/features/chat/models/agent_activity.dart';
import 'package:garbanzo_ai/l10n/gen/app_localizations.dart';

String agentActivityStepLabel(
  AgentActivityStep step,
  AppLocalizations l10n, {
  required bool active,
}) {
  return switch (step.kind) {
    AgentActivityKind.prepareApp =>
      active
          ? l10n.agentActivityPreparingApp(
              step.target ?? l10n.agentActivityMicroApp,
            )
          : l10n.agentActivityPreparedApp(
              step.target ?? l10n.agentActivityMicroApp,
            ),
    AgentActivityKind.research => l10n.agentActivityResearching,
    AgentActivityKind.gatherData => l10n.agentActivityGatheringData,
    AgentActivityKind.exploreFiles => l10n.agentActivityExploringFiles,
    AgentActivityKind.reviewFile => l10n.agentActivityReviewingFile(
      step.target ?? l10n.agentActivityAppFiles,
    ),
    AgentActivityKind.updateFile => l10n.agentActivityUpdatingFile(
      step.target ?? l10n.agentActivityAppFiles,
    ),
    AgentActivityKind.checkApp => l10n.agentActivityCheckingApp,
    AgentActivityKind.runStep => l10n.agentActivityRunningStep,
    AgentActivityKind.useTool => l10n.agentActivityUsingTool(
      humanize(step.toolName),
    ),
  };
}
