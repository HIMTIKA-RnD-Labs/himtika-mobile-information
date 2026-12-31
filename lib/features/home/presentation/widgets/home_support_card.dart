import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeSupportCard extends StatelessWidget {
  const HomeSupportCard({super.key});

  static const String _supportPhone = String.fromEnvironment(
    'SUPPORT_WA_NUMBER',
    defaultValue: '6282125622387',
  );

  static Future<void> launchSupportWhatsApp(BuildContext context) async {
    const message = 'Halo, saya mengalami gangguan pada aplikasi HIMTIKA...';
    final whatsappUrl = Uri.parse(
      'https://wa.me/$_supportPhone?text=${Uri.encodeComponent(message)}',
    );

    try {
      final launched = await launchUrl(
        whatsappUrl,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka WhatsApp di perangkat ini.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuka WhatsApp. Silakan coba lagi.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: const Color(0xFFE6F7E9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mengalami Gangguan?',
                    style: (Theme.of(context).textTheme.headlineSmall ??
                            const TextStyle())
                        .copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tim kami siap membantu anda kapan saja!',
                    style: (Theme.of(context).textTheme.bodyMedium ??
                            const TextStyle())
                        .copyWith(
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => launchSupportWhatsApp(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF66BB6A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text('Hubungi Kami'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Image.asset(
              'src/features/home/icons/mailbox.png',
              width: 100,
              height: 100,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class HomeWhatsappFloatingButton extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;

  const HomeWhatsappFloatingButton({
    super.key,
    required this.visible,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        key: const Key('home_whatsapp_fab_ignore'),
        ignoring: !visible,
        child: AnimatedOpacity(
          key: const Key('home_whatsapp_fab_opacity'),
          opacity: visible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: visible ? 1.0 : 0.75,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: Tooltip(
              message: 'Hubungi Kami via WhatsApp',
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF25D366),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF25D366).withValues(alpha: 0.38),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    key: const Key('home_whatsapp_fab'),
                    customBorder: const CircleBorder(),
                    onTap: onTap,
                    child: Center(
                      child: SvgPicture.asset(
                        'src/features/home/icons/whatsapp.svg',
                        width: 28,
                        height: 28,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
