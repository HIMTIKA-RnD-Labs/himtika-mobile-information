import 'package:flutter/material.dart';
import 'package:himtika_mobile_information/core/injection_container.dart';
import '../../domain/entities/user_portfolio.dart';
import '../../domain/repositories/profile_repository.dart';
import '../widgets/portfolio_post_card.dart';

class PortfolioDetailScreen extends StatefulWidget {
  final String portfolioId;

  const PortfolioDetailScreen({super.key, required this.portfolioId});

  @override
  State<PortfolioDetailScreen> createState() => _PortfolioDetailScreenState();
}

class _PortfolioDetailScreenState extends State<PortfolioDetailScreen> {
  final ProfileRepository _repository = sl<ProfileRepository>();

  UserPortfolio? _portfolio;
  bool _isLoading = true;
  bool _isLiking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await _repository.getPortfolioById(widget.portfolioId);
      if (!mounted) return;
      setState(() {
        _portfolio = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat portfolio: ${e.toString().replaceFirst('Exception: ', '')}';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleLike() async {
    final current = _portfolio;
    if (current == null || _isLiking) return;

    final prev = current;
    final nextLiked = !current.isLikedByMe;
    final nextCount =
        (current.likeCount + (nextLiked ? 1 : -1)).clamp(0, 1 << 30);

    setState(() {
      _isLiking = true;
      _portfolio = current.copyWith(
        isLikedByMe: nextLiked,
        likeCount: nextCount,
      );
    });

    try {
      await _repository.togglePortfolioLike(
        portfolioId: current.id,
        currentlyLiked: current.isLikedByMe,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _portfolio = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui like. Coba lagi.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLiking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0088E8),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Detail Portfolio',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_portfolio == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.folder_off_outlined, size: 52, color: Colors.grey),
              SizedBox(height: 12),
              Text(
                'Portfolio tidak ditemukan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                'Postingan ini mungkin sudah dihapus oleh pemiliknya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: PortfolioPostCard(
        portfolio: _portfolio!,
        isOwner: false,
        isLiking: _isLiking,
        onToggleLike: _toggleLike,
      ),
    );
  }
}
