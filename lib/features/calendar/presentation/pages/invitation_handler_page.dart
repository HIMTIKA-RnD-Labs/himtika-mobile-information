import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import 'package:himtika_mobile_information/features/auth/presentation/pages/onboarding.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/bloc/invitation/invitation_bloc.dart';
import 'package:himtika_mobile_information/features/calendar/presentation/pages/calendar_screen.dart';
import 'package:himtika_mobile_information/features/home/presentation/pages/home.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InvitationHandlerPage extends StatelessWidget {
  final String token;
  const InvitationHandlerPage({super.key, required this.token});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InvitationBloc>(),
      child: BlocConsumer<InvitationBloc, InvitationState>(
        listener: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            if (state.status == InvitationStatus.actionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Berhasil bergabung ke workspace!'),
                  backgroundColor: Colors.green,
                ),
              );
              // Arahkan ke halaman kalender agar pengguna bisa melihat workspace baru
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const CalendarScreen()),
                (route) => false,
              );
            } else if (state.status == InvitationStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage ?? 'Gagal memproses undangan. Token mungkin sudah tidak valid.'),
                  backgroundColor: Colors.red,
                ),
              );
              // Arahkan sesuai status sesi agar user belum login tidak melewati autentikasi
              final isAuthenticated = Supabase.instance.client.auth.currentSession != null;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => isAuthenticated ? const HomePage() : const Onboarding(),
                ),
                (route) => false,
              );
            }
          });
        },
        builder: (context, state) {
          if (state.status == InvitationStatus.loading ||
              state.status == InvitationStatus.actionSuccess) {
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Memproses undangan Anda...'),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(title: const Text('Undangan Workspace')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.group_add_outlined, size: 64, color: Color(0xff006ebd)),
                    const SizedBox(height: 16),
                    const Text(
                      'Gabung ke Workspace HiAgenda?',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Anda menerima tautan undangan workspace. Pastikan tautan berasal dari rekan yang Anda kenal sebelum melanjutkan.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<InvitationBloc>().add(AcceptInvitationByTokenPressed(token));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff006ebd),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Text('Gabung Workspace'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          final isAuthenticated = Supabase.instance.client.auth.currentSession != null;
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => isAuthenticated ? const HomePage() : const Onboarding(),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      child: const Text('Batal'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}