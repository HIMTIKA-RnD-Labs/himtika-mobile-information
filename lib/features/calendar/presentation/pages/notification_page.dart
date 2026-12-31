import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import '../bloc/invitation/invitation_bloc.dart';
import '../../domain/entities/invitation.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    InvitationBloc? existingBloc;
    try {
      existingBloc = context.read<InvitationBloc>();
    } catch (_) {
      existingBloc = null;
    }

    if (existingBloc != null) {
      return const _NotificationPageView();
    }

    return BlocProvider(
      create: (_) => sl<InvitationBloc>()..add(const LoadMyInvitations()),
      child: const _NotificationPageView(),
    );
  }
}

class _NotificationPageView extends StatelessWidget {
  const _NotificationPageView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Notifikasi'),
        backgroundColor: const Color(0xFF0175C8),
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<InvitationBloc, InvitationState>(
        listenWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.actionMessage != curr.actionMessage ||
            prev.errorMessage != curr.errorMessage,
        listener: (context, state) {
          if (state.status == InvitationStatus.actionSuccess &&
              state.actionMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.actionMessage!),
                  backgroundColor: Colors.green,
                ),
              );
          } else if (state.status == InvitationStatus.failure &&
              state.invitations.isNotEmpty &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red,
                ),
              );
          }
        },
        builder: (context, state) {
          if (state.status == InvitationStatus.loading &&
              state.invitations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == InvitationStatus.failure &&
              state.invitations.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat notifikasi: ${state.errorMessage ?? "Terjadi kesalahan"}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context
                          .read<InvitationBloc>()
                          .add(const LoadMyInvitations()),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              final completer = Completer<void>();
              context
                  .read<InvitationBloc>()
                  .add(LoadMyInvitations(completer: completer));
              return completer.future;
            },
            child: state.invitations.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16.0),
                            height: constraints.maxHeight,
                            child: const Center(
                              child: Text(
                                'Tidak ada notifikasi baru.',
                                style:
                                    TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16.0),
                    itemCount: state.invitations.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final invitation = state.invitations[index];
                      final isProcessing =
                          state.processingIds.contains(invitation.id);
                      return _InvitationCard(
                        invitation: invitation,
                        isProcessing: isProcessing,
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  final Invitation invitation;
  final bool isProcessing;
  const _InvitationCard({
    required this.invitation,
    required this.isProcessing,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        DateFormat('d MMM yyyy, HH:mm').format(invitation.createdAt.toLocal());

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDBF6BF), Color(0xFFDBF6BF)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SvgPicture.asset(
                    "src/features/home/icons/hiagenda.svg",
                    width: 24,
                    height: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Undangan Workspace',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Dari: ${invitation.inviterName}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        formattedDate,
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text.rich(
              TextSpan(
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                children: [
                  const TextSpan(
                      text: 'Anda diundang untuk bergabung ke workspace '),
                  TextSpan(
                    text: '"${invitation.workspaceTitle}"',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(text: ' sebagai '),
                  TextSpan(
                    text: invitation.roleToGrant,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(text: '.'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: isProcessing
                      ? null
                      : () {
                          context
                              .read<InvitationBloc>()
                              .add(DeclineInvitationPressed(invitation.id));
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  child: const Text('Tolak'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: isProcessing
                      ? null
                      : () {
                          context
                              .read<InvitationBloc>()
                              .add(AcceptInvitationByIdPressed(invitation.id));
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: isProcessing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Terima'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
