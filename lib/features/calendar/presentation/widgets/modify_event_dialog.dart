import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/event.dart';
import '../bloc/event/event_bloc.dart';

class ModifyEventDialog extends StatefulWidget {
  final DateTime selectedDate;
  final String workspaceId;
  final Event? eventToEdit;

  const ModifyEventDialog({
    super.key,
    required this.selectedDate,
    required this.workspaceId,
    this.eventToEdit,
  });

  @override
  State<ModifyEventDialog> createState() => _ModifyEventDialogState();
}

class _ModifyEventDialogState extends State<ModifyEventDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  bool _isAllDay = false;
  bool _isRecurring = false;
  Set<String> _selectedDays = {};
  DateTime? _untilDate;
  String? _titleError;
  String? _timeError;

  final Map<int, String> _reminderOptions = const {
    15: '15 Menit',
    30: '30 Menit',
    45: '45 Menit',
    60: '1 Jam',
    1440: '1 Hari',
    4320: '3 Hari',
    10080: '7 Hari',
    43200: '30 Hari',
  };
  Set<int> _selectedReminderMinutes = {};

  bool get isEditing => widget.eventToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final event = widget.eventToEdit!;
      _titleController.text = event.title;
      _descriptionController.text = event.description ?? '';
      final localStart = event.startTime.toLocal();
      final localEnd = event.endTime.toLocal();
      _startTime = TimeOfDay.fromDateTime(localStart);
      _endTime = TimeOfDay.fromDateTime(localEnd);
      _isAllDay = localStart.hour == 0 &&
          localStart.minute == 0 &&
          localEnd.hour == 23 &&
          localEnd.minute == 59;
      _selectedReminderMinutes = event.reminderMinutesBefore?.toSet() ?? {};
    } else {
      final now = DateTime.now();
      if (now.hour >= 23) {
        _startTime = now.minute >= 59
            ? const TimeOfDay(hour: 23, minute: 0)
            : TimeOfDay(hour: now.hour, minute: now.minute);
        _endTime = const TimeOfDay(hour: 23, minute: 59);
      } else {
        _startTime = TimeOfDay.fromDateTime(now);
        _endTime = TimeOfDay.fromDateTime(now.add(const Duration(hours: 1)));
      }
      _untilDate = widget.selectedDate.add(const Duration(days: 30));
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _showReminderDialog() async {
    final result = await showDialog<Set<int>>(
      context: context,
      builder: (_) =>
          _ReminderSelectionDialog(initialSelection: _selectedReminderMinutes),
    );
    if (result != null && mounted) {
      setState(() {
        _selectedReminderMinutes = result;
      });
    }
  }

  Future<void> _selectTime(
    BuildContext context, {
    required bool isStartTime,
  }) async {
    final initialTime = isStartTime ? _startTime : _endTime;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (pickedTime != null && mounted) {
      setState(() {
        if (isStartTime) {
          _startTime = pickedTime;
        } else {
          _endTime = pickedTime;
        }
        _timeError = null;
      });
    }
  }

  void _showRecurrenceDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _RecurrenceDialog(
        initialSelectedDays: _selectedDays,
        onSave: (newSelectedDays) {
          setState(() {
            _selectedDays = newSelectedDays;
            _isRecurring = newSelectedDays.isNotEmpty;
          });
        },
      ),
    );
  }

  Future<void> _selectUntilDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _untilDate ?? DateTime.now(),
      firstDate: widget.selectedDate,
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (pickedDate != null && mounted) {
      setState(() {
        _untilDate = pickedDate;
      });
    }
  }

  void _onDeletePressed() {
    final eventBloc = context.read<EventBloc>();
    showDialog(
      context: context,
      builder: (alertDialogContext) => AlertDialog(
        title: const Text('Hapus Event'),
        content: const Text(
          'Anda yakin ingin menghapus event ini? Aksi ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(alertDialogContext).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              eventBloc.add(
                DeleteEventPressed(widget.eventToEdit!.id, widget.workspaceId),
              );
              Navigator.of(alertDialogContext).pop();
              if (mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  ({DateTime start, DateTime end})? _validateAndBuildLocalRange() {
    final title = _titleController.text.trim();
    String? titleError;
    String? timeError;

    if (title.isEmpty) {
      titleError = 'Judul event tidak boleh kosong.';
    }

    final localStartDateTime = _isAllDay
        ? DateTime(
            widget.selectedDate.year,
            widget.selectedDate.month,
            widget.selectedDate.day,
          )
        : DateTime(
            widget.selectedDate.year,
            widget.selectedDate.month,
            widget.selectedDate.day,
            _startTime.hour,
            _startTime.minute,
          );

    final localEndDateTime = _isAllDay
        ? DateTime(
            widget.selectedDate.year,
            widget.selectedDate.month,
            widget.selectedDate.day,
            23,
            59,
          )
        : DateTime(
            widget.selectedDate.year,
            widget.selectedDate.month,
            widget.selectedDate.day,
            _endTime.hour,
            _endTime.minute,
          );

    if (!_isAllDay && !localEndDateTime.isAfter(localStartDateTime)) {
      timeError = 'Waktu selesai harus setelah waktu mulai.';
    }

    if (titleError != null || timeError != null) {
      setState(() {
        _titleError = titleError;
        _timeError = timeError;
      });
      return null;
    }

    return (start: localStartDateTime, end: localEndDateTime);
  }

  void _submitUpdate() {
    final range = _validateAndBuildLocalRange();
    if (range == null) return;

    final updatedEvent = Event(
      id: widget.eventToEdit!.id,
      workspaceId: widget.eventToEdit!.workspaceId,
      createdBy: widget.eventToEdit!.createdBy,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      startTime: range.start.toUtc(),
      endTime: range.end.toUtc(),
      createdAt: widget.eventToEdit!.createdAt,
      recurrenceId: widget.eventToEdit!.recurrenceId,
      reminderMinutesBefore: _selectedReminderMinutes.toList(),
    );
    context.read<EventBloc>().add(UpdateEventSubmitted(updatedEvent));
    Navigator.of(context).pop();
  }

  void _submitCreate() {
    final range = _validateAndBuildLocalRange();
    if (range == null) return;

    if (_isRecurring) {
      if (_selectedDays.isEmpty || _untilDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal satu hari perulangan dan tanggal berakhir.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      final untilUtc = DateTime(
        _untilDate!.year,
        _untilDate!.month,
        _untilDate!.day,
        23,
        59,
        59,
      ).toUtc();

      context.read<EventBloc>().add(
            CreateRecurringEventSubmitted(
              workspaceId: widget.workspaceId,
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              startTime: range.start.toUtc(),
              endTime: range.end.toUtc(),
              byDay: _selectedDays.toList(),
              untilDate: untilUtc,
              reminderMinutesBefore: _selectedReminderMinutes.toList(),
            ),
          );
    } else {
      context.read<EventBloc>().add(
            CreateEventSubmitted(
              workspaceId: widget.workspaceId,
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              startTime: range.start.toUtc(),
              endTime: range.end.toUtc(),
              reminderMinutesBefore: _selectedReminderMinutes.toList(),
            ),
          );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final reminderLabels = _selectedReminderMinutes
        .map((m) => _reminderOptions[m])
        .whereType<String>()
        .join(', ');

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(24),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              isEditing ? 'Edit Event' : 'Tambah Event',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Judul', style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              maxLength: 30,
              inputFormatters: [LengthLimitingTextInputFormatter(30)],
              onChanged: (_) {
                if (_titleError != null) {
                  setState(() => _titleError = null);
                }
              },
              decoration: InputDecoration(
                hintText: 'Masukkan Judul Event',
                counterText: "",
                errorText: _titleError,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Deskripsi',
                style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              maxLength: 60,
              inputFormatters: [LengthLimitingTextInputFormatter(60)],
              maxLines: null,
              decoration: InputDecoration(
                hintText: 'Masukkan Deskripsi Event',
                counterText: "",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('Seharian'),
                  selected: _isAllDay,
                  onSelected: (selected) {
                    setState(() {
                      _isAllDay = selected;
                      if (selected) _timeError = null;
                    });
                  },
                ),
                if (!isEditing)
                  FilterChip(
                    label: const Text('Ulangi'),
                    selected: _isRecurring,
                    onSelected: (selected) {
                      if (selected) {
                        _showRecurrenceDialog();
                      } else {
                        setState(() {
                          _isRecurring = false;
                          _selectedDays.clear();
                        });
                      }
                    },
                  ),
              ],
            ),
            if (!_isAllDay) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTimePickerField(
                      context,
                      'Mulai',
                      _startTime,
                      isStartTime: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTimePickerField(
                      context,
                      'Selesai',
                      _endTime,
                      isStartTime: false,
                    ),
                  ),
                ],
              ),
              if (_timeError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _timeError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
            if (_isRecurring && _untilDate != null) ...[
              const SizedBox(height: 16),
              const Text(
                'Ulangi Sampai',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _selectUntilDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(DateFormat('d MMMM yyyy').format(_untilDate!)),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Tambahkan Notifikasi',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _showReminderDialog,
              child: InputDecorator(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  reminderLabels.isEmpty
                      ? 'Tidak ada pengingat'
                      : reminderLabels,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      actions: [
        if (isEditing)
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _onDeletePressed,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submitUpdate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Update'),
                ),
              ),
            ],
          )
        else
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitCreate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Buat Event'),
            ),
          ),
      ],
    );
  }

  Widget _buildTimePickerField(
    BuildContext context,
    String label,
    TimeOfDay time, {
    required bool isStartTime,
  }) {
    return InkWell(
      onTap: () => _selectTime(context, isStartTime: isStartTime),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          time.format(context),
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

class _RecurrenceDialog extends StatefulWidget {
  final Set<String> initialSelectedDays;
  final Function(Set<String>) onSave;
  const _RecurrenceDialog({
    required this.initialSelectedDays,
    required this.onSave,
  });

  @override
  State<_RecurrenceDialog> createState() => _RecurrenceDialogState();
}

class _RecurrenceDialogState extends State<_RecurrenceDialog> {
  late Set<String> _tempSelectedDays;
  final Map<String, String> _days = const {
    'SUN': 'Minggu',
    'MON': 'Senin',
    'TUE': 'Selasa',
    'WED': 'Rabu',
    'THU': 'Kamis',
    'FRI': 'Jumat',
    'SAT': 'Sabtu',
  };

  @override
  void initState() {
    super.initState();
    _tempSelectedDays = {...widget.initialSelectedDays};
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ulangi Setiap'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _days.entries.map((entry) {
            final key = entry.key;
            final dayName = entry.value;
            return CheckboxListTile(
              title: Text(dayName),
              value: _tempSelectedDays.contains(key),
              onChanged: (isSelected) {
                setState(() {
                  if (isSelected ?? false) {
                    _tempSelectedDays.add(key);
                  } else {
                    _tempSelectedDays.remove(key);
                  }
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(_tempSelectedDays);
            Navigator.of(context).pop();
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ReminderSelectionDialog extends StatefulWidget {
  final Set<int> initialSelection;
  const _ReminderSelectionDialog({required this.initialSelection});

  @override
  State<_ReminderSelectionDialog> createState() =>
      _ReminderSelectionDialogState();
}

class _ReminderSelectionDialogState extends State<_ReminderSelectionDialog> {
  late Set<int> _selectedMinutes;
  final Map<int, String> _reminderOptions = const {
    15: '15 Menit',
    30: '30 Menit',
    45: '45 Menit',
    60: '1 Jam',
    1440: '1 Hari',
    4320: '3 Hari',
    10080: '7 Hari',
    43200: '30 Hari',
  };

  @override
  void initState() {
    super.initState();
    _selectedMinutes = {...widget.initialSelection};
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pilih Pengingat'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _reminderOptions.entries.map((entry) {
            return CheckboxListTile(
              title: Text(entry.value),
              value: _selectedMinutes.contains(entry.key),
              onChanged: (isSelected) {
                setState(() {
                  if (isSelected ?? false) {
                    _selectedMinutes.add(entry.key);
                  } else {
                    _selectedMinutes.remove(entry.key);
                  }
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(_selectedMinutes),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
