part of 'invitation_bloc.dart';

enum InvitationStatus { initial, loading, loaded, failure, actionSuccess }

class InvitationState extends Equatable {
  final InvitationStatus status;
  final List<Invitation> invitations;
  final String? errorMessage;
  final String? actionMessage;
  final Set<String> processingIds;

  const InvitationState({
    this.status = InvitationStatus.initial,
    this.invitations = const [],
    this.errorMessage,
    this.actionMessage,
    this.processingIds = const {},
  });

  InvitationState copyWith({
    InvitationStatus? status,
    List<Invitation>? invitations,
    String? errorMessage,
    String? actionMessage,
    Set<String>? processingIds,
    bool clearActionMessage = false,
  }) {
    return InvitationState(
      status: status ?? this.status,
      invitations: invitations ?? this.invitations,
      errorMessage: errorMessage ?? this.errorMessage,
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
      processingIds: processingIds ?? this.processingIds,
    );
  }

  @override
  List<Object?> get props => [
        status,
        invitations,
        errorMessage,
        actionMessage,
        processingIds,
      ];
}