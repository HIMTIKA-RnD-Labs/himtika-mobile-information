import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/event.dart';
import '../../domain/entities/workspace_with_members.dart';
import '../bloc/event/event_bloc.dart';
import '../bloc/share_workspace/share_workspace_bloc.dart';
import '../bloc/workspace/workspace_bloc.dart';
import '../widgets/modify_event_dialog.dart';
import '../widgets/share_workspace_dialog.dart';
import '../widgets/workspace_info_dialog.dart';

// ===========================================================================
// HALAMAN 2: DETAIL JADWAL & KALENDER
// ===========================================================================

/// Returns the full-month UTC range corresponding to the local month boundaries.
({DateTime start, DateTime end}) _getMonthUtcRange(DateTime month) {
  final startLocal = DateTime(month.year, month.month, 1);
  final endLocal = DateTime(month.year, month.month + 1, 0, 23, 59, 59, 999);
  return (start: startLocal.toUtc(), end: endLocal.toUtc());
}

/// Normalizes an event timestamp to a UTC calendar day key using the user's local date.
DateTime _toLocalCalendarDayKey(DateTime eventDateTime) {
  final local = eventDateTime.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}

class ScheduleDetailScreen extends StatelessWidget {
  final WorkspaceWithMembers workspaceWithMembers;

  const ScheduleDetailScreen({
    super.key,
    required this.workspaceWithMembers,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final range = _getMonthUtcRange(DateTime.now());

        return sl<EventBloc>()
          ..add(LoadEventsInRange(
            workspaceId: workspaceWithMembers.workspace.id,
            startDate: range.start,
            endDate: range.end,
          ));
      },
      child: _ScheduleDetailView(
        workspaceWithMembers: workspaceWithMembers,
      ),
    );
  }
}

class _ScheduleDetailView extends StatefulWidget {
  final WorkspaceWithMembers workspaceWithMembers;

  const _ScheduleDetailView({
    required this.workspaceWithMembers,
  });

  @override
  State<_ScheduleDetailView> createState() => _ScheduleDetailViewState();
}

class _ScheduleDetailViewState extends State<_ScheduleDetailView> {
  late final ValueNotifier<List<Event>> _selectedEvents;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  LinkedHashMap<DateTime, List<Event>> _eventsMap = LinkedHashMap(
    equals: isSameDay,
    hashCode: (key) => key.day * 1000000 + key.month * 10000 + key.year,
  );

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _selectedEvents = ValueNotifier(_getEventsForDay(_selectedDay!));
  }

  void _loadEventsForMonth(DateTime month) {
    final range = _getMonthUtcRange(month);
    context.read<EventBloc>().add(LoadEventsInRange(
          workspaceId: widget.workspaceWithMembers.workspace.id,
          startDate: range.start,
          endDate: range.end,
        ));
  }

  @override
  void dispose() {
    _selectedEvents.dispose();
    super.dispose();
  }

  List<Event> _getEventsForDay(DateTime day) {
    return _eventsMap[day] ?? [];
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });
      _selectedEvents.value = _getEventsForDay(selectedDay);
    }
  }

  void _showCreateEventDialog(BuildContext context, DateTime selectedDate) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: BlocProvider.of<EventBloc>(context),
          child: ModifyEventDialog(
            selectedDate: selectedDate,
            workspaceId: widget.workspaceWithMembers.workspace.id,
          ),
        );
      },
    );
  }

  void _showEditEventDialog(BuildContext context, Event event) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocProvider.value(
          value: BlocProvider.of<EventBloc>(context),
          child: ModifyEventDialog(
            selectedDate: event.startTime.toLocal(),
            workspaceId: widget.workspaceWithMembers.workspace.id,
            eventToEdit: event,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 80,
        title: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            widget.workspaceWithMembers.workspace.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 32,
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: IconButton(
            icon: Image.asset(
              "src/features/login&register/images/arrow_back.png",
              width: 32,
              height: 32,
              color: const Color(0xFF31b7fe),
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      body: BlocListener<EventBloc, EventState>(
        listener: (context, state) {
          if (state.status == EventStatus.loaded) {
            final newMap = LinkedHashMap<DateTime, List<Event>>(
              equals: isSameDay,
              hashCode: (key) =>
                  key.day * 1000000 + key.month * 10000 + key.year,
            );
            for (var event in state.events) {
              final day = _toLocalCalendarDayKey(event.startTime);
              if (newMap[day] == null) newMap[day] = [];
              newMap[day]!.add(event);
            }
            setState(() {
              _eventsMap = newMap;
              _selectedEvents.value = _getEventsForDay(_selectedDay!);
            });
          } else if (state.status == EventStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${state.errorMessage}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF333C66), Color(0xFF2D365E)],
            ),
            image: DecorationImage(
              image: ResizeImage.resizeIfNeeded(
                (MediaQuery.sizeOf(context).width *
                        MediaQuery.devicePixelRatioOf(context))
                    .round()
                    .clamp(360, 1080),
                null,
                const AssetImage("src/features/calendar/images/pattern.png"),
              ),
              fit: BoxFit.cover,
              opacity: 0.5,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: kToolbarHeight + MediaQuery.paddingOf(context).top + 40,
            ),
            child: Stack(
              children: [
                _TopContent(
                  workspaceWithMembers: widget.workspaceWithMembers,
                  focusedDay: _focusedDay,
                  selectedDay: _selectedDay,
                  onDaySelected: _onDaySelected,
                  eventLoader: _getEventsForDay,
                  onPageChanged: (focusedDay) {
                    setState(() => _focusedDay = focusedDay);
                    _loadEventsForMonth(focusedDay);
                  },
                  onAddEventPressed: () =>
                      _showCreateEventDialog(context, _selectedDay!),
                ),
                _ScheduleSheet(
                  selectedEvents: _selectedEvents,
                  onEventTap: (event) => _showEditEventDialog(context, event),
                  currentUserRole: widget.workspaceWithMembers.currentUserRole,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopContent extends StatelessWidget {
  final WorkspaceWithMembers workspaceWithMembers;
  final DateTime focusedDay;
  final DateTime? selectedDay;
  final Function(DateTime, DateTime) onDaySelected;
  final List<Event> Function(DateTime) eventLoader;
  final Function(DateTime) onPageChanged;
  final VoidCallback onAddEventPressed;

  const _TopContent({
    required this.workspaceWithMembers,
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
    required this.eventLoader,
    required this.onPageChanged,
    required this.onAddEventPressed,
  });

  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return BlocProvider(
          create: (_) => sl<ShareWorkspaceBloc>(),
          child: ShareWorkspaceDialog(
            workspaceId: workspaceWithMembers.workspace.id,
          ),
        );
      },
    );
  }

  void _showInfoDialog(BuildContext context) {
    WorkspaceBloc? workspaceBloc;
    try {
      workspaceBloc = context.read<WorkspaceBloc>();
    } catch (_) {}

    showDialog(
      context: context,
      builder: (dialogContext) {
        final dialog = WorkspaceInfoDialog(
          workspaceWithMembers: workspaceWithMembers,
        );
        if (workspaceBloc != null) {
          return BlocProvider.value(
            value: workspaceBloc,
            child: dialog,
          );
        }
        return dialog;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserRole = workspaceWithMembers.currentUserRole;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: currentUserRole == 'owner'
                      ? () => _showShareDialog(context)
                      : null,
                  icon: const Icon(Icons.share, size: 16),
                  label: const Text("Bagikan"),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF199df5).withValues(alpha: 0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showInfoDialog(context),
                  icon: const Icon(Icons.info_outline, size: 16),
                  label: const Text("Informasi"),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF8f8e92).withValues(alpha: 0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: TableCalendar(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: focusedDay,
              selectedDayPredicate: (day) => isSameDay(selectedDay, day),
              onDaySelected: onDaySelected,
              eventLoader: eventLoader,
              onPageChanged: onPageChanged,
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  shape: BoxShape.circle,
                ),
                weekendTextStyle: const TextStyle(color: Colors.red),
                markerDecoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: currentUserRole == 'viewer' ? null : onAddEventPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1e9cf0),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Tambah Event"),
            ),
          ),
          const SizedBox(height: 150),
        ],
      ),
    );
  }
}

class _ScheduleSheet extends StatelessWidget {
  final ValueNotifier<List<Event>> selectedEvents;
  final Function(Event) onEventTap;
  final String currentUserRole;

  const _ScheduleSheet({
    required this.selectedEvents,
    required this.onEventTap,
    required this.currentUserRole,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.15,
      minChildSize: 0.15,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 10,
                spreadRadius: 2,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ValueListenableBuilder<List<Event>>(
            valueListenable: selectedEvents,
            builder: (context, value, _) {
              return ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      "Jadwal Kegiatan Kamu",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Center(
                    child: Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  if (value.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Center(
                        child: Text(
                          "Tidak ada kegiatan pada tanggal ini.",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ...value.map((event) {
                      return _ScheduleEventCard(
                        event: event,
                        onTap: currentUserRole == 'viewer'
                            ? () {}
                            : () => onEventTap(event),
                      );
                    }),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _ScheduleEventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;

  const _ScheduleEventCard({required this.event, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final startTime = DateFormat.Hm().format(event.startTime.toLocal());
    final endTime = DateFormat.Hm().format(event.endTime.toLocal());

    final time = '$startTime\n$endTime';
    final title = event.title;
    final detail = event.description ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            offset: const Offset(0, 4),
            blurRadius: 6,
            spreadRadius: 0,
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  time,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
              Container(
                height: 50,
                width: 1,
                color: Colors.grey.shade300,
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
