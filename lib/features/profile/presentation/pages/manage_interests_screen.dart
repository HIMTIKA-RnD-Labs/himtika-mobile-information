import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/features/auth/domain/entities/user.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ManageInterestsScreen extends StatefulWidget {
  final User user;

  const ManageInterestsScreen({super.key, required this.user});

  @override
  State<ManageInterestsScreen> createState() => _ManageInterestsScreenState();
}

class _ManageInterestsScreenState extends State<ManageInterestsScreen> {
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

  final TextEditingController _customInterestController =
      TextEditingController();

  late List<String> _selectedInterests;
  bool _awaitingSubmit = false;

  @override
  void initState() {
    super.initState();
    _selectedInterests = List<String>.from(widget.user.interests);
  }

  @override
  void dispose() {
    _customInterestController.dispose();
    super.dispose();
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
    if (_awaitingSubmit) return;
    // Bila user mengetik minat baru namun langsung klik Simpan, ikut sertakan otomatis
    final pendingCustom = _customInterestController.text.trim();
    if (pendingCustom.isNotEmpty) {
      final exists = _selectedInterests
          .any((e) => e.toLowerCase() == pendingCustom.toLowerCase());
      if (!exists) {
        _selectedInterests.add(pendingCustom);
      }
      _customInterestController.clear();
    }

    final bloc = context.read<ProfileBloc>();
    final latestUser = bloc.state.user ?? widget.user;

    final currentInterests = latestUser.interests;
    final hasChanges = _selectedInterests.length != currentInterests.length ||
        !_selectedInterests
            .asMap()
            .entries
            .every((e) => currentInterests[e.key] == e.value);
    if (!hasChanges) {
      Navigator.of(context).pop(false);
      return;
    }

    setState(() => _awaitingSubmit = true);
    bloc.add(
      UpdateMyProfileEvent(
        fullName: latestUser.fullName,
        username: latestUser.username,
        bio: latestUser.bio,
        interests: List<String>.from(_selectedInterests),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final allChips = <String>{..._presetInterests, ..._selectedInterests}
        .toList();

    return PopScope(
      canPop: !_awaitingSubmit,
      child: BlocListener<ProfileBloc, ProfileState>(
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
                    key: const Key('manage_interests_back_button'),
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
                      'Kelola Minat',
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pilih Minat Kamu',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        Text(
                          '${_selectedInterests.length} dipilih',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0175C8),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pilih topik yang sesuai dengan ketertarikanmu agar tampil di profil.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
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
                    const SizedBox(height: 20),
                    const Text(
                      'Tambah Minat Lainnya',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: const Key('manage_interests_custom_field'),
                            controller: _customInterestController,
                            enabled: !_awaitingSubmit,
                            maxLength: 40,
                            decoration: InputDecoration(
                              hintText: 'Contoh: DevOps, Robotics...',
                              hintStyle: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 13.5,
                              ),
                              counterText: '',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                  width: 1.2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0088E8),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            onSubmitted: (_) => _addCustomInterest(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          key: const Key('manage_interests_add_button'),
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
                    const SizedBox(height: 32),
                    Center(
                      child: SizedBox(
                        width: 260,
                        height: 48,
                        child: ElevatedButton(
                          key: const Key('manage_interests_save_button'),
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
                                  'Simpan Minat',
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
          ],
        ),
      ),
    ),
    );
  }
}
