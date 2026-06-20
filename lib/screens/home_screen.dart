import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:portotrack/models/asset_model.dart';
import 'package:portotrack/models/user_model.dart';
import 'package:portotrack/services/asset_service.dart';
import 'package:portotrack/services/auth_service.dart';
import 'package:portotrack/screens/add_transaction_screen.dart';
import 'package:portotrack/screens/asset_detail_screen.dart';
import 'package:portotrack/screens/transaction_list_screen.dart';
import 'package:portotrack/screens/journal_list_screen.dart';
import 'package:portotrack/screens/login_screen.dart';
import 'package:portotrack/utils/constants.dart';
import 'package:portotrack/widgets/asset_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final AuthService _authService = AuthService();
  UserModel? _userProfile;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final profile = await _authService.getUserProfile();
    if (mounted) {
      setState(() {
        _userProfile = profile;
      });
    }
  }

  void _logout() async {
    await _authService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _DashboardTab(userProfile: _userProfile),
      const TransactionListScreen(embedded: true),
      const SizedBox.shrink(), // Placeholder untuk tombol tengah (+)
      const JournalListScreen(embedded: true),
      _ProfileTab(userProfile: _userProfile, onLogout: _logout),
    ];

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      body: screens[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
          );
        },
        backgroundColor: AppTheme.accentTeal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: AppTheme.cardBg,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                Icons.home_outlined,
                color: _currentIndex == 0 ? AppTheme.accentTeal : Colors.grey,
              ),
              onPressed: () => setState(() => _currentIndex = 0),
            ),
            IconButton(
              icon: Icon(
                Icons.receipt_long_outlined,
                color: _currentIndex == 1 ? AppTheme.accentTeal : Colors.grey,
              ),
              onPressed: () => setState(() => _currentIndex = 1),
            ),
            const SizedBox(width: 48), // Spasi untuk FAB
            IconButton(
              icon: Icon(
                Icons.book_outlined,
                color: _currentIndex == 3 ? AppTheme.accentTeal : Colors.grey,
              ),
              onPressed: () => setState(() => _currentIndex = 3),
            ),
            IconButton(
              icon: Icon(
                Icons.person_outline,
                color: _currentIndex == 4 ? AppTheme.accentTeal : Colors.grey,
              ),
              onPressed: () => setState(() => _currentIndex = 4),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final UserModel? userProfile;
  final AssetService _assetService = AssetService();

  _DashboardTab({this.userProfile});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().getCurrentUser();
    if (user == null) return const SizedBox.shrink();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat Datang,',
                      style: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                    ),
                    Text(
                      userProfile?.displayName ?? 'Pengguna',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const CircleAvatar(
                  backgroundColor: AppTheme.cardBg,
                  child: Icon(Icons.person, color: AppTheme.accentTeal),
                ),
              ],
            ),
            const SizedBox(height: 24),
            StreamBuilder<List<AssetModel>>(
              stream: _assetService.getAssets(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final assets = snapshot.data ?? [];
                double totalInvestasi = 0;
                Map<String, double> platformTotals = {};
                
                for (var asset in assets) {
                  totalInvestasi += asset.totalInvested;
                  final p = asset.platform.toUpperCase();
                  platformTotals[p] = (platformTotals[p] ?? 0) + asset.totalInvested;
                }

                final formatter = NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: 'Rp ',
                  decimalDigits: 0,
                );

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Investasi Keseluruhan',
                        style: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatter.format(totalInvestasi),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Platform Breakdown
                      Text(
                        'Saldo per Aplikasi/Platform',
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      if (platformTotals.isEmpty)
                        Text('-', style: GoogleFonts.poppins(color: Colors.grey))
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: platformTotals.entries.map((e) {
                              return Container(
                                margin: const EdgeInsets.only(right: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: AppConstants.accentBlue.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: AppConstants.accentBlue.withOpacity(0.5)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.key,
                                      style: GoogleFonts.poppins(color: AppConstants.accentBlue, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatter.format(e.value),
                                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Aset Saya',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: StreamBuilder<List<AssetModel>>(
                stream: _assetService.getAssets(user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final assets = snapshot.data ?? [];

                  if (assets.isEmpty) {
                    return Center(
                      child: Text(
                        'Belum ada aset. Tambahkan transaksi pertama!',
                        style: GoogleFonts.poppins(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: assets.length,
                    itemBuilder: (context, index) {
                      final asset = assets[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AssetDetailScreen(asset: asset),
                            ),
                          );
                        },
                        child: AssetCard(asset: asset),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final UserModel? userProfile;
  final VoidCallback onLogout;

  const _ProfileTab({this.userProfile, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: AppTheme.cardBg,
              child: Icon(Icons.person, size: 50, color: AppTheme.accentTeal),
            ),
            const SizedBox(height: 16),
            Text(
              userProfile?.displayName ?? 'Pengguna',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              userProfile?.email ?? '',
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 16),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.white),
                label: Text(
                  'Logout',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withOpacity(0.8),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppTheme.cardBg,
                      title: Text('Logout', style: GoogleFonts.poppins(color: Colors.white)),
                      content: Text('Yakin ingin keluar?', style: GoogleFonts.poppins(color: Colors.grey)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onLogout();
                          },
                          child: Text('Logout', style: GoogleFonts.poppins(color: Colors.redAccent)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
