import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/sun_card.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/dashboard_controller.dart';
import 'settings_view.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop =
            constraints.maxWidth > 800; // Define desktop breakpoint

        return Scaffold(
          backgroundColor: Color(0xFFF4F7FE),
          body: Row(
            children: [
              if (isDesktop) _buildDesktopSidebar(context),
              Expanded(
                child: Column(
                  children: [
                    if (isDesktop)
                      _buildTopHeader(context, withMenu: false)
                    else
                      _buildTopHeader(context, withMenu: true),
                    Expanded(
                      child: Obx(() {
                        switch (controller.selectedIndex.value) {
                          case 0:
                            return _buildDashboardContent(context);
                          case 3:
                            return SettingsView();
                          default:
                            return Center(child: Text("Page en construction"));
                        }
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : _buildMobileBottomBar(),
          // Remove default drawer as we handle sidebar manually for desktop
          // drawer: isDesktop ? null : _buildMobileDrawer(),
        );
      },
    );
  }

  // --- WIDGETS ---

  Widget _buildTopHeader(BuildContext context, {required bool withMenu}) {
    final authController = Get.find<AuthController>();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.white,
      child: Row(
        children: [
          // On mobile, we might want a logo or menu icon here if we had a drawer
          if (withMenu) ...[
            Text(
              "SUNSPACE",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            Spacer(),
          ],

          if (!withMenu) ...[
            // Desktop Search bar
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Color(0xFFF4F7FE),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Rechercher...",
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: Colors.grey),
                  ),
                ),
              ),
            ),
            SizedBox(width: 24),
          ],

          IconButton(
            icon: Icon(Icons.notifications_none, color: Colors.black87),
            onPressed: () {},
          ),
          SizedBox(width: 16),
          Obx(() {
            final name = authController.displayName;
            return Row(
              children: [
                if (!withMenu)
                  Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                if (!withMenu) SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: AppColors.primary.withAlpha(31),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: TextStyle(color: AppColors.primary),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(BuildContext context) {
    return Container(
      width: 270,
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "S",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "SUNSPACE",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "Dashboard",
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Divider(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSidebarItem(0, "Tableau de bord", Icons.grid_view),

                SizedBox(height: 16),
                Text(
                  "GESTION",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                _buildSidebarItem(1, "Espaces", Icons.business),
                _buildSidebarItem(2, "Équipements", Icons.build),
                _buildSidebarItem(
                  4,
                  "Réservations",
                  Icons.calendar_today,
                ), // Index > 3 not on mobile nav

                SizedBox(height: 16),
                Text(
                  "APPRENTISSAGE",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildSidebarItem(5, "Cours", Icons.book),

                SizedBox(height: 16),
                Text(
                  "ADMINISTRATION",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                _buildSidebarItem(3, "Paramètres", Icons.settings_outlined),
              ],
            ),
          ),
          // Footer
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey[200],
                      child: Icon(Icons.person, color: Colors.grey),
                    ),
                    title: Obx(
                      () => Text(
                        Get.find<AuthController>().displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    subtitle: Text(
                      "admin@sunspace.app",
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                  InkWell(
                    onTap: () => Get.find<AuthController>().logout(),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.red.withOpacity(0.1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            "Déconnexion",
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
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
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, String title, IconData icon) {
    return Obx(() {
      final isSelected = controller.selectedIndex.value == index;
      return Container(
        margin: EdgeInsets.only(bottom: 4),
        child: ListTile(
          onTap: () => controller.changeTabIndex(index),
          selected: isSelected,
          selectedTileColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          leading: Icon(icon, color: isSelected ? Colors.white : Colors.grey),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[700],
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildMobileBottomBar() {
    return Obx(
      () => BottomNavigationBar(
        currentIndex: controller.selectedIndex.value > 3
            ? 0
            : controller.selectedIndex.value, // Safety check
        onTap: controller.changeTabIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'Tableau',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Espaces'),
          BottomNavigationBarItem(icon: Icon(Icons.build), label: 'Equip.'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Paramètres',
          ),
        ],
      ),
    );
  }

  // Reuse existing dashboard content logic
  Widget _buildDashboardContent(BuildContext context) {
    final authController = Get.find<AuthController>();
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final name = authController.displayName.isNotEmpty
                ? authController.displayName
                : 'Utilisateur';
            return Text(
              'Bienvenue, $name !',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            );
          }),
          SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              // Reuse stat cards logic
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  SizedBox(
                    width: isWide
                        ? (constraints.maxWidth - 32) / 3
                        : constraints.maxWidth,
                    child: _statCard(
                      'Revenu ce mois',
                      '\$8,432.50',
                      '+18%',
                      Icons.attach_money,
                      Colors.green,
                    ),
                  ),
                  SizedBox(
                    width: isWide
                        ? (constraints.maxWidth - 32) / 3
                        : constraints.maxWidth,
                    child: _statCard(
                      'Taux d\'occupation',
                      '87%',
                      '+5%',
                      Icons.bar_chart,
                      Colors.blue,
                    ),
                  ),
                  SizedBox(
                    width: isWide
                        ? (constraints.maxWidth - 32) / 3
                        : constraints.maxWidth,
                    child: _statCard(
                      'Nouveaux inscrits',
                      '24',
                      '+12%',
                      Icons.person_add,
                      Colors.orange,
                    ),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 24),
          Text(
            'Actions rapides',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width > 700 ? 4 : 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              _quickActionCard(Icons.business, 'Nouvel espace', () {}),
              _quickActionCard(Icons.book, 'Nouveau cours', () {}),
              _quickActionCard(Icons.people, 'Utilisateurs', () {}),
              _quickActionCard(Icons.analytics, 'Analytiques', () {}),
            ],
          ),
          SizedBox(height: 24),
          Text(
            'Activités récentes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          _recentActivities(),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    String percent,
    IconData icon,
    Color accent,
  ) {
    return SunCard(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withAlpha(31),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey[700])),
                SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 2),
                Text(
                  percent,
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickActionCard(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey[100],
              child: Icon(icon, color: Colors.black87),
            ),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentActivities() {
    return SunCard(
      padding: EdgeInsets.all(12),
      child: Column(
        children: List.generate(
          4,
          (index) => ListTile(
            leading: Icon(Icons.history, color: Colors.grey[700]),
            title: Text('Réservation #${1024 + index}'),
            subtitle: Text('Il y a ${index + 1} jours'),
            trailing: Icon(Icons.chevron_right),
          ),
        ),
      ),
    );
  }
}
