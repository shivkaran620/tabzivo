import 'package:flutter/material.dart';
import '../repositories/order_repository.dart';
import '../services/session_manager.dart';
import '../widgets/tabzivo_logo.dart';
import 'review_screen.dart';

class OrdersListScreen extends StatefulWidget {
  final String branchId;

  const OrdersListScreen({
    super.key,
    this.branchId = '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
  });

  @override
  State<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends State<OrdersListScreen> {
  bool _isLoading = true;
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = await SessionManager().getUserSession();
      final customerId = user?.id ?? '70877e25-1447-41f7-8c54-8c9e8d1f8f66';
      final email = user?.email ?? 'developer@gmail.com';

      final orders = await OrderRepositoryImpl().getCustomerOrders(
        branchId: widget.branchId,
        customerId: customerId,
        email: email,
      );

      if (mounted) {
        setState(() {
          _orders = orders;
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
          subtitle: 'Order History',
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
                'My Dining Orders',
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
                    : _orders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 48,
                                  color: Color(0xFF667085),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No past orders found.',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF09202D)),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Your food orders will appear here.',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0xFF667085)),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _fetchOrders,
                            color: const Color(0xFFFF7A00),
                            child: ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _orders.length,
                              itemBuilder: (context, index) {
                                final order =
                                    _orders[index] as Map<String, dynamic>;
                                return _buildOrderCard(order);
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final orderId = order['id'] as String? ?? 'ORD-001';
    final table = order['table'] as String? ?? 'Table 1';
    final amount = (order['amount'] as num?)?.toDouble() ?? 52.5;
    final status = order['status'] as String? ?? 'submitted';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAECF0), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #$orderId',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF09202D),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7EE),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFF7A00)),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF7A00),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFEAECF0)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Table: $table',
                style: const TextStyle(fontSize: 13, color: Color(0xFF667085)),
              ),
              Text(
                'Total: ₹${amount.toInt()}',
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF09202D)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ReviewScreen(
                      orderId: orderId,
                      branchId: widget.branchId,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.star_rate_rounded,
                  color: Color(0xFFFF7A00), size: 16),
              label: const Text(
                'Write Order Review',
                style: TextStyle(
                    color: Color(0xFFFF7A00),
                    fontSize: 13,
                    fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFF7A00), width: 1.2),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
