import 'package:dormly/controller/auto_refresh.dart';
import 'dart:async';
import 'dart:convert';
import 'package:dormly/app/app_theme.dart';
import 'package:dormly/constant/api_constants.dart';
import 'package:dormly/controller/auth_controller.dart';
import 'package:dormly/view/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic> stats = {};
  List<dynamic> owners = [];
  List<dynamic> hostels = [];
  List<dynamic> reports = [];
  bool isLoading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAll();
    _timer = Timer.periodic(AutoRefresh.interval, (_) async {
      await Future.wait(
          [_fetchStats(), _fetchOwners(), _fetchHostels(), _fetchReports()]);
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    await Future.wait(
        [_fetchStats(), _fetchOwners(), _fetchHostels(), _fetchReports()]);
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _fetchStats() async {
    try {
      final r = await http.get(Uri.parse('${ApiConstants.baseUrl}/admin/stats'));
      if (r.statusCode == 200) stats = jsonDecode(r.body);
    } catch (_) {}
  }

  Future<void> _fetchOwners() async {
    try {
      final r = await http.get(Uri.parse('${ApiConstants.baseUrl}/admin/users?role=owner'));
      if (r.statusCode == 200) owners = jsonDecode(r.body);
    } catch (_) {}
  }

  Future<void> _fetchHostels() async {
    try {
      final r = await http.get(Uri.parse('${ApiConstants.baseUrl}/admin/hostels'));
      if (r.statusCode == 200) hostels = jsonDecode(r.body);
    } catch (_) {}
  }

  Future<void> _fetchReports() async {
    try {
      final r = await http.get(Uri.parse('${ApiConstants.baseUrl}/admin/reports'));
      if (r.statusCode == 200) reports = jsonDecode(r.body);
    } catch (_) {}
  }

  Future<void> _resolveReport(String reportId) async {
    try {
      await http.patch(Uri.parse('${ApiConstants.baseUrl}/admin/reports/$reportId'));
      await _fetchReports();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _toggleOwnerVerify(String userId, bool current) async {
    try {
      await http.patch(
        Uri.parse('${ApiConstants.baseUrl}/admin/users/$userId/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'isVerified': !current}),
      );
      await _fetchOwners();
      setState(() {});
    } catch (_) {}
  }

  Future<void> _setHostelStatus(String hostelId, String status) async {
    try {
      await http.patch(
        Uri.parse('${ApiConstants.baseUrl}/admin/hostels/$hostelId/status'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      );
      await _fetchHostels();
      setState(() {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin Panel',
                          style: GoogleFonts.sora(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'Dormly Management',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {
                        AuthController.currentUser.value = null;
                        Get.offAll(() => const LoginScreen());
                      },
                      icon: Icon(Icons.logout_rounded,
                          color: theme.colorScheme.onSurface),
                    ),
                  ],
                ),
              ),

              if (isLoading)
                const Expanded(
                    child: Center(child: CircularProgressIndicator()))
              else ...[
                // Stats row
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      _statCard(context, 'Total Users',
                          '${stats['totalUsers'] ?? 0}', Icons.people_outline),
                      const SizedBox(width: 10),
                      _statCard(context, 'Owners',
                          '${stats['totalOwners'] ?? 0}', Icons.business_outlined),
                      const SizedBox(width: 10),
                      _statCard(context, 'Pending',
                          '${stats['pendingHostels'] ?? 0}',
                          Icons.pending_outlined,
                          color: const Color(0xFFF59E0B)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Tabs
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF111827)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: AppTheme.primaryGradient,
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelStyle: GoogleFonts.dmSans(
                          fontWeight: FontWeight.w700, fontSize: 14),
                      unselectedLabelStyle: GoogleFonts.dmSans(fontSize: 14),
                      labelColor: isDark
                          ? const Color(0xFF0C1327)
                          : Colors.white,
                      unselectedLabelColor: theme.textTheme.bodyLarge?.color,
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: 'Owners'),
                        Tab(text: 'Hostels'),
                        Tab(text: 'Reports'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildOwnersList(context, isDark),
                      _buildHostelsList(context, isDark),
                      _buildReportsList(context),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value,
      IconData icon, {Color? color}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                size: 20,
                color: color ??
                    (isDark
                        ? const Color(0xFF38BDF8)
                        : const Color(0xFF5695FE))),
            const SizedBox(height: 8),
            Text(value,
                style: GoogleFonts.sora(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                )),
            Text(label,
                style: GoogleFonts.dmSans(
                  fontSize: 11,
                  color: theme.textTheme.bodyLarge?.color,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsList(BuildContext context) {
    final theme = Theme.of(context);
    if (reports.isEmpty) {
      return Center(
          child: Text('No reports',
              style: GoogleFonts.dmSans(
                  color: theme.textTheme.bodyLarge?.color)));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      itemCount: reports.length,
      itemBuilder: (_, i) {
        final report = reports[i];
        final isOpen = report['status'] == 'Open';
        return Card(
          child: ListTile(
            title: Text('${report['hostelName']} · ${report['reason']}'),
            subtitle: Text(
                'By ${report['reporterName']}  ${report['details']}'),
            trailing: isOpen
                ? TextButton(
                    onPressed: () => _resolveReport(report['id']),
                    child: const Text('Resolve'),
                  )
                : const Text('Resolved'),
          ),
        );
      },
    );
  }

  Widget _buildOwnersList(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    if (owners.isEmpty) {
      return Center(
          child: Text('No owners found',
              style: GoogleFonts.dmSans(
                  color: theme.textTheme.bodyLarge?.color)));
    }
    return RefreshIndicator(
      onRefresh: _fetchAll,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: owners.length,
        itemBuilder: (_, i) {
          final owner = owners[i];
          final isVerified = owner['isVerified'] == true;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color:
                    isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark
                        ? const Color(0xFF162544)
                        : const Color(0xFFE0F2FE),
                  ),
                  child: const Icon(Icons.person_outline_rounded,
                      color: Color(0xFF38BDF8), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        owner['name'] ?? 'Owner',
                        style: GoogleFonts.sora(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        owner['email'] ?? '',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      if ((owner['verificationDoc'] ?? '').toString().isNotEmpty)
                        Text(
                          'Document: ${owner['verificationDoc']}',
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: const Color(0xFF38BDF8),
                          ),
                        ),
                      if (owner['hostelName'] != null &&
                          owner['hostelName'].toString().isNotEmpty)
                        Text(
                          owner['hostelName'],
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                        ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () =>
                      _toggleOwnerVerify(owner['id'], isVerified),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: isVerified
                          ? const Color(0xFF34D399)
                              .withValues(alpha: isDark ? 0.15 : 0.1)
                          : const Color(0xFFF59E0B)
                              .withValues(alpha: isDark ? 0.15 : 0.1),
                      border: Border.all(
                        color: isVerified
                            ? const Color(0xFF34D399)
                                .withValues(alpha: 0.4)
                            : const Color(0xFFF59E0B)
                                .withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      isVerified ? 'Verified' : 'Verify',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isVerified
                            ? const Color(0xFF34D399)
                            : const Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHostelsList(BuildContext context, bool isDark) {
    final theme = Theme.of(context);
    if (hostels.isEmpty) {
      return Center(
          child: Text('No hostels found',
              style: GoogleFonts.dmSans(
                  color: theme.textTheme.bodyLarge?.color)));
    }
    return RefreshIndicator(
      onRefresh: _fetchAll,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        itemCount: hostels.length,
        itemBuilder: (_, i) {
          final hostel = hostels[i];
          final status = hostel['status'] ?? '';
          final isLive = status == 'Live';
          final isPending = status == 'Pending approval';

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color:
                    isDark ? const Color(0xFF1E283F) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hostel['name'] ?? 'Hostel',
                            style: GoogleFonts.sora(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${hostel['area']}, ${hostel['city']} · ${hostel['genderType']}',
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: theme.textTheme.bodyLarge?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: isLive
                            ? const Color(0xFF34D399)
                                .withValues(alpha: 0.12)
                            : isPending
                                ? const Color(0xFFF59E0B)
                                    .withValues(alpha: 0.12)
                                : const Color(0xFFEF4444)
                                    .withValues(alpha: 0.12),
                        border: Border.all(
                          color: isLive
                              ? const Color(0xFF34D399).withValues(alpha: 0.4)
                              : isPending
                                  ? const Color(0xFFF59E0B)
                                      .withValues(alpha: 0.4)
                                  : const Color(0xFFEF4444)
                                      .withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        status,
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isLive
                              ? const Color(0xFF34D399)
                              : isPending
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFEF4444),
                        ),
                      ),
                    ),
                  ],
                ),
                if (!isLive) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              _setHostelStatus(hostel['id'], 'Live'),
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: AppTheme.primaryGradient,
                            ),
                            child: Center(
                              child: Text('Approve',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? const Color(0xFF0C1327)
                                        : Colors.white,
                                  )),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              _setHostelStatus(hostel['id'], 'Rejected'),
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: const Color(0xFFEF4444)
                                      .withValues(alpha: 0.5)),
                              color: const Color(0xFFEF4444)
                                  .withValues(alpha: isDark ? 0.1 : 0.05),
                            ),
                            child: Center(
                              child: Text('Reject',
                                  style: GoogleFonts.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFEF4444),
                                  )),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (isLive) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () =>
                        _setHostelStatus(hostel['id'], 'Suspended'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFEF4444)
                                .withValues(alpha: 0.4)),
                        color: const Color(0xFFEF4444)
                            .withValues(alpha: isDark ? 0.08 : 0.04),
                      ),
                      child: Center(
                        child: Text('Suspend',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFEF4444),
                            )),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
