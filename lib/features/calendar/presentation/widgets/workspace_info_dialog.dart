import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import '../../domain/entities/workspace_member.dart';
import '../../domain/entities/workspace_with_members.dart';
import '../bloc/workspace/workspace_bloc.dart';

class WorkspaceInfoDialog extends StatefulWidget {
  final WorkspaceWithMembers workspaceWithMembers;

  const WorkspaceInfoDialog({
    super.key,
    required this.workspaceWithMembers,
  });

  @override
  State<WorkspaceInfoDialog> createState() => _WorkspaceInfoDialogState();
}

class _WorkspaceInfoDialogState extends State<WorkspaceInfoDialog> {
  final Map<String, String> _optimisticRoles = {};

  WorkspaceBloc? _tryReadWorkspaceBloc(BuildContext context) {
    try {
      return context.read<WorkspaceBloc>();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspaceBloc = _tryReadWorkspaceBloc(context);

    if (workspaceBloc == null) {
      return _buildDialog(context, widget.workspaceWithMembers, null);
    }

    return BlocConsumer<WorkspaceBloc, WorkspaceState>(
      bloc: workspaceBloc,
      listenWhen: (prev, curr) =>
          (curr.status == WorkspaceStatus.failure &&
              curr.errorMessage != null &&
              (prev.status != curr.status ||
                  prev.errorNonce != curr.errorNonce)) ||
          (curr.status == WorkspaceStatus.loaded &&
              _optimisticRoles.isNotEmpty),
      listener: (context, state) {
        if (state.status == WorkspaceStatus.failure) {
          setState(() => _optimisticRoles.clear());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(state.errorMessage ?? 'Gagal mengubah peran anggota.'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (state.status == WorkspaceStatus.loaded &&
            _optimisticRoles.isNotEmpty) {
          final latest = state.workspaces.firstWhere(
            (w) => w.workspace.id == widget.workspaceWithMembers.workspace.id,
            orElse: () => widget.workspaceWithMembers,
          );
          final memberRoleById = {
            for (final m in latest.members) m.user.id: m.role,
          };
          final confirmedIds = _optimisticRoles.entries
              .where((entry) => memberRoleById[entry.key] == entry.value)
              .map((entry) => entry.key)
              .toList();
          if (confirmedIds.isNotEmpty) {
            setState(() {
              for (final id in confirmedIds) {
                _optimisticRoles.remove(id);
              }
            });
          }
        }
      },
      builder: (context, state) {
        final latest = state.workspaces.firstWhere(
          (w) => w.workspace.id == widget.workspaceWithMembers.workspace.id,
          orElse: () => widget.workspaceWithMembers,
        );
        return _buildDialog(context, latest, workspaceBloc);
      },
    );
  }

  Widget _buildDialog(
    BuildContext context,
    WorkspaceWithMembers data,
    WorkspaceBloc? workspaceBloc,
  ) {
    final workspace = data.workspace;
    final allMembers = data.members;
    final bool isOwner = data.currentUserRole == 'owner';

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.all(24),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Text(
              'Info Workspace',
              style: TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReadOnlyField("Judul", workspace.title),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                "Tanggal Dibuat",
                DateFormat('d MMMM yyyy')
                    .format((workspace.lastUpdated ?? DateTime.now()).toLocal()),
              ),
              const SizedBox(height: 16),
              _buildReadOnlyField(
                "Deskripsi",
                workspace.description,
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              if (workspace.title != 'Agenda Himtika') ...[
                const Text(
                  "Yang Punya Akses",
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                if (allMembers.isEmpty)
                  const Text(
                    "Tidak ada anggota lain.",
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: allMembers.length,
                    itemBuilder: (context, index) {
                      final WorkspaceMember member = allMembers[index];
                      final hasAvatar = member.user.profileUrl != null &&
                          member.user.profileUrl!.isNotEmpty;
                      final displayedRole =
                          _optimisticRoles[member.user.id] ?? member.role;
                      final validDropdownValue =
                          (displayedRole == 'editor' || displayedRole == 'viewer')
                              ? displayedRole
                              : 'viewer';

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundImage: hasAvatar
                              ? ResizeImage(
                                  NetworkImage(
                                    ImageOptimizer.getOptimizedUrl(
                                      member.user.profileUrl!,
                                      width: 60,
                                      quality: 75,
                                    ),
                                  ),
                                  width: 60,
                                )
                              : null,
                          onBackgroundImageError:
                              hasAvatar ? (_, __) {} : null,
                          child: !hasAvatar ? const Icon(Icons.person) : null,
                        ),
                        title: Text(member.user.fullName),
                        subtitle: Text("@${member.user.username}"),
                        trailing: member.role == 'owner'
                            ? Padding(
                                padding: const EdgeInsets.only(right: 12.0),
                                child: Text(
                                  'Owner',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue.shade700,
                                  ),
                                ),
                              )
                            : DropdownButton<String>(
                                value: validDropdownValue,
                                onChanged: (!isOwner || workspaceBloc == null)
                                    ? null
                                    : (String? newValue) {
                                        if (newValue != null &&
                                            newValue != displayedRole) {
                                          setState(() {
                                            _optimisticRoles[member.user.id] =
                                                newValue;
                                          });
                                          workspaceBloc.add(
                                            UpdateMemberRolePressed(
                                              workspaceId: workspace.id,
                                              userIdToUpdate: member.user.id,
                                              newRole: newValue,
                                            ),
                                          );
                                        }
                                      },
                                items: <String>['editor', 'viewer']
                                    .map<DropdownMenuItem<String>>(
                                  (String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(
                                        value[0].toUpperCase() +
                                            value.substring(1),
                                      ),
                                    );
                                  },
                                ).toList(),
                              ),
                      );
                    },
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, String value, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        TextFormField(
          key: ValueKey('$label:$value'),
          initialValue: value,
          readOnly: true,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[200],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
      ],
    );
  }
}
