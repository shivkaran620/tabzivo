import 'package:flutter/material.dart';
import '../repositories/favorites_repository.dart';
import '../services/session_manager.dart';
import '../widgets/tabzivo_logo.dart';

class FavoritesScreen extends StatefulWidget {
  final String branchId;

  const FavoritesScreen({
    super.key,
    this.branchId = '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _isLoading = true;
  List<dynamic> _favorites = [];

  @override
  void initState() {
    super.initState();
    _fetchFavorites();
  }

  Future<void> _fetchFavorites() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await SessionManager().getUserSession();
      final customerId = user?.id ?? '70877e25-1447-41f7-8c54-8c9e8d1f8f66';
      final email = user?.email ?? 'developer@gmail.com';

      final list = await FavoritesRepositoryImpl().getFavorites(
        branchId: widget.branchId,
        customerId: customerId,
        email: email,
      );

      if (mounted) {
        setState(() {
          _favorites = list;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09202D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const TabzivoLogoHeader(
          isHeaderSmall: true,
          subtitle: 'My Favorite Restaurants',
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saved Restaurants',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF09202D),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child:
                            CircularProgressIndicator(color: Color(0xFFFF7A00)))
                    : _favorites.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.favorite_border_rounded,
                                  size: 48,
                                  color: Color(0xFF667085),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No favorite restaurants yet.',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF09202D)),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Heart your favorite dining spots to quickly access them here.',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF667085)),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _favorites.length,
                            itemBuilder: (context, index) {
                              final item =
                                  _favorites[index] as Map<String, dynamic>;
                              return _buildFavoriteCard(item);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(Map<String, dynamic> item) {
    final name =
        item['name'] as String? ?? item['restaurant'] as String? ?? 'AZ Restro';
    final branch = item['branch'] as String? ?? 'Main Flagship';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEAECF0)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storefront_rounded,
                color: Color(0xFFFF7A00), size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF09202D)),
                ),
                Text(
                  branch,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF667085)),
                ),
              ],
            ),
          ),
          const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 22),
        ],
      ),
    );
  }
}
