import 'package:flutter/material.dart';
import '../models/queue_item_model.dart';
import '../services/app_state.dart';
import '../widgets/tabzivo_logo.dart';

class LiveQueueScreen extends StatefulWidget {
  final String branchId;
  const LiveQueueScreen({
    super.key,
    this.branchId = '11fa80f5-c3a1-41d5-9f6c-d4cd123fe851',
  });

  @override
  State<LiveQueueScreen> createState() => _LiveQueueScreenState();
}

class _LiveQueueScreenState extends State<LiveQueueScreen> {
  String _selectedTab = 'Live Queue';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final branchId = widget.branchId;
    await AppState().loadRestaurantTables(branchId);
    await AppState().fetchLiveQueue(branchId);
  }

  final List<Map<String, dynamic>> _restaurantTables = [
    {
      'number': 'T1',
      'seats': '4 Seater',
      'status': 'Occupied',
      'token': 'T024',
      'color': Color(0xFFFF7A00)
    },
    {
      'number': 'T2',
      'seats': '2 Seater',
      'status': 'Available',
      'token': '-',
      'color': Color(0xFF27AE60)
    },
    {
      'number': 'T3',
      'seats': '4 Seater',
      'status': 'Occupied',
      'token': 'T025',
      'color': Color(0xFFFF7A00)
    },
    {
      'number': 'T4',
      'seats': '6 Seater',
      'status': 'Occupied',
      'token': 'T026',
      'color': Color(0xFFFF7A00)
    },
    {
      'number': 'T5',
      'seats': '4 Seater',
      'status': 'Reserved',
      'token': 'T028',
      'color': Color(0xFF1570EF)
    },
    {
      'number': 'T6',
      'seats': '2 Seater',
      'status': 'Available',
      'token': '-',
      'color': Color(0xFF27AE60)
    },
    {
      'number': 'T7',
      'seats': '4 Seater',
      'status': 'Occupied',
      'token': 'T027',
      'color': Color(0xFFFF7A00)
    },
    {
      'number': 'T8',
      'seats': '8 Seater',
      'status': 'Occupied',
      'token': 'T029',
      'color': Color(0xFFFF7A00)
    },
    {
      'number': 'T9',
      'seats': '4 Seater',
      'status': 'Occupied',
      'token': 'T023',
      'color': Color(0xFFFF7A00)
    },
    {
      'number': 'T10',
      'seats': '6 Seater',
      'status': 'Occupied',
      'token': 'T022',
      'color': Color(0xFFFF7A00)
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppState();

    return ListenableBuilder(
      listenable: appState,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF09202D),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const TabzivoLogoHeader(
              isHeaderSmall: true,
              subtitle: 'Live Queue & Table Status',
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top Segmented Tabs Row
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTopTab(
                          title: 'Live Queue',
                          icon: Icons.groups_outlined,
                          isSelected: _selectedTab == 'Live Queue',
                        ),
                      ),
                      const SizedBox(width: 8),
                     /* Expanded(
                        child: _buildTopTab(
                          title: 'Table Status',
                          icon: Icons.table_restaurant_outlined,
                          isSelected: _selectedTab == 'Table Status',
                        ),
                      ),
                      const SizedBox(width: 8),*/
                      Expanded(
                        child: _buildTopTab(
                          title: 'Today Bookings',
                          icon: Icons.event_available_outlined,
                          isSelected: _selectedTab == 'Today Bookings',
                        ),
                      ),
                    ],
                  ),
                ),

                // Dynamic Body Content based on selected tab
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: _buildDynamicTabContent(appState),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDynamicTabContent(AppState appState) {
  /*  if (_selectedTab == 'Table Status') {
      return _buildTableStatusView(appState);
    } else*/ if (_selectedTab == 'Today Bookings') {
      return _buildTodayBookingsView(appState);
    } else {
      return _buildLiveQueueView(appState);
    }
  }

  // 1. Live Queue View Content
  Widget _buildLiveQueueView(AppState appState) {
    final queueList = appState.queueList;
    final nowServingToken = appState.nowServingToken;
    final inQueueCount = appState.inQueueCount;

    return Column(
      children: [
        // Status Summary Banner Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              // Left Green Now Serving Box
              Expanded(
                flex: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E8E3E), Color(0xFF137333)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.room_service_outlined,
                              color: Colors.white, size: 20),
                          SizedBox(width: 6),
                          Text(
                            'Now Serving',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        nowServingToken,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Right Section: At Table & Available
              Expanded(
                flex: 7,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text(
                          'At Table',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF09202D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.table_restaurant_outlined,
                                color: Color(0xFF27AE60), size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${appState.occupiedTablesCount} Tables',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF27AE60),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                        width: 1, height: 40, color: const Color(0xFFEAECF0)),
                    Column(
                      children: [
                        const Text(
                          'Available',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF09202D),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.table_restaurant_outlined,
                                color: Color(0xFF27AE60), size: 18),
                            const SizedBox(width: 4),
                            Text(
                              '${appState.availableTablesCount} Tables',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF27AE60),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Main Live Queue Table Container
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              // Table Header Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.groups_outlined,
                          color: Color(0xFF09202D), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Live Queue',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF09202D),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'Last Updated: ${_formatTime(TimeOfDay.now())}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF667085),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded,
                            color: Color(0xFF27AE60), size: 18),
                        onPressed: () {
                          setState(() {});
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Table Columns Header
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Expanded(
                        flex: 2,
                        child: Text('Token',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF475467)))),
                    Expanded(
                        flex: 2,
                        child: Text('Guests',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: Color(0xFF475467)))),
                    Expanded(
                        flex: 4,
                        child: Center(
                            child: Text('Status',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Color(0xFF475467))))),
                    Expanded(
                        flex: 3,
                        child: Align(
                            alignment: Alignment.centerRight,
                            child: Text('Est. Wait',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Color(0xFF475467))))),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Queue Rows
              ...queueList.map((item) => _buildQueueRow(item)),

              const SizedBox(height: 18),
              const Divider(color: Color(0xFFEAECF0), thickness: 1),
              const SizedBox(height: 12),

              // Summary Stats Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryStat(
                    icon: Icons.groups_outlined,
                    number: '$inQueueCount',
                    label: 'In Queue',
                    color: const Color(0xFF1570EF),
                  ),
                  Container(
                      width: 1, height: 35, color: const Color(0xFFEAECF0)),
                  _buildSummaryStat(
                    icon: Icons.table_restaurant_outlined,
                    number: '${appState.occupiedTablesCount}',
                    label: 'Tables Occupied',
                    color: const Color(0xFFFF7A00),
                  ),
                  Container(
                      width: 1, height: 35, color: const Color(0xFFEAECF0)),
                  _buildSummaryStat(
                    icon: Icons.table_restaurant_outlined,
                    number: '${appState.availableTablesCount}',
                    label: 'Tables Available',
                    color: const Color(0xFF27AE60),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // 2. Table Status View Content (Grid of Restaurant Tables)
  Widget _buildTableStatusView(AppState appState) {
    final tables = appState.tablesList;
    final totalCount = tables.isNotEmpty ? tables.length : 10;

    return Column(
      children: [
        // Summary Header Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryStat(
                icon: Icons.table_restaurant_outlined,
                number: '$totalCount',
                label: 'Total Tables',
                color: const Color(0xFF09202D),
              ),
              Container(width: 1, height: 35, color: const Color(0xFFEAECF0)),
              _buildSummaryStat(
                icon: Icons.table_restaurant_outlined,
                number: '${appState.occupiedTablesCount}',
                label: 'Occupied',
                color: const Color(0xFFFF7A00),
              ),
              Container(width: 1, height: 35, color: const Color(0xFFEAECF0)),
              _buildSummaryStat(
                icon: Icons.table_restaurant_outlined,
                number: '${appState.availableTablesCount}',
                label: 'Available',
                color: const Color(0xFF27AE60),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Grid View of Restaurant Tables
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Restaurant Floor Plan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF09202D),
                ),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.35,
                ),
                itemCount: tables.isNotEmpty ? tables.length : 6,
                itemBuilder: (context, index) {
                  final String number;
                  final String seats;
                  final String status;
                  final Color statusColor;
                  final String section;

                  if (tables.isNotEmpty) {
                    final table = tables[index];
                    number = table.tableNumber;
                    seats = '${table.capacity} Seater';
                    final isAvail = table.status == 'available';
                    status = isAvail ? 'Available' : 'Occupied';
                    statusColor = isAvail
                        ? const Color(0xFF27AE60)
                        : const Color(0xFFFF7A00);
                    section = table.sectionName;
                  } else {
                    number = 'Table ${index + 1}';
                    seats = '4 Seater';
                    status = 'Available';
                    statusColor = const Color(0xFF27AE60);
                    section = 'Main Dining';
                  }

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: statusColor.withValues(alpha: 0.4),
                          width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              number,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF09202D),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.event_seat_outlined,
                                size: 14, color: Color(0xFF667085)),
                            const SizedBox(width: 4),
                            Text(
                              seats,
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF667085)),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 14, color: Color(0xFF09202D)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                section,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF09202D),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 3. Today Bookings View Content
  Widget _buildTodayBookingsView(AppState appState) {
    final queueList = appState.queueList;

    return Column(
      children: [
        // Summary Header Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.event_available_outlined,
                  color: Color(0xFFFF7A00), size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Bookings Overview",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF09202D),
                      ),
                    ),
                    Text(
                      '${queueList.length} Reservations registered for today.',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF667085)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List of Today's Bookings
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Active Today Bookings",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF09202D),
                ),
              ),
              const SizedBox(height: 14),
              ...queueList.map((item) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: const Color(0xFFEAECF0), width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2)),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: item.status == QueueStatus.nowServing
                                    ? const Color(0xFF27AE60)
                                        .withValues(alpha: 0.15)
                                    : const Color(0xFFFF7A00)
                                        .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                item.tokenNumber,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: item.status == QueueStatus.nowServing
                                      ? const Color(0xFF1E8E3E)
                                      : const Color(0xFFFF7A00),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.guests} Guests',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF09202D),
                                  ),
                                ),
                                Text(
                                  'Est. Wait: ${item.estimatedWait}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF667085),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        _buildStatusBadge(item.status),
                      ],
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildTopTab({
    required String title,
    required IconData icon,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFFFF7A00), Color(0xFFFF5500)],
                )
              : null,
          color: isSelected ? null : Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : const Color(0xFF09202D),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : const Color(0xFF09202D),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueRow(QueueItemModel item) {
    bool isNowServing = item.status == QueueStatus.nowServing;
    bool isNext = item.status == QueueStatus.next;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: isNowServing
            ? const Color(0xFFEAF7ED)
            : (isNext ? const Color(0xFFFFF8EE) : Colors.transparent),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Token Box
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              decoration: BoxDecoration(
                color: isNowServing
                    ? const Color(0xFF27AE60).withValues(alpha: 0.2)
                    : const Color(0xFFF2F4F7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.tokenNumber,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isNowServing
                      ? const Color(0xFF1E8E3E)
                      : const Color(0xFF09202D),
                ),
              ),
            ),
          ),

          // Guests
          Expanded(
            flex: 2,
            child: Row(
              children: [
                const Icon(Icons.person_outline_rounded,
                    size: 16, color: Color(0xFF667085)),
                const SizedBox(width: 4),
                Text(
                  '${item.guests}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF09202D),
                  ),
                ),
              ],
            ),
          ),

          // Status Badge
          Expanded(
            flex: 4,
            child: Center(
              child: _buildStatusBadge(item.status),
            ),
          ),

          // Est. Wait
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                item.estimatedWait,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF09202D),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(QueueStatus status) {
    switch (status) {
      case QueueStatus.nowServing:
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF27AE60),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.room_service_outlined, color: Colors.white, size: 14),
              SizedBox(width: 4),
              Text(
                'Now Serving',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      case QueueStatus.next:
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7EE),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFF7A00), width: 1.2),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.keyboard_double_arrow_right_rounded,
                  color: Color(0xFFFF7A00), size: 14),
              SizedBox(width: 2),
              Text(
                'Next',
                style: TextStyle(
                  color: Color(0xFFFF7A00),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      case QueueStatus.waiting:
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F8FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF1570EF), width: 1.2),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.access_time_rounded,
                  color: Color(0xFF1570EF), size: 14),
              SizedBox(width: 4),
              Text(
                'Waiting',
                style: TextStyle(
                  color: Color(0xFF1570EF),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildSummaryStat({
    required IconData icon,
    required String number,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              number,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF09202D),
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF667085),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatTime(TimeOfDay tod) {
    final hour = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final minute = tod.minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }
}
