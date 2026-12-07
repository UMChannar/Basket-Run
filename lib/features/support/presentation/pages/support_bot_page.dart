import 'package:basket_run/core/di/injection.dart';
import 'package:basket_run/core/router/routes.dart';
import 'package:basket_run/core/theme/app_spacing.dart';
import 'package:basket_run/core/utils/l10n_extension.dart';
import 'package:basket_run/core/widgets/error_view.dart';
import 'package:basket_run/core/widgets/loading_view.dart';
import 'package:basket_run/features/support/domain/entities/support_message.dart';
import 'package:basket_run/features/support/presentation/bloc/support_chat_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SupportBotPage extends StatelessWidget {
  const SupportBotPage({this.initialTopic, super.key});

  final String? initialTopic;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SupportChatBloc>(
      create: (_) =>
          sl<SupportChatBloc>()
            ..add(SupportChatStarted(initialTopic: initialTopic)),
      child: const _SupportBotView(),
    );
  }
}

class _SupportBotView extends StatefulWidget {
  const _SupportBotView();

  @override
  State<_SupportBotView> createState() => _SupportBotViewState();
}

class _SupportBotViewState extends State<_SupportBotView> {
  final _inputCtrl = TextEditingController();

  static const _quickReplies = [
    'Where is my order?',
    'Change delivery slot',
    'Report missing item',
    'Substitution help',
    'Speak to human',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _inputCtrl.clear();
    context.read<SupportChatBloc>().add(SupportPromptSubmitted(trimmed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('🤖 '),
            Flexible(
              child: Text(l10n.supportBotName, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<SupportChatBloc, SupportChatState>(
                builder: (context, state) {
                  if (state.status == SupportChatStatus.initial ||
                      state.status == SupportChatStatus.loading) {
                    return const LoadingView(itemCount: 3);
                  }
                  if (state.status == SupportChatStatus.failure) {
                    return ErrorView(
                      message: state.failure?.message ?? l10n.errorGeneric,
                      onRetry: () => context.read<SupportChatBloc>().add(
                        const SupportChatStarted(),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.messages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) =>
                        _MessageBubble(message: state.messages[index]),
                  );
                },
              ),
            ),
            // Quick Reply Chips + Composer
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outline)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final reply in _quickReplies) ...[
                          ActionChip(
                            label: Text(reply),
                            onPressed: () => _send(reply),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: l10n.supportInputHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      IconButton.filled(
                        onPressed: () => _send(_inputCtrl.text),
                        tooltip: 'Send',
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isUser = message.sender == SupportSender.user;

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(AppRadius.lg),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: Text(
              message.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Text('🤖', style: TextStyle(fontSize: 16)),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(message.text, style: theme.textTheme.bodyMedium),
                ),
              ),
              if (message.cardType != SupportCardType.none) ...[
                const SizedBox(height: AppSpacing.xs),
                _InlineActionCard(message: message),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InlineActionCard extends StatelessWidget {
  const _InlineActionCard({required this.message});

  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message.cardPayload ?? '',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.primary,
              ),
            ),
            if (message.cardType == SupportCardType.orderStatus) ...[
              const SizedBox(height: AppSpacing.xs),
              FilledButton.tonal(
                onPressed: () => context.go(AppRoutes.orders),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(38),
                ),
                child: const Text('Open Live Tracker'),
              ),
            ] else if (message.cardType == SupportCardType.rescheduleSlot) ...[
              const SizedBox(height: AppSpacing.xs),
              FilledButton(
                onPressed: () => context.push(AppRoutes.slotPicker),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(38),
                ),
                child: const Text('Pick New Delivery Slot'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
