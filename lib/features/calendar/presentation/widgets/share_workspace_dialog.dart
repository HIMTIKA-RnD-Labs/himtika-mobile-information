import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/helpers/image_optimizer.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/roles/domain/entities/role.dart';
import 'package:himtika_mobile_information/features/roles/domain/usecases/get_my_roles.dart';
import '../bloc/share_workspace/share_workspace_bloc.dart';

class ShareWorkspaceDialog extends StatefulWidget {
  final String workspaceId;
  final String workspaceTitle;
  const ShareWorkspaceDialog({
    super.key,
    required this.workspaceId,
    required this.workspaceTitle,
  });

  @override
  State<ShareWorkspaceDialog> createState() => _ShareWorkspaceDialogState();
}

class _ShareWorkspaceDialogState extends State<ShareWorkspaceDialog> {
  final _searchController = TextEditingController();
  String _selectedRole = 'viewer';
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShareWorkspaceBloc, ShareWorkspaceState>(
      listenWhen: (prev, curr) =>
          prev.shareStatus != curr.shareStatus &&
          (curr.shareStatus == ShareStatus.success ||
              curr.shareStatus == ShareStatus.failure),
      listener: (context, state) {
        if (state.shareStatus == ShareStatus.success) {
          final message =
              state.shareSuccessMessage ?? 'Undangan berhasil dikirim!';
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(message), backgroundColor: Colors.green),
            );
          _searchController.clear();
          context.read<ShareWorkspaceBloc>().add(const ClearSearch());
        } else if (state.shareStatus == ShareStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content:
                    Text(state.shareErrorMessage ?? 'Gagal melakukan aksi.'),
                backgroundColor: Colors.red,
              ),
            );
        }
      },
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Share Workspace',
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
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          onChanged: (query) {
                            context
                                .read<ShareWorkspaceBloc>()
                                .add(SearchUserChanged(query));
                          },
                          decoration: InputDecoration(
                            hintText: 'Username...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 112,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedRole,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(
                              value: 'viewer',
                              child: Text('Viewer', overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: 'editor',
                              child: Text('Editor', overflow: TextOverflow.ellipsis),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedRole = value);
                            }
                          },
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    "Bagikan pada Roles",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  BlocBuilder<ShareWorkspaceBloc, ShareWorkspaceState>(
                    buildWhen: (prev, curr) =>
                        prev.shareStatus != curr.shareStatus,
                    builder: (context, state) {
                      final isBusy = state.shareStatus == ShareStatus.loading;
                      return Column(
                        children: [
                          OutlinedButton(
                            onPressed: isBusy
                                ? null
                                : () {
                                    final shareBloc =
                                        context.read<ShareWorkspaceBloc>();
                                    showDialog(
                                      context: context,
                                      builder: (ctx) {
                                        return BlocProvider.value(
                                          value: shareBloc,
                                          child: _ShareByRoleDialog(
                                            workspaceId: widget.workspaceId,
                                            roleToGrant: _selectedRole,
                                          ),
                                        );
                                      },
                                    );
                                  },
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    "Bagikan pada roles yang sama",
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(Icons.arrow_drop_down),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: isBusy
                                  ? null
                                  : () {
                                      context.read<ShareWorkspaceBloc>().add(
                                            CreateAndCopyInvitationLink(
                                              workspaceId: widget.workspaceId,
                                              role: _selectedRole,
                                            ),
                                          );
                                    },
                              icon: isBusy
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.link),
                              label: const Text("Salin Link"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade100,
                                foregroundColor: Colors.blue.shade800,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              BlocBuilder<ShareWorkspaceBloc, ShareWorkspaceState>(
                builder: (context, state) {
                  if (state.searchStatus == SearchStatus.initial ||
                      _searchController.text.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    top: 60,
                    left: 0,
                    right: 0,
                    child: Material(
                      elevation: 4.0,
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.25,
                        ),
                        child: _buildSearchResults(state),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(ShareWorkspaceState state) {
    if (state.searchStatus == SearchStatus.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (state.searchResults.isEmpty) {
      return const ListTile(title: Text("Tidak ada pengguna ditemukan"));
    }
    final isBusy = state.shareStatus == ShareStatus.loading;
    return ListView.builder(
      shrinkWrap: true,
      itemCount: state.searchResults.length,
      itemBuilder: (context, index) {
        final user = state.searchResults[index];
        final hasAvatar =
            user.profileUrl != null && user.profileUrl!.isNotEmpty;
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: hasAvatar
                ? ResizeImage(
                    NetworkImage(
                      ImageOptimizer.getOptimizedUrl(
                        user.profileUrl!,
                        width: 80,
                        quality: 75,
                      ),
                    ),
                    width: 80,
                  )
                : null,
            onBackgroundImageError: hasAvatar ? (_, __) {} : null,
            child: !hasAvatar ? const Icon(Icons.person) : null,
          ),
          title: Text(user.fullName),
          subtitle: Text("@${user.username}"),
          trailing: ElevatedButton(
            onPressed: isBusy
                ? null
                : () {
                    context.read<ShareWorkspaceBloc>().add(
                          InviteUserSubmitted(
                            workspaceId: widget.workspaceId,
                            email: user.email,
                            role: _selectedRole,
                          ),
                        );
                  },
            child: const Text('Invite'),
          ),
        );
      },
    );
  }
}

class _ShareByRoleDialog extends StatefulWidget {
  final String workspaceId;
  final String roleToGrant;
  const _ShareByRoleDialog({
    required this.workspaceId,
    required this.roleToGrant,
  });

  @override
  State<_ShareByRoleDialog> createState() => _ShareByRoleDialogState();
}

class _ShareByRoleDialogState extends State<_ShareByRoleDialog> {
  final GetMyRoles _getMyRoles = sl<GetMyRoles>();

  List<Role>? _myRoles;
  String? _loadError;
  final Set<Role> _selectedRoles = {};

  @override
  void initState() {
    super.initState();
    _fetchRoles();
  }

  Future<void> _fetchRoles() async {
    try {
      final roles = await _getMyRoles();
      if (mounted) {
        setState(() {
          _myRoles = roles;
          _loadError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadError = 'Gagal memuat daftar role. Periksa koneksi internet Anda.';
        });
      }
    }
  }

  void _onSimpanPressed() {
    final hasKelas = _selectedRoles.any((r) => r.groupName == 'Kelas');
    final hasAngkatan = _selectedRoles.any((r) => r.groupName == 'Angkatan');

    if (hasKelas && !hasAngkatan) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Jika memilih Kelas, Anda juga wajib memilih Angkatan.'),
            backgroundColor: Colors.orange,
          ),
        );
      return;
    }

    if (_selectedRoles.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal satu role untuk dibagikan.'),
            backgroundColor: Colors.orange,
          ),
        );
      return;
    }

    context.read<ShareWorkspaceBloc>().add(
          InviteByRoleSubmitted(
            workspaceId: widget.workspaceId,
            targetRoles: _selectedRoles.toList(),
            roleToGrant: widget.roleToGrant,
          ),
        );
    // Hanya tutup dialog "Bagikan pada Roles", biarkan ShareWorkspaceDialog tetap terbuka
    // agar ShareWorkspaceBloc tidak ikut di-close sebelum RPC selesai dan SnackBar muncul.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Bagikan pada Roles',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(_loadError!),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      );
    }

    if (_myRoles == null) {
      return const Dialog(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Memuat roles...'),
            ],
          ),
        ),
      );
    }

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Bagikan pada Roles',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: _myRoles!.length,
          itemBuilder: (context, index) {
            final role = _myRoles![index];
            final isSelected = _selectedRoles.contains(role);

            if (role.name == 'Pengunjung') return const SizedBox.shrink();

            return SwitchListTile(
              title: Text(role.name),
              subtitle: Text(
                role.groupName,
                style: const TextStyle(color: Colors.grey),
              ),
              value: isSelected,
              onChanged: (value) {
                setState(() {
                  if (value) {
                    _selectedRoles.add(role);
                  } else {
                    _selectedRoles.remove(role);
                  }
                });
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _onSimpanPressed,
          child: const Text('Bagikan'),
        ),
      ],
    );
  }
}
