import 'package:flutter/material.dart';
import '../repositories/reservation_repository.dart';
import 'live_queue_screen.dart';

class LiveQueueLocationScreen extends StatefulWidget {
  const LiveQueueLocationScreen({super.key});

  @override
  State<LiveQueueLocationScreen> createState() =>
      _LiveQueueLocationScreenState();
}

class _LiveQueueLocationScreenState extends State<LiveQueueLocationScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedBranchIndex = 0;
  bool _isLoading = true;

  List<Map<String, dynamic>> _branches = [];

  @override
  void initState() {
    super.initState();
    _fetchLocations();
  }

  Future<void> _fetchLocations() async {
    try {
      final reservations =
          await ReservationRepositoryImpl().getReservations(status: 'pending');

      final Map<String, Map<String, dynamic>> uniqueBranches = {};

      for (var res in reservations) {
        if (!uniqueBranches.containsKey(res.branchId)) {
          uniqueBranches[res.branchId] = {
            'id': res.branchId,
            'name': res.branchName ?? 'Unknown Branch',
            'address': res.branchAddress?['city'] ??
                res.branchAddress?['country'] ??
                'Unknown Location',
            'tables': res.partySize, // just for UI purposes
            'waiting': res.estimatedWaitMinutes ?? 0,
            'isAvailable': true,
            'image':
                'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=300',
          };
        }
      }

      if (mounted) {
        setState(() {
          _branches = uniqueBranches.values.toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Bar Area
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search branch, location or area',
                      hintStyle:
                          TextStyle(color: Color(0xFF98A2B3), fontSize: 14),
                      prefixIcon:
                          Icon(Icons.search_rounded, color: Color(0xFF667085)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon:
                      const Icon(Icons.tune_rounded, color: Color(0xFF09202D)),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),

        // Expanded List Area
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Stack(
              children: [
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _branches.isEmpty
                        ? const Center(
                            child: Text("No live queue locations found."))
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                                16, 20, 16, 100), // padding for FAB
                            itemCount: _branches.length,
                            itemBuilder: (context, index) {
                              final branch = _branches[index];
                              final isSelected = _selectedBranchIndex == index;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedBranchIndex = index;
                                  });
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => LiveQueueScreen(
                                          branchId: branch['id'] ??
                                              '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851'),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFFFF7A00)
                                          : const Color(0xFFEAECF0),
                                      width: isSelected ? 1.5 : 1.0,
                                    ),
                                    boxShadow: [
                                      if (isSelected)
                                        BoxShadow(
                                          color: const Color(0xFFFF7A00)
                                              .withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Image
                                   /*   ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                          branch['image'],
                                          width: 80,
                                          height: 80,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) =>
                                                  Container(
                                            width: 80,
                                            height: 80,
                                            color: Colors.grey[200],
                                            child: const Icon(
                                                Icons.storefront_rounded,
                                                color: Colors.grey),
                                          ),
                                        ),
                                      ),*/

                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFFFFF7EE),
                                              Color(0xFFFFEAD5),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                              color:
                                              const Color(0xFFFF7A00).withValues(alpha: 0.3)),
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.storefront_rounded,
                                            color: Color(0xFFFF7A00),
                                            size: 30,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      // Details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              branch['name'],
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF09202D),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              branch['address'],
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF667085),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                const Icon(Icons.circle,
                                                    size: 8,
                                                    color: Color(0xFF27AE60)),
                                                const SizedBox(width: 4),
                                                Text(
                                                  branch['isAvailable']
                                                      ? 'Live Queue Available'
                                                      : 'Queue Unavailable',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color: branch['isAvailable']
                                                        ? const Color(
                                                            0xFF27AE60)
                                                        : Colors.red,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                _buildInfoChip(
                                                  icon: Icons
                                                      .table_restaurant_outlined,
                                                  label:
                                                      '${branch['tables']} Tables',
                                                  color:
                                                      const Color(0xFF27AE60),
                                                  bgColor:
                                                      const Color(0xFFEAF7ED),
                                                ),
                                                const SizedBox(width: 8),
                                                _buildInfoChip(
                                                  icon: Icons.groups_outlined,
                                                  label:
                                                      '${branch['waiting']} Waiting',
                                                  color:
                                                      const Color(0xFF09202D),
                                                  bgColor:
                                                      const Color(0xFFF2F4F7),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Arrow
                                      const Center(
                                        child: Padding(
                                          padding: EdgeInsets.only(top: 30),
                                          child: Icon(
                                              Icons.chevron_right_rounded,
                                              color: Color(0xFF09202D)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(
      {required IconData icon,
      required String label,
      required Color color,
      required Color bgColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
