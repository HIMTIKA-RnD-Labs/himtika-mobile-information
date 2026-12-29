import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/calendar/domain/entities/event.dart';
import 'package:himtika_mobile_information/features/calendar/domain/entities/invitation.dart';
import 'package:himtika_mobile_information/features/calendar/domain/entities/workspace.dart';
import 'package:himtika_mobile_information/features/calendar/domain/entities/workspace_member.dart';
import 'package:himtika_mobile_information/features/calendar/domain/entities/workspace_with_members.dart';
import 'package:himtika_mobile_information/features/calendar/domain/repositories/calendar_repository.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/accept_invitation_by_id.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/accept_invitation_by_token.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/create_event.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/create_invitation_link.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/create_recurring_event.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/create_workspace.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/decline_invitation.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/delete_event.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/delete_workspace.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/get_events.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/get_my_invitations.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/invite_by_role.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/invite_user_to_workspace.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/search_users.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/update_event.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/update_member_role.dart';
import 'package:himtika_mobile_information/features/calendar/domain/usecases/update_workspace.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/event/event_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/invitation/invitation_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/share_workspace/share_workspace_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/workspace/workspace_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/calendar_screen.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/schedule_detail_screen.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/widgets/modify_event_dialog.dart';

class _FakeCalendarRepo implements CalendarRepository {
  List<WorkspaceWithMembers> workspaces = [];
  List<Event> events = [];
  List<Invitation> invitations = [];
  List<User> users = [];

  bool shouldFailWorkspaces = false;
  bool shouldFailInvitations = false;
  int getEventsCalls = 0;
  final List<String> searchQueries = [];
  int acceptByIdCalls = 0;
  int acceptByTokenCalls = 0;
  Completer<void>? acceptGate;
  final List<(String, String, String)> roleUpdates = [];
  final List<Event> updatedEvents = [];

  @override
  Future<List<WorkspaceWithMembers>> getMyWorkspacesWithMembers() async {
    if (shouldFailWorkspaces) throw Exception('offline');
    return workspaces;
  }

  @override
  Future<List<Event>> getEvents(
    String workspaceId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    getEventsCalls++;
    return events;
  }

  @override
  Future<List<User>> searchUsers(String query) async {
    searchQueries.add(query);
    return users;
  }

  @override
  Future<String> createInvitationLink({
    required String workspaceId,
    required String role,
  }) async {
    return 'tok_12345';
  }

  @override
  Future<void> inviteUserToWorkspace({
    required String workspaceId,
    required String inviteeEmail,
    required String role,
  }) async {}

  @override
  Future<void> inviteByRole({
    required String workspaceId,
    required List<String> targetRoleIds,
    required String roleToGrant,
  }) async {}

  @override
  Future<List<Invitation>> getMyInvitations() async {
    if (shouldFailInvitations) throw Exception('offline');
    return invitations;
  }

  @override
  Future<void> acceptInvitationById(String invitationId) async {
    acceptByIdCalls++;
    if (acceptGate != null) {
      await acceptGate!.future;
    }
  }

  @override
  Future<void> acceptInvitationByToken(String token) async {
    acceptByTokenCalls++;
  }

  @override
  Future<void> declineInvitation(String invitationId) async {}

  @override
  Future<void> updateMemberRole({
    required String workspaceId,
    required String userIdToUpdate,
    required String newRole,
  }) async {
    roleUpdates.add((workspaceId, userIdToUpdate, newRole));
  }

  @override
  Future<void> updateEvent(Event event) async {
    updatedEvents.add(event);
  }

  @override
  Future<void> createWorkspace({
    required String title,
    required String description,
  }) async {}

  @override
  Future<void> updateWorkspace({
    required String workspaceId,
    required String title,
    required String description,
  }) async {}

  @override
  Future<void> deleteWorkspace(String workspaceId) async {}

  @override
  Future<void> createEvent({
    required String workspaceId,
    required String title,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    List<int>? reminderMinutesBefore,
  }) async {}

  @override
  Future<void> deleteEvent(String eventId) async {}

  @override
  Future<void> createRecurringEvent({
    required String workspaceId,
    required String title,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    required List<String> byDay,
    required DateTime untilDate,
    List<int>? reminderMinutesBefore,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ownerUser = User(
    id: 'u-owner',
    authId: 'a-owner',
    fullName: 'Ketua Panitia',
    username: 'ketua',
    email: 'ketua@example.com',
    isEmailVerified: true,
    isFromUnsika: true,
    createdAt: DateTime(2026, 1, 1),
  );

  final memberUser = User(
    id: 'u-member',
    authId: 'a-member',
    fullName: 'Anggota Tim',
    username: 'anggota',
    email: 'anggota@example.com',
    isEmailVerified: true,
    isFromUnsika: true,
    createdAt: DateTime(2026, 1, 2),
  );

  group('WorkspaceBloc null-safety & resilience', () {
    test('sorts safely when lastUpdated is null and keeps Agenda Himtika first',
        () async {
      final repo = _FakeCalendarRepo()
        ..workspaces = [
          WorkspaceWithMembers(
            workspace: const Workspace(
              id: 'w-null',
              title: 'Proker Tanpa Tanggal',
              description: 'Null lastUpdated',
              ownerId: 'u-owner',
              lastUpdated: null,
            ),
            members: const [],
            currentUserRole: 'owner',
          ),
          WorkspaceWithMembers(
            workspace: Workspace(
              id: 'w-recent',
              title: 'Rapat Mingguan',
              description: 'Terbaru',
              ownerId: 'u-owner',
              lastUpdated: DateTime(2026, 5, 10),
            ),
            members: const [],
            currentUserRole: 'owner',
          ),
          const WorkspaceWithMembers(
            workspace: Workspace(
              id: 'w-himtika',
              title: 'Agenda Himtika',
              description: 'Resmi',
              ownerId: 'u-owner',
              lastUpdated: null,
            ),
            members: [],
            currentUserRole: 'viewer',
          ),
        ];

      final connBloc = ConnectivityBloc();
      final bloc = WorkspaceBloc(
        calendarRepository: repo,
        createWorkspace: CreateWorkspace(repo),
        updateWorkspace: UpdateWorkspace(repo),
        deleteWorkspace: DeleteWorkspace(repo),
        updateMemberRole: UpdateMemberRole(repo),
        connectivityBloc: connBloc,
      );

      bloc.add(LoadMyWorkspaces());
      final loaded =
          await bloc.stream.firstWhere((s) => s.status == WorkspaceStatus.loaded);

      expect(
        loaded.workspaces.map((w) => w.workspace.title).toList(),
        ['Agenda Himtika', 'Rapat Mingguan', 'Proker Tanpa Tanggal'],
      );

      // Refresh failure should preserve previously loaded workspaces
      repo.shouldFailWorkspaces = true;
      bloc.add(LoadMyWorkspaces());
      final failed = await bloc.stream
          .firstWhere((s) => s.status == WorkspaceStatus.failure);
      expect(failed.workspaces.length, 3);

      await bloc.close();
      await connBloc.close();
    });
  });

  group('ShareWorkspaceBloc debounce & message accuracy', () {
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') return null;
        return null;
      });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    test('debounces rapid SearchUserChanged into a single query', () async {
      final repo = _FakeCalendarRepo()..users = [memberUser];
      final bloc = ShareWorkspaceBloc(
        inviteUserToWorkspace: InviteUserToWorkspace(repo),
        searchUsers: SearchUsers(repo),
        createInvitationLink: CreateInvitationLink(repo),
        inviteByRole: InviteByRole(repo),
      );

      bloc.add(const SearchUserChanged('a'));
      bloc.add(const SearchUserChanged('an'));
      bloc.add(const SearchUserChanged('ang'));
      bloc.add(const SearchUserChanged('anggota'));

      final loaded = await bloc.stream
          .firstWhere((s) => s.searchStatus == SearchStatus.loaded);
      expect(loaded.searchResults.length, 1);
      expect(repo.searchQueries, ['anggota']);

      await bloc.close();
    });

    test('emits exact shareSuccessMessage without reading clipboard', () async {
      final repo = _FakeCalendarRepo();
      final bloc = ShareWorkspaceBloc(
        inviteUserToWorkspace: InviteUserToWorkspace(repo),
        searchUsers: SearchUsers(repo),
        createInvitationLink: CreateInvitationLink(repo),
        inviteByRole: InviteByRole(repo),
      );

      bloc.add(const CreateAndCopyInvitationLink(
        workspaceId: 'w-1',
        role: 'viewer',
      ));
      final linkState = await bloc.stream
          .firstWhere((s) => s.shareStatus == ShareStatus.success);
      expect(linkState.shareSuccessMessage, 'Link undangan berhasil disalin!');

      bloc.add(const InviteUserSubmitted(
        workspaceId: 'w-1',
        email: 'anggota@example.com',
        role: 'editor',
      ));
      final inviteState = await bloc.stream
          .firstWhere((s) => s.shareStatus == ShareStatus.success);
      expect(inviteState.shareSuccessMessage, 'Undangan berhasil dikirim!');

      await bloc.close();
    });
  });

  group('InvitationBloc completer, double-tap guard, and token guard', () {
    test('completes RefreshIndicator completer & blocks double-tap', () async {
      final gate = Completer<void>();
      final repo = _FakeCalendarRepo()
        ..acceptGate = gate
        ..invitations = [
          Invitation(
            id: 'inv-1',
            workspaceId: 'w-1',
            workspaceTitle: 'Proker IT',
            inviterName: 'Ketua',
            roleToGrant: 'editor',
            createdAt: DateTime.utc(2026, 5, 1, 10, 0),
          ),
        ];

      final connBloc = ConnectivityBloc();
      final bloc = InvitationBloc(
        getMyInvitations: GetMyInvitations(repo),
        acceptInvitationById: AcceptInvitationById(repo),
        acceptInvitationByToken: AcceptInvitationByToken(repo),
        declineInvitation: DeclineInvitation(repo),
        connectivityBloc: connBloc,
      );

      final refreshCompleter = Completer<void>();
      bloc.add(LoadMyInvitations(completer: refreshCompleter));
      await refreshCompleter.future;
      expect(bloc.state.invitations.length, 1);

      // Fire two rapid accepts while the first is still in-flight
      bloc.add(const AcceptInvitationByIdPressed('inv-1'));
      await bloc.stream.firstWhere((s) => s.processingIds.contains('inv-1'));
      bloc.add(const AcceptInvitationByIdPressed('inv-1'));
      gate.complete();

      await bloc.stream
          .firstWhere((s) => s.status == InvitationStatus.actionSuccess);
      expect(repo.acceptByIdCalls, 1);

      // Empty token should fail immediately without hitting repository
      bloc.add(const AcceptInvitationByTokenPressed('   '));
      final failed = await bloc.stream
          .firstWhere((s) => s.status == InvitationStatus.failure);
      expect(failed.errorMessage, 'Link undangan tidak valid.');
      expect(repo.acceptByTokenCalls, 0);

      await bloc.close();
      await connBloc.close();
    });
  });

  group('HiAgenda widget fixes', () {
    late _FakeCalendarRepo repo;
    late ConnectivityBloc connBloc;

    setUp(() async {
      await sl.reset();
      repo = _FakeCalendarRepo();
      connBloc = ConnectivityBloc();
      connBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));

      sl.registerFactory(() => WorkspaceBloc(
            calendarRepository: repo,
            createWorkspace: CreateWorkspace(repo),
            updateWorkspace: UpdateWorkspace(repo),
            deleteWorkspace: DeleteWorkspace(repo),
            updateMemberRole: UpdateMemberRole(repo),
            connectivityBloc: connBloc,
          ));
      sl.registerFactory(() => EventBloc(
            getEvents: GetEvents(repo),
            createEvent: CreateEvent(repo),
            updateEvent: UpdateEvent(repo),
            deleteEvent: DeleteEvent(repo),
            createRecurringEvent: CreateRecurringEvent(repo),
          ));
    });

    tearDown(() async {
      await connBloc.close();
      await sl.reset();
    });

    testWidgets('CalendarScreen back button pops instead of pushing HomePage',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CalendarScreen()),
                  ),
                  child: const Text('Open Calendar'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Calendar'));
      await tester.pumpAndSettle();
      expect(find.text('Plan Your Days, Own Your Time'), findsOneWidget);

      await tester.tap(find.byType(IconButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Open Calendar'), findsOneWidget);
    });

    testWidgets(
        'ScheduleDetailScreen loads events once and WorkspaceInfoDialog changes role without ProviderNotFoundException',
        (tester) async {
      final workspaceWithMembers = WorkspaceWithMembers(
        workspace: Workspace(
          id: 'w-1',
          title: 'Proker IT',
          description: 'Koordinasi divisi',
          ownerId: ownerUser.id,
          lastUpdated: DateTime(2026, 5, 1),
        ),
        members: [
          WorkspaceMember(user: ownerUser, role: 'owner'),
          WorkspaceMember(user: memberUser, role: 'viewer'),
        ],
        currentUserRole: 'owner',
      );
      repo.workspaces = [workspaceWithMembers];

      final workspaceBloc = sl<WorkspaceBloc>()..add(LoadMyWorkspaces());
      addTearDown(workspaceBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: workspaceBloc,
            child: ScheduleDetailScreen(
              workspaceWithMembers: workspaceWithMembers,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial open should fetch events ONCE (no duplicate initState call)
      expect(repo.getEventsCalls, 1);

      // Open Info Workspace dialog & change member role from Viewer -> Editor
      await tester.tap(find.text('Informasi'));
      await tester.pumpAndSettle();
      expect(find.text('Info Workspace'), findsOneWidget);

      await tester.ensureVisible(find.text('Viewer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Viewer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editor').last);
      await tester.pumpAndSettle();

      expect(repo.roleUpdates, [('w-1', memberUser.id, 'editor')]);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'ModifyEventDialog validates empty title and applies Seharian on update',
        (tester) async {
      final eventBloc = sl<EventBloc>();
      addTearDown(eventBloc.close);

      final existing = Event(
        id: 'ev-1',
        workspaceId: 'w-1',
        createdBy: ownerUser.id,
        title: 'Rapat Awal',
        description: 'Agenda',
        startTime: DateTime(2026, 5, 10, 9, 0).toUtc(),
        endTime: DateTime(2026, 5, 10, 10, 0).toUtc(),
        createdAt: DateTime.utc(2026, 5, 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: eventBloc,
            child: Scaffold(
              body: ModifyEventDialog(
                selectedDate: DateTime(2026, 5, 10),
                workspaceId: 'w-1',
                eventToEdit: existing,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Clear title -> should show inline validation error and NOT submit
      await tester.enterText(find.byType(TextField).first, '   ');
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(find.text('Judul event tidak boleh kosong.'), findsOneWidget);
      expect(repo.updatedEvents, isEmpty);

      // Restore title, toggle Seharian, and submit update
      await tester.enterText(find.byType(TextField).first, 'Rapat Seharian');
      await tester.tap(find.text('Seharian'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();

      expect(repo.updatedEvents.length, 1);
      final saved = repo.updatedEvents.first;
      expect(saved.title, 'Rapat Seharian');
      expect(saved.startTime.toLocal().hour, 0);
      expect(saved.startTime.toLocal().minute, 0);
      expect(saved.endTime.toLocal().hour, 23);
      expect(saved.endTime.toLocal().minute, 59);
    });
  });
}
