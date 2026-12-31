import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class EditProfileScreen extends StatefulWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static const List<String> _presetInterests = [
    'UI/UX',
    'Web Dev',
    'Mobile Dev',
    'IoT',
    'AI / ML',
    'Data Science',
    'Cyber Security',
    'Networking',
    'Game Dev',
    'Cloud',
  ];

  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  final TextEditingController _customInterestController =
      TextEditingController();

  late List<String> _selectedInterests;
  File? _pickedAvatar;
  bool _isPicking = false;
  bool _awaitingSubmit = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.fullName);
    _usernameController = TextEditingController(text: widget.user.username);
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _selectedInterests = List<String>.from(widget.user.interests);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _customInterestController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    if (_isPicking) return;
    _isPicking = true;
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (!mounted || picked == null) return;
      setState(() => _pickedAvatar = File(picked.path));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka galeri.')),
      );
    } finally {
      _isPicking = false;
    }
  }

  void _toggleInterest(String tag) {
    setState(() {
      if (_selectedInterests.contains(tag)) {
        _selectedInterests.remove(tag);
      } else {
        _selectedInterests.add(tag);
      }
    });
  }

  void _addCustomInterest() {
    final text = _customInterestController.text.trim();
    if (text.isEmpty) return;
    final exists = _selectedInterests
        .any((e) => e.toLowerCase() == text.toLowerCase());
    if (!exists) {
      setState(() => _selectedInterests.add(text));
    }
    _customInterestController.clear();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_awaitingSubmit) return;

    setState(() => _awaitingSubmit = true);
    context.read<ProfileBloc>().add(UpdateMyProfileEvent(
          fullName: _nameController.text.trim(),
          username: _usernameController.text.trim(),
          bio: _bioController.text.trim(),
          interests: List<String>.from(_selectedInterests),
          newAvatarFile: _pickedAvatar,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final allChips = <String>{..._presetInterests, ..._selectedInterests}.toList();

    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (prev, curr) =>
          _awaitingSubmit &&
          prev.status == ProfileStatus.submitting &&
          curr.status != ProfileStatus.submitting,
      listener: (context, state) {
        if (!_awaitingSubmit) return;
        setState(() => _awaitingSubmit = false);
        if (state.errorMessage == null) {
          Navigator.of(context).pop(true);
        } else {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.redAccent,
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, topPadding + 14, 16, 20),
              decoration: const BoxDecoration(
                color: Color(0xFF0175C8),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(22),
                ),
                image: DecorationImage(
                  image: AssetImage(
                    'src/features/hicode/images/pattern_card.png',
                  ),
                  fit: BoxFit.cover,
                  opacity: 1.0,
                ),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: _awaitingSubmit
                        ? null
                        : () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.85),
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Edit Profile',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 34),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _awaitingSubmit ? null : _pickAvatar,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 52,
                                backgroundColor: const Color(0xFFE3F2FD),
                                backgroundImage: _avatarProvider(),
                                child: _avatarProvider() == null
                                    ? const Icon(
                                        Icons.person_rounded,
                                        size: 52,
                                        color: Color(0xFF0175C8),
                                      )
                                    : null,
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0088E8),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Nama Lengkap',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('edit_profile_name_field'),
                        controller: _nameController,
                        enabled: !_awaitingSubmit,
                        maxLength: 100,
                        decoration: _decoration('Masukkan nama lengkap...'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Nama lengkap wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Username',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('edit_profile_username_field'),
                        controller: _usernameController,
                        enabled: !_awaitingSubmit,
                        decoration: _decoration('username_kamu').copyWith(
                          prefixText: '@',
                        ),
                        validator: (v) {
                          final trimmed = v?.trim() ?? '';
                          if (trimmed.isEmpty) return 'Username wajib diisi.';
                          if (trimmed.length < 3) {
                            return 'Username minimal 3 karakter.';
                          }
                          if (!RegExp(r'^[a-zA-Z0-9._]+$').hasMatch(trimmed)) {
                            return 'Hanya huruf, angka, titik, dan underscore.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: const Key('edit_profile_bio_field'),
                        controller: _bioController,
                        enabled: !_awaitingSubmit,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: 250,
                        decoration: _decoration(
                          'Ceritakan sedikit tentang dirimu...',
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Minat',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: allChips.map((tag) {
                          final selected = _selectedInterests.contains(tag);
                          return FilterChip(
                            label: Text(tag),
                            selected: selected,
                            selectedColor: const Color(0xFF0077CC),
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w500,
                              fontSize: 12.5,
                            ),
                            backgroundColor: const Color(0xFFF3F4F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF0077CC)
                                    : const Color(0xFFE5E7EB),
                              ),
                            ),
                            onSelected: _awaitingSubmit
                                ? null
                                : (_) => _toggleInterest(tag),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _customInterestController,
                              enabled: !_awaitingSubmit,
                              decoration: _decoration('Tambah minat lainnya...'),
                              onSubmitted: (_) => _addCustomInterest(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed:
                                _awaitingSubmit ? null : _addCustomInterest,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0077CC),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(48, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Icon(Icons.add),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: SizedBox(
                          width: 260,
                          height: 48,
                          child: ElevatedButton(
                            key: const Key('edit_profile_save_button'),
                            onPressed: _awaitingSubmit ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF29B6F6),
                              foregroundColor: Colors.white,
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _awaitingSubmit
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Simpan Profile',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider? _avatarProvider() {
    if (_pickedAvatar != null) {
      return ResizeImage(FileImage(_pickedAvatar!), width: 320);
    }
    final url = widget.user.profileUrl?.trim() ?? '';
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return ResizeImage(NetworkImage(url), width: 320);
    }
    return null;
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0088E8), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
