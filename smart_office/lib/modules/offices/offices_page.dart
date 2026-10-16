import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../api/api_client.dart';
import '../../app/theme.dart';
import '../../office/office_doc.dart';
import '../../services/auth_service.dart';
import '../../services/office_api.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/plan_usage.dart';
import '../account/account_page.dart';
import '../office/office_page.dart';

/// "My Offices": everything this account has saved, on the website or in the app.
class OfficesPage extends StatefulWidget {
  const OfficesPage({super.key});

  @override
  State<OfficesPage> createState() => _OfficesPageState();
}

class _OfficesPageState extends State<OfficesPage> {
  final _auth = Get.find<AuthService>();
  final _officeApi = Get.find<OfficeApi>();
  List<OfficeSummary>? _offices;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await _officeApi.list();
      _auth.refresh().catchError((_) {}); // usage may have changed on the website
      if (mounted) {
        setState(() {
          _offices = list;
          _error = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _open(String id) async {
    try {
      final loaded = await BusyOverlay.run(() => _officeApi.get(id), label: 'Opening…');
      await Get.to(() => OfficePage(office: loaded.office, serverUpdatedAt: loaded.serverUpdatedAt));
    } on ApiException catch (e) {
      showMessage(e.message, error: true);
    }
    _load();
  }

  Future<void> _create() async {
    final name = await textInputDialog('New Office', initial: 'My Office', action: 'Create');
    if (name == null) return;
    final office = newOffice(name.isEmpty ? 'My Office' : name);
    await Get.to(() => OfficePage(office: office, serverUpdatedAt: null, isNew: true));
    _load();
  }

  Future<void> _delete(OfficeSummary o) async {
    final ok = await confirmDialog(
      'Delete Office?',
      'Delete "${o.name}" and everything in it? This also removes it from the website and cannot be undone.',
    );
    if (!ok) return;
    try {
      final plan = await _officeApi.delete(o.id);
      _auth.updatePlan(plan);
      showMessage('Office deleted.');
    } on ApiException catch (e) {
      showMessage(e.message, error: true);
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final offices = _offices;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Offices'),
        actions: [
          IconButton(
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () async {
              await Get.to(() => const AccountPage());
              _load();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: _create, icon: const Icon(Icons.add), label: const Text('New Office')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Obx(() {
              final u = _auth.user.value;
              if (u == null) return const SizedBox.shrink();
              return Column(
                children: [
                  if (u.mustChangePassword)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        color: const Color(0xFFFBF1DD),
                        child: ListTile(
                          leading: const Icon(Icons.lock_reset, color: Color(0xFF7A5A16)),
                          title: const Text('Please choose a new password'),
                          subtitle: const Text('Your password was reset by an administrator.'),
                          onTap: () => Get.to(() => const AccountPage()),
                        ),
                      ),
                    ),
                  PlanUsageCard(plan: u.plan, compact: true),
                ],
              );
            }),
            const SizedBox(height: 16),
            if (_error != null)
              _Notice(
                icon: Icons.cloud_off_outlined,
                text: _error!,
                action: TextButton(onPressed: _load, child: const Text('Try again')),
              )
            else if (offices == null)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (offices.isEmpty)
              const _Notice(
                icon: Icons.folder_open_outlined,
                text:
                    'No Offices yet. An Office holds your notes, designs and meeting minutes, '
                    'and appears here and on the Smart Office website.',
              )
            else
              ...offices.map(
                (o) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
                        child: const Icon(Icons.business_center_outlined, color: AppColors.green),
                      ),
                      title: Text(o.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${o.itemCount} item${o.itemCount == 1 ? '' : 's'} · ${formatBytes(o.sizeBytes)} · ${DateFormat.yMMMd().format(o.updatedAt)}',
                      ),
                      onTap: () => _open(o.id),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'delete') _delete(o);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete Office', style: TextStyle(color: AppColors.danger)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Icon(icon, size: 48, color: AppColors.leaf),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
          ?action,
        ],
      ),
    );
  }
}
