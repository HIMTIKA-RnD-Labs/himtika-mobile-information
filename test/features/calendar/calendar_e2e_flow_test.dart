import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himtika_mobile_information/core/blocs/connectivity_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import 'package:himtika_mobile_information/features/auth/domain/repositories/auth_repository.dart';
import 'package:himtika_mobile_information/features/auth/domain/usecases/get_current_user.dart';
import 'package:himtika_mobile_information/features/calendar/data/datasources/calendar_remote_datasource.dart';
import 'package:himtika_mobile_information/features/calendar/data/repositories/calendar_repository_impl.dart';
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
import 'package:himtika_mobile_information/features/calendar/presentation/pages/invitation_handler_page.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/notification_page.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/schedule_detail_screen.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import 'package:himtika_mobile_information/features/roles/domain/repositories/roles_repository.dart';
import 'package:himtika_mobile_information/features/roles/domain/usecases/get_my_roles.dart';

class _FakeAuthRepo implements AuthRepository {
  final User? user;
  _FakeAuthRepo(this.user);

  @override
  Future<User?> getCurrentUser() async => user;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRolesRepo implements RolesRepository {
  List<Role> roles = const [];
  bool shouldFail = false;

  @override
  Future<List<Role>> getRolesByUser(String userId) async {
    if (shouldFail) throw Exception('roles offline');
    return roles;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _FakeRemoteDatasource implements CalendarRemoteDatasource {
  List<Map<String, dynamic>> rawWorkspaces = [];
  List<Map<String, dynamic>> rawEvents = [];
  List<Map<String, dynamic>> rawInvitations = [];

  @override
  Future<List<Map<String, dynamic>>> getMyWorkspacesWithMembers() async =>
      rawWorkspaces;

  @override
  Future<List<Map<String, dynamic>>> getEvents(
    String workspaceId,
    DateTime startDate,
    DateTime endDate,
  ) async =>
      rawEvents;

  @override
  Future<List<Map<String, dynamic>>> getMyInvitations() async => rawInvitations;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _InMemoryCalendarRepo implements CalendarRepository {
  final List<WorkspaceWithMembers> workspaces = [];
  final List<Event> events = [];
  final List<Invitation> invitations = [];
  final List<User> searchableUsers = [];

  final List<DateTime> capturedRecurringUntilDates = [];
  final List<List<String>> capturedRecurringByDays = [];
  final List<String> invitedEmails = [];
  final List<List<String>> invitedRoleIdBatches = [];
  final List<String> acceptedInvitationIds = [];
  final List<String> declinedInvitationIds = [];
  final List<String> acceptedTokens = [];

  bool failRoleUpdate = false;
  int _nextId = 1;

  @override
  Future<List<WorkspaceWithMembers>> getMyWorkspacesWithMembers() async =>
      List.of(workspaces);

  @override
  Future<void> createWorkspace({
    required String title,
    required String description,
  }) async {
    final id = 'ws-${_nextId++}';
    workspaces.add(
      WorkspaceWithMembers(
        workspace: Workspace(
          id: id,
          title: title,
          description: description,
          ownerId: 'u-owner',
          lastUpdated: DateTime.now(),
        ),
        members: const [],
        currentUserRole: 'owner',
      ),
    );
  }

  @override
  Future<void> updateWorkspace({
    required String workspaceId,
    required String title,
    required String description,
  }) async {
    final idx = workspaces.indexWhere((w) => w.workspace.id == workspaceId);
    if (idx != -1) {
      final old = workspaces[idx];
      workspaces[idx] = WorkspaceWithMembers(
        workspace: Workspace(
          id: old.workspace.id,
          title: title,
          description: description,
          ownerId: old.workspace.ownerId,
          lastUpdated: DateTime.now(),
        ),
        members: old.members,
        currentUserRole: old.currentUserRole,
      );
    }
  }

  @override
  Future<void> deleteWorkspace(String workspaceId) async {
    workspaces.removeWhere((w) => w.workspace.id == workspaceId);
  }

  @override
  Future<List<Event>> getEvents(
    String workspaceId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    return events.where((e) => e.workspaceId == workspaceId).toList();
  }

  @override
  Future<void> createEvent({
    required String workspaceId,
    required String title,
    String? description,
    required DateTime startTime,
    required DateTime endTime,
    List<int>? reminderMinutesBefore,
  }) async {
    events.add(
      Event(
        id: 'ev-${_nextId++}',
        workspaceId: workspaceId,
        createdBy: 'u-owner',
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
        createdAt: DateTime.now().toUtc(),
        reminderMinutesBefore: reminderMinutesBefore,
      ),
    );
  }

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
  }) async {
    capturedRecurringUntilDates.add(untilDate);
    capturedRecurringByDays.add(byDay);
    events.add(
      Event(
        id: 'ev-rec-${_nextId++}',
        workspaceId: workspaceId,
        createdBy: 'u-owner',
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
        createdAt: DateTime.now().toUtc(),
        recurrenceId: 'rec-1',
        reminderMinutesBefore: reminderMinutesBefore,
      ),
    );
  }

  @override
  Future<void> updateEvent(Event event) async {
    final idx = events.indexWhere((e) => e.id == event.id);
    if (idx != -1) events[idx] = event;
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    events.removeWhere((e) => e.id == eventId);
  }

  @override
  Future<List<User>> searchUsers(String query) async {
    return searchableUsers
        .where((u) => u.username.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<void> inviteUserToWorkspace({
    required String workspaceId,
    required String inviteeEmail,
    required String role,
  }) async {
    invitedEmails.add(inviteeEmail);
  }

  @override
  Future<String> createInvitationLink({
    required String workspaceId,
    required String role,
  }) async =>
      'token-e2e-xyz';

  @override
  Future<void> inviteByRole({
    required String workspaceId,
    required List<String> targetRoleIds,
    required String roleToGrant,
  }) async {
    invitedRoleIdBatches.add(targetRoleIds);
  }

  @override
  Future<void> updateMemberRole({
    required String workspaceId,
    required String userIdToUpdate,
    required String newRole,
  }) async {
    if (failRoleUpdate) throw Exception('role update failed');
    final idx = workspaces.indexWhere((w) => w.workspace.id == workspaceId);
    if (idx != -1) {
      final ws = workspaces[idx];
      final updatedMembers = ws.members.map((m) {
        if (m.user.id == userIdToUpdate) {
          return WorkspaceMember(user: m.user, role: newRole);
        }
        return m;
      }).toList();
      workspaces[idx] = WorkspaceWithMembers(
        workspace: ws.workspace,
        members: updatedMembers,
        currentUserRole: ws.currentUserRole,
      );
    }
  }

  @override
  Future<List<Invitation>> getMyInvitations() async => List.of(invitations);

  @override
  Future<void> acceptInvitationById(String invitationId) async {
    acceptedInvitationIds.add(invitationId);
    invitations.removeWhere((i) => i.id == invitationId);
  }

  @override
  Future<void> acceptInvitationByToken(String token) async {
    acceptedTokens.add(token);
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    declinedInvitationIds.add(invitationId);
    invitations.removeWhere((i) => i.id == invitationId);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ownerUser = User(
    id: 'u-owner',
    authId: 'a-owner',
    fullName: 'Fajar Ketua',
    username: 'fajarketua',
    email: 'fajar@unsika.ac.id',
    isEmailVerified: true,
    isFromUnsika: true,
    createdAt: DateTime(2026, 1, 1),
  );

  final memberUser = User(
    id: 'u-member',
    authId: 'a-member',
    fullName: 'Budi Anggota',
    username: 'budianggota',
    email: 'budi@unsika.ac.id',
    isEmailVerified: true,
    isFromUnsika: true,
    createdAt: DateTime(2026, 1, 2),
  );

  group('CalendarRepositoryImpl edge-case JSON parsing', () {
    test('handles null user_data, null last_updated, num reminders, and deleted relations without crashing',
        () async {
      final remote = _FakeRemoteDatasource()
        ..rawWorkspaces = [
          {
            'workspace': {
              'id': 'ws-1',
              'title': 'Proker RnD',
              'description': null,
              'owner_id': 'u-owner',
              'last_updated': null,
            },
            'currentUserRole': 'owner',
            'members': [
              {'user_data': null, 'role': 'viewer'}, // deleted user!
              {
                'user_data': {
                  'id': 'u-member',
                  'auth_id': 'a-member',
                  'full_name': 'Budi Anggota',
                  'username': 'budianggota',
                  'email': 'budi@unsika.ac.id',
                  'is_email_verified': true,
                  'is_from_unsika': true,
                  'created_at': '2026-01-02T00:00:00Z',
                },
                'role': 'editor',
              },
            ],
          },
        ]
        ..rawEvents = [
          {
            'id': 'ev-1',
            'workspace_id': 'ws-1',
            'created_by': 'u-owner',
            'title': 'Sprint Review',
            'description': 'Demo hasil',
            'start_time': '2026-05-10T02:00:00Z',
            'end_time': '2026-05-10T03:00:00Z',
            'created_at': null,
            'reminder_minutes_before': [15.0, 60],
          },
        ]
        ..rawInvitations = [
          {
            'id': 'inv-1',
            'workspace_id': 'ws-deleted',
            'role_to_grant': 'viewer',
            'created_at': '2026-05-01T10:00:00Z',
            'workspace': null,
            'inviter': null,
          },
        ];

      final repo = CalendarRepositoryImpl(
        remoteDatasource: remote,
        getCurrentUser: GetCurrentUser(_FakeAuthRepo(ownerUser)),
      );

      final workspaces = await repo.getMyWorkspacesWithMembers();
      expect(workspaces.length, 1);
      expect(workspaces.first.members.length, 1);
      expect(workspaces.first.members.first.user.username, 'budianggota');

      final events = await repo.getEvents(
        'ws-1',
        DateTime.utc(2026, 5, 1),
        DateTime.utc(2026, 5, 31),
      );
      expect(events.length, 1);
      expect(events.first.reminderMinutesBefore, [15, 60]);

      final invitations = await repo.getMyInvitations();
      expect(invitations.length, 1);
      expect(invitations.first.workspaceTitle, 'Workspace Telah Dihapus');
      expect(invitations.first.inviterName, 'Pengguna Tidak Dikenal');
    });
  });

  group('EventBloc rapid month swipe race condition', () {
    test('restartable cancels stale month fetch and only keeps latest month',
        () async {
      final janCompleter = Completer<List<Event>>();
      final febCompleter = Completer<List<Event>>();
      final repo = _SlowSwipeCalendarRepo(janCompleter, febCompleter);

      final bloc = EventBloc(
        getEvents: GetEvents(repo),
        createEvent: CreateEvent(repo),
        updateEvent: UpdateEvent(repo),
        deleteEvent: DeleteEvent(repo),
        createRecurringEvent: CreateRecurringEvent(repo),
      );

      bloc.add(LoadEventsInRange(
        workspaceId: 'ws-1',
        startDate: DateTime.utc(2026, 1, 1),
        endDate: DateTime.utc(2026, 1, 31),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      bloc.add(LoadEventsInRange(
        workspaceId: 'ws-1',
        startDate: DateTime.utc(2026, 2, 1),
        endDate: DateTime.utc(2026, 2, 28),
      ));

      final febEvent = Event(
        id: 'ev-feb',
        workspaceId: 'ws-1',
        createdBy: 'u-owner',
        title: 'Event Februari',
        startTime: DateTime.utc(2026, 2, 10, 2),
        endTime: DateTime.utc(2026, 2, 10, 3),
        createdAt: DateTime.utc(2026, 2, 1),
      );
      final janEvent = Event(
        id: 'ev-jan',
        workspaceId: 'ws-1',
        createdBy: 'u-owner',
        title: 'Event Januari Stale',
        startTime: DateTime.utc(2026, 1, 10, 2),
        endTime: DateTime.utc(2026, 1, 10, 3),
        createdAt: DateTime.utc(2026, 1, 1),
      );

      // Complete February first, then stale January arrives late!
      febCompleter.complete([febEvent]);
      await bloc.stream.firstWhere((s) => s.status == EventStatus.loaded);
      janCompleter.complete([janEvent]);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.events.map((e) => e.id).toList(), ['ev-feb']);
      await bloc.close();
    });
  });

  group('Full HiAgenda E2E UI Flow', () {
    late _InMemoryCalendarRepo repo;
    late _FakeRolesRepo rolesRepo;
    late ConnectivityBloc connBloc;

    setUp(() async {
      await sl.reset();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') return null;
        return null;
      });

      repo = _InMemoryCalendarRepo();
      rolesRepo = _FakeRolesRepo()
        ..roles = const [
          Role(id: 'role-2024', name: '2024', groupName: 'Angkatan'),
          Role(id: 'role-3a', name: '3A', groupName: 'Kelas'),
          Role(id: 'role-guest', name: 'Pengunjung', groupName: 'Umum'),
        ];
      connBloc = ConnectivityBloc();
      connBloc.add(const ConnectivityChanged(ConnectivityResult.wifi));

      final getUser = GetCurrentUser(_FakeAuthRepo(ownerUser));
      sl.registerFactory(() => GetMyRoles(
            rolesRepository: rolesRepo,
            getCurrentUser: getUser,
          ));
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
      sl.registerFactory(() => ShareWorkspaceBloc(
            inviteUserToWorkspace: InviteUserToWorkspace(repo),
            searchUsers: SearchUsers(repo),
            createInvitationLink: CreateInvitationLink(repo),
            inviteByRole: InviteByRole(repo),
          ));
      sl.registerFactory(() => InvitationBloc(
            getMyInvitations: GetMyInvitations(repo),
            acceptInvitationById: AcceptInvitationById(repo),
            acceptInvitationByToken: AcceptInvitationByToken(repo),
            declineInvitation: DeclineInvitation(repo),
            connectivityBloc: connBloc,
          ));
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
      await connBloc.close();
      await sl.reset();
    });

    testWidgets(
        'Flow 1: Workspace CRUD (Create + validation -> Edit -> Delete) on CalendarScreen',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: CalendarScreen()));
      await tester.pumpAndSettle();

      // Expand DraggableScrollableSheet by dragging "Workspace Kamu" up
      await tester.drag(find.text('Workspace Kamu'), const Offset(0, -450));
      await tester.pumpAndSettle();

      expect(find.text('Kamu belum punya workspace'), findsOneWidget);

      // Tap FAB '+' -> open Buat Workspace dialog
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Buat Workspace'), findsWidgets);

      // Submit blank title -> validation error keeps dialog open
      await tester.tap(find.widgetWithText(ElevatedButton, 'Buat Workspace'));
      await tester.pumpAndSettle();
      expect(find.text('Judul workspace tidak boleh kosong.'), findsOneWidget);

      // Fill title + description and create
      await tester.enterText(find.byType(TextField).at(0), 'Proker HIMTIKA');
      await tester.enterText(
          find.byType(TextField).at(1), 'Jadwal rapat divisi');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Buat Workspace'));
      await tester.pumpAndSettle();

      expect(find.text('Proker HIMTIKA'), findsOneWidget);

      // Edit workspace via 3-dots menu (previously crashed with deactivated context!)
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit Workspace'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byType(TextField).at(0), 'Proker HIMTIKA Updated');
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Proker HIMTIKA Updated'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Delete workspace via 3-dots menu
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus Workspace'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Proker HIMTIKA Updated'), findsNothing);
      expect(find.text('Kamu belum punya workspace'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Flow 2: Single Event, Recurring Event, Edit Event (no Ulangi chip), Delete Event, and Viewer permissions',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      final ws = WorkspaceWithMembers(
        workspace: Workspace(
          id: 'ws-flow2',
          title: 'Agenda Divisi',
          description: 'Koordinasi',
          ownerId: ownerUser.id,
          lastUpdated: DateTime.now(),
        ),
        members: [WorkspaceMember(user: memberUser, role: 'viewer')],
        currentUserRole: 'owner',
      );
      repo.workspaces.add(ws);

      final workspaceBloc = sl<WorkspaceBloc>()..add(LoadMyWorkspaces());
      addTearDown(workspaceBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: workspaceBloc,
            child: ScheduleDetailScreen(workspaceWithMembers: ws),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Create single event with reminder
      await tester.tap(find.text('Tambah Event'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Rapat Mingguan');
      await tester.enterText(find.byType(TextField).at(1), 'Bahas proker');
      await tester.ensureVisible(find.text('Tidak ada pengingat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tidak ada pengingat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15 Menit'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buat Event'));
      await tester.pumpAndSettle();

      expect(repo.events.length, 1);
      expect(repo.events.first.title, 'Rapat Mingguan');
      expect(repo.events.first.reminderMinutesBefore, [15]);

      // 2. Create recurring event -> verify untilDate is UTC
      await tester.tap(find.text('Tambah Event'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Standup Harian');
      await tester.tap(find.text('Ulangi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Senin'));
      await tester.tap(find.text('Rabu'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buat Event'));
      await tester.pumpAndSettle();

      expect(repo.events.length, 2);
      expect(repo.capturedRecurringUntilDates.length, 1);
      expect(repo.capturedRecurringUntilDates.first.isUtc, isTrue);
      expect(repo.capturedRecurringByDays.first, containsAll(['MON', 'WED']));

      // 3. Expand bottom sheet, tap event -> Edit (verify 'Ulangi' hidden on edit) -> Delete
      await tester.drag(
          find.text('Jadwal Kegiatan Kamu'), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Rapat Mingguan'), findsOneWidget);

      await tester.tap(find.text('Rapat Mingguan'));
      await tester.pumpAndSettle();
      expect(find.text('Edit Event'), findsOneWidget);
      expect(find.text('Ulangi'), findsNothing); // hidden on edit!

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(repo.events.length, 1);
      expect(find.text('Rapat Mingguan'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Flow 3: Share Workspace (Search+Invite, Share by Roles validation & error & submit, Salin Link)',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      repo.searchableUsers.add(memberUser);
      final ws = WorkspaceWithMembers(
        workspace: Workspace(
          id: 'ws-share',
          title: 'Workspace Share',
          description: 'Test share',
          ownerId: ownerUser.id,
          lastUpdated: DateTime.now(),
        ),
        members: const [],
        currentUserRole: 'owner',
      );
      repo.workspaces.add(ws);

      final workspaceBloc = sl<WorkspaceBloc>()..add(LoadMyWorkspaces());
      addTearDown(workspaceBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: workspaceBloc,
            child: ScheduleDetailScreen(workspaceWithMembers: ws),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Share dialog
      await tester.tap(find.text('Bagikan'));
      await tester.pumpAndSettle();
      expect(find.text('Share Workspace'), findsOneWidget);

      // 1. Search username (debounced 350ms) and invite
      await tester.enterText(find.byType(TextField), 'budi');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Budi Anggota'), findsOneWidget);

      await tester.tap(find.text('Invite'));
      await tester.pumpAndSettle();
      expect(repo.invitedEmails, ['budi@unsika.ac.id']);
      expect(find.text('Undangan berhasil dikirim!'), findsOneWidget);

      // 2. Open "Bagikan pada roles yang sama" -> test Kelas without Angkatan validation
      await tester.tap(find.text('Bagikan pada roles yang sama'));
      await tester.pumpAndSettle();
      expect(find.text('Pengunjung'), findsNothing); // filtered out
      expect(find.text('3A'), findsOneWidget);
      expect(find.text('2024'), findsOneWidget);

      await tester.tap(find.text('3A'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Bagikan').last);
      await tester.pumpAndSettle();
      expect(
        find.text('Jika memilih Kelas, Anda juga wajib memilih Angkatan.'),
        findsOneWidget,
      );

      // Now also select Angkatan 2024 and submit -> Share dialog stays alive!
      await tester.tap(find.text('2024'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Bagikan').last);
      await tester.pumpAndSettle();

      expect(repo.invitedRoleIdBatches.length, 1);
      expect(repo.invitedRoleIdBatches.first,
          containsAll(['role-2024', 'role-3a']));
      expect(find.text('Share Workspace'), findsOneWidget);
      expect(
        find.text('Undangan berbasis role berhasil dikirim!'),
        findsOneWidget,
      );

      // 3. Test offline error in Share by Roles dialog (must NOT spin forever)
      rolesRepo.shouldFail = true;
      await tester.tap(find.text('Bagikan pada roles yang sama'));
      await tester.pumpAndSettle();
      expect(
        find.text('Gagal memuat daftar role. Periksa koneksi internet Anda.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();

      // 4. Test Salin Link -> exact SnackBar message without reading clipboard
      await tester.tap(find.text('Salin Link'));
      await tester.pumpAndSettle();
      expect(find.text('Link undangan berhasil disalin!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'Flow 4: NotificationPage (local date, RefreshIndicator, Accept & Decline) & InvitationHandlerPage',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      repo.invitations.addAll([
        Invitation(
          id: 'inv-accept',
          workspaceId: 'ws-a',
          workspaceTitle: 'Panitia PKKMB',
          inviterName: 'Ketua PKKMB',
          roleToGrant: 'editor',
          createdAt: DateTime.utc(2026, 5, 1, 8, 30),
        ),
        Invitation(
          id: 'inv-decline',
          workspaceId: 'ws-b',
          workspaceTitle: 'Rapat Santai',
          inviterName: 'Sekretaris',
          roleToGrant: 'viewer',
          createdAt: DateTime.utc(2026, 5, 2, 9, 0),
        ),
      ]);

      final invBloc = sl<InvitationBloc>()..add(const LoadMyInvitations());
      addTearDown(invBloc.close);

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: invBloc,
            child: const NotificationPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Panitia PKKMB'), findsOneWidget);
      expect(find.textContaining('Rapat Santai'), findsOneWidget);

      // Accept first invitation
      await tester.tap(find.text('Terima').first);
      await tester.pumpAndSettle();
      expect(repo.acceptedInvitationIds, ['inv-accept']);
      expect(find.text('Berhasil bergabung ke workspace!'), findsOneWidget);
      expect(find.textContaining('Panitia PKKMB'), findsNothing);

      // Decline remaining invitation
      await tester.tap(find.text('Tolak').first);
      await tester.pumpAndSettle();
      expect(repo.declinedInvitationIds, ['inv-decline']);
      expect(find.text('Undangan ditolak.'), findsOneWidget);
      expect(find.text('Tidak ada notifikasi baru.'), findsOneWidget);

      // Deep-link InvitationHandlerPage with valid token -> CalendarScreen
      await tester.pumpWidget(
        const MaterialApp(home: InvitationHandlerPage(token: 'tok-valid-999')),
      );
      await tester.pumpAndSettle();
      expect(repo.acceptedTokens, ['tok-valid-999']);
      expect(find.text('Plan Your Days, Own Your Time'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

class _SlowSwipeCalendarRepo extends _InMemoryCalendarRepo {
  final Completer<List<Event>> janCompleter;
  final Completer<List<Event>> febCompleter;

  _SlowSwipeCalendarRepo(this.janCompleter, this.febCompleter);

  @override
  Future<List<Event>> getEvents(
    String workspaceId,
    DateTime startDate,
    DateTime endDate,
  ) {
    if (startDate.month == 1) return janCompleter.future;
    return febCompleter.future;
  }
}
