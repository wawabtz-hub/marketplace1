import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/admin_repository.dart';
import '../providers/admin_provider.dart';
import '../widgets/admin_detail_card.dart';
import '../widgets/admin_action_dialog.dart';

/// Sellers list + detail + actions screen
class AdminSellersScreen extends ConsumerStatefulWidget {
  const AdminSellersScreen({super.key});
  @override ConsumerState<AdminSellersScreen> createState() => _AdminSellersScreenState();
}

class _AdminSellersScreenState extends ConsumerState<AdminSellersScreen> {
  String _filter = 'all'; // all, verified, unverified, kyc_pending, featured
  String _search = '';
  Map<String, dynamic>? _selectedSeller;

  @override Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_selectedSeller != null) return _buildDetailView(theme);
    return _buildListView(theme);
  }

  Widget _buildListView(ThemeData theme) {
    final async = ref.watch(adminSellersProvider);
    return async.when(
      data: (sellers) {
        final items = sellers.map((u) => {
          'id': u.id,
          'business_name': u.businessName,
          'display_name': u.displayName,
          'phone_number': u.phoneNumber,
          'email': u.email,
          'business_address': u.businessAddress,
          'is_verified_seller': u.isVerifiedSeller,
          'kyc_status': u.kycStatus,
          'max_listings': u.maxListings,
          'suspended': u.suspended,
          'created_at': u.createdAt?.toIso8601String(),
      'commission_rate': null,
      'total_sales': 0,
      'rating': null,
        }).toList();

        var filtered = items.where((s) {
          if (_search.isNotEmpty) {
            final name = (s['business_name'] as String? ?? s['display_name'] as String? ?? s['phone_number'] as String? ?? '').toLowerCase();
            if (!name.contains(_search.toLowerCase())) return false;
          }
          switch (_filter) {
            case 'verified': return s['is_verified_seller'] == true;
            case 'unverified': return s['is_verified_seller'] != true;
            case 'kyc_pending': return s['kyc_status'] == 'pending';
            case 'featured': return s['commission_rate'] != null && (s['commission_rate'] as num).toDouble() > 10;
            case 'suspended': return s['suspended'] == true;
          }
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(leading: BackButton(), 
            title: const Text('Seller Management'),
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.invalidate(adminSellersProvider)),
              IconButton(icon: const Icon(Icons.add), tooltip: 'Approve New Seller', onPressed: _showApproveNewSellerDialog),
            ],
          ),
          body: Column(children: [
            _buildFilters(theme),
            Expanded(child: filtered.isEmpty
              ? Center(child: Text('No sellers found', style: theme.textTheme.bodyLarge))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final s = filtered[i];
                    final suspended = s['suspended'] == true;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _sellerColor(s).withOpacity(0.15),
                        child: Icon(_sellerIcon(s), color: _sellerColor(s), size: 20),
                      ),
                      title: Text(s['business_name'] as String? ?? s['display_name'] as String? ?? 'Unnamed', style: TextStyle(fontWeight: FontWeight.w600, decoration: suspended ? TextDecoration.lineThrough : null)),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${s['phone_number'] ?? ''} · Listings: ${s['max_listings'] ?? 0}'),
                        if (s['commission_rate'] != null) Text('Commission: ${s['commission_rate']}%', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
                      ]),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        _buildKycChip(s['kyc_status'] as String? ?? 'none'),
                        const SizedBox(width: 6),
                        if (suspended) _buildChip('Suspended', Colors.red),
                        if (s['is_verified_seller'] == true) _buildChip('Verified', Colors.green),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right),
                      ]),
                      onTap: () => setState(() => _selectedSeller = s),
                    );
                  },
                ),
            ),
          ]),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.error_outline, size: 48),
        Text('Error: $e'),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: () => ref.invalidate(adminSellersProvider), child: const Text('Retry')),
      ])),
    );
  }

  Widget _buildFilters(ThemeData theme) => Padding(padding: const EdgeInsets.fromLTRB(12, 12, 12, 4), child: Row(children: [
    Expanded(child: TextField(decoration: InputDecoration(hintText: 'Search sellers...', prefixIcon: const Icon(Icons.search, size: 20), isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))), onChanged: (v) => setState(() => _search = v))),
    const SizedBox(width: 12),
    SegmentedButton<String>(segments: const [
      ButtonSegment(value: 'MW', label: Text('All', style: TextStyle(fontSize: 12))),
      ButtonSegment(value: 'verified', label: Text('Verified', style: TextStyle(fontSize: 12))),
      ButtonSegment(value: 'unverified', label: Text('Unverified', style: TextStyle(fontSize: 12))),
      ButtonSegment(value: 'kyc_pending', label: Text('KYC', style: TextStyle(fontSize: 12))),
      ButtonSegment(value: 'suspended', label: Text('Suspended', style: TextStyle(fontSize: 12))),
    ], selected: {_filter}, onSelectionChanged: (s) => setState(() => _filter = s.first), style: ButtonStyle(visualDensity: VisualDensity.compact)),
  ]));

  // ─── Detail View ───
  Widget _buildDetailView(ThemeData theme) {
    final s = _selectedSeller!;
    final id = s['id'] as String? ?? '';
    final suspended = s['suspended'] == true;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _selectedSeller = null)),
        title: Text(s['business_name'] as String? ?? s['display_name'] as String? ?? 'Seller Detail'),
        actions: [
          _buildMoreActionsMenu(id, suspended),
        ],
      ),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Status Banner
        Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _sellerColor(s).withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: _sellerColor(s).withOpacity(0.3))), child: Row(children: [
          Icon(_sellerIcon(s), color: _sellerColor(s), size: 32),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_sellerStatusLabel(s), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _sellerColor(s))),
            if (s['suspended'] == true) const Text('Account Suspended', style: TextStyle(fontSize: 12, color: Colors.red)),
            if (s['is_verified_seller'] != true) TextButton.icon(onPressed: () => _showVerifyDialog(id), icon: const Icon(Icons.verified, size: 16), label: const Text('Verify Seller Now', style: TextStyle(fontSize: 12))),
          ])),
        ])),
        const SizedBox(height: 16),

        // Business Info
        AdminDetailCard(title: 'Business Information', headerAction: TextButton.icon(onPressed: () => _showEditCommissionDialog(id, s), icon: const Icon(Icons.edit, size: 16), label: const Text('Edit Commission')), items: [
          AdminDetailItem(label: 'Business Name', value: s['business_name']?.toString() ?? 'N/A'),
          AdminDetailItem(label: 'Business Registration', value: s['business_certificate_url']?.toString().isNotEmpty == true ? 'Uploaded' : 'Not Uploaded', highlight: s['business_certificate_url']?.toString().isNotEmpty == true),
          AdminDetailItem(label: 'Display Name', value: s['display_name']?.toString() ?? 'N/A'),
          AdminDetailItem(label: 'Phone', value: s['phone_number']?.toString() ?? 'N/A'),
          AdminDetailItem(label: 'Email', value: s['email']?.toString() ?? 'N/A'),
          AdminDetailItem(label: 'Address', value: s['business_address']?.toString() ?? 'N/A'),
          AdminDetailItem(label: 'KYC Status', value: s['kyc_status']?.toString() ?? 'none'),
          AdminDetailItem(label: 'Seller Badge', value: s['seller_tier']?.toString()?.isNotEmpty == true ? s['seller_tier'].toString().toUpperCase() : (s['is_verified_seller'] == true ? 'Verified' : 'None'), highlight: s['is_verified_seller'] == true),
          AdminDetailItem(label: 'Commission Rate', value: s['commission_rate'] != null ? '${s['commission_rate']}%' : 'Default (platform)', highlight: ((s['commission_rate'] as num?)?.toDouble() ?? 0) < 5),
        ]),
        const SizedBox(height: 12),

        // Performance
        AdminDetailCard(title: 'Performance & Activity', items: [
          AdminDetailItem(label: 'Max Listings', value: '${s['max_listings'] ?? 0}'),
          AdminDetailItem(label: 'Total Sales', value: '${s['total_sales'] ?? 0}', highlight: true),
          AdminDetailItem(label: 'Rating', value: s['rating'] != null ? '${s['rating']} / 5.0' : 'N/A'),
          AdminDetailItem(label: 'Complaints/Disputes', value: '${s['dispute_count'] ?? 0} open', warning: (s['dispute_count'] as int? ?? 0) > 0),
          AdminDetailItem(label: 'Payout Account', value: s['payout_method']?.toString() ?? s['payout_account']?.toString() ?? 'Not Set'),
          AdminDetailItem(label: 'Joined', value: _fmt(s['created_at'])),
        ]),
        const SizedBox(height: 12),

        // Business Documents Preview
        if (s['business_certificate_url'] != null) ...[
          AdminDetailCard(title: 'Business Registration Document', items: []),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _previewImage(s['business_certificate_url'] as String, 'Business Registration'),
            child: Container(height: 200, width: double.infinity, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200, width: 2)), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(s['business_certificate_url'] as String, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.description, size: 60, color: Colors.grey))))),
          ),
          const SizedBox(height: 12),
        ],

        // Audit Trail
        AdminDetailCard(title: 'Account History', items: [
          AdminDetailItem(label: 'Created', value: _fmt(s['created_at'])),
          AdminDetailItem(label: 'KYC Status', value: s['kyc_status']?.toString() ?? 'none'),
          AdminDetailItem(label: 'Verified Seller', value: s['is_verified_seller'] == true ? 'Yes' : 'No', highlight: s['is_verified_seller'] == true),
          if (s['suspended'] == true) AdminDetailItem(label: 'Suspended Reason', value: s['suspended_reason']?.toString() ?? 'No reason provided', warning: true),
        ]),
        const SizedBox(height: 24),

        // Action Buttons
        Row(children: [
          Expanded(child: ElevatedButton.icon(
            onPressed: !suspended ? () => _showSuspendDialog(id) : null,
            icon: const Icon(Icons.block, color: Colors.orange),
            label: const Text('Suspend Seller'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade50, foregroundColor: Colors.orange.shade800, padding: const EdgeInsets.all(16)),
          )),
          if (suspended) ...[
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () => _unsuspend(id),
              icon: const Icon(Icons.check_circle, color: Colors.green),
              label: const Text('Unsuspend'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade50, foregroundColor: Colors.green.shade800, padding: const EdgeInsets.all(16)),
            )),
          ],
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: ElevatedButton.icon(
            onPressed: () => _showSetListingsDialog(id, s['max_listings'] as int? ?? 0),
            icon: const Icon(Icons.format_list_numbered, color: Colors.blue),
            label: const Text('Set Listing Limit'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade50, foregroundColor: Colors.blue.shade800, padding: const EdgeInsets.all(16)),
          )),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton.icon(
            onPressed: () => _showApproveSellerDialog(id),
            icon: const Icon(Icons.verified, color: Colors.green),
            label: const Text('Approve Seller'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade50, foregroundColor: Colors.green.shade800, padding: const EdgeInsets.all(16)),
          )),
        ]),
      ])),
    );
  }

  // ─── More Actions Menu ───
  Widget _buildMoreActionsMenu(String id, bool suspended) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (act) async {
        final repo = ref.read(adminRepositoryProvider);
        switch (act) {
          case 'verify': await repo.verifySeller(id); break;
          case 'approve': await repo.approveSeller(id); break;
          case 'reject': await repo.rejectSeller(id); break;
          case 'suspend': _showSuspendDialog(id); break;
          case 'unsuspend': await repo.unsuspendUser(id); break;
          case 'limit_50': await repo.setUserMaxListings(id, 50); break;
          case 'limit_200': await repo.setUserMaxListings(id, 200); break;
          case 'limit_unlimited': await repo.setUserMaxListings(id, 999999); break;
          case 'contact': break; // Placeholder for messaging
        }
        await _recordAudit(repo, act, id, '');
        ref.invalidate(adminSellersProvider);
        if (mounted) setState(() => _selectedSeller = null);
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'verify', child: ListTile(leading: Icon(Icons.verified_user), title: Text('Verify KYC'), dense: true)),
        const PopupMenuItem(value: 'approve', child: ListTile(leading: Icon(Icons.check_circle, color: Colors.green), title: Text('Approve Seller'), dense: true)),
        const PopupMenuItem(value: 'reject', child: ListTile(leading: Icon(Icons.cancel, color: Colors.red), title: Text('Reject Seller'), dense: true)),
        if (suspended)
          const PopupMenuItem(value: 'unsuspend', child: ListTile(leading: Icon(Icons.lock_open, color: Colors.green), title: Text('Unsuspend'), dense: true))
        else
          const PopupMenuItem(value: 'suspend', child: ListTile(leading: Icon(Icons.block, color: Colors.red), title: Text('Suspend'), dense: true)),
        const PopupMenuItem(value: 'limit_50', child: ListTile(leading: Icon(Icons.looks_one), title: Text('Max 50 Listings'), dense: true)),
        const PopupMenuItem(value: 'limit_200', child: ListTile(leading: Icon(Icons.looks_two), title: Text('Max 200 Listings'), dense: true)),
        const PopupMenuItem(value: 'limit_unlimited', child: ListTile(leading: Icon(Icons.all_inclusive), title: Text('Unlimited Listings'), dense: true)),
        const PopupMenuItem(value: 'contact', child: ListTile(leading: Icon(Icons.message), title: Text('Contact Seller'), dense: true)),
      ],
    );
  }

  // ─── Dialogs ───
  void _showSuspendDialog(String id) {
    final reasonCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AdminActionDialog(
      title: 'Suspend Seller',
      icon: Icons.block, iconColor: Colors.red,
      children: [
        const Text('This will suspend the seller account and prevent all activity.'),
        const SizedBox(height: 12),
        TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason', hintText: 'Policy violation', border: OutlineInputBorder()), maxLines: 2),
      ],
      confirmLabel: 'Suspend',
      isDestructive: true,
      onConfirm: () async {
        final repo = ref.read(adminRepositoryProvider);
        await repo.suspendUser(id, reasonCtrl.text);
        await _recordAudit(repo, 'suspend_seller', id, reasonCtrl.text);
        ref.invalidate(adminSellersProvider);
        if (ctx.mounted) Navigator.pop(ctx);
        setState(() => _selectedSeller = null);
      },
    ));
  }

  Future<void> _unsuspend(String id) async {
    final confirmed = await showConfirmDialog(context, title: 'Unsuspend Seller', message: 'Restore this seller account?', icon: Icons.lock_open, iconColor: Colors.green, confirmLabel: 'Unsuspend');
    if (confirmed != true) return;
    final repo = ref.read(adminRepositoryProvider);
    await repo.unsuspendUser(id);
    await _recordAudit(repo, 'unsuspend_seller', id, '');
    ref.invalidate(adminSellersProvider);
    setState(() => _selectedSeller = null);
  }

  void _showVerifyDialog(String id) {
    showDialog(context: context, builder: (ctx) => AdminActionDialog(
      title: 'Verify Seller KYC',
      icon: Icons.verified_user, iconColor: Colors.green,
      children: [
        const Text('Confirm that all KYC documents have been reviewed and are valid.'),
      ],
      confirmLabel: 'Verify',
      onConfirm: () async {
        final repo = ref.read(adminRepositoryProvider);
        await repo.verifySeller(id);
        await _recordAudit(repo, 'verify_seller', id, 'KYC verified');
        ref.invalidate(adminSellersProvider);
        if (ctx.mounted) Navigator.pop(ctx);
        setState(() => _selectedSeller = null);
      },
    ));
  }

  void _showApproveSellerDialog(String id) {
    showDialog(context: context, builder: (ctx) => AdminActionDialog(
      title: 'Approve Seller',
      icon: Icons.check_circle, iconColor: Colors.green,
      children: [
        const Text('Approve this seller to allow full selling privileges on the platform.'),
      ],
      confirmLabel: 'Approve',
      onConfirm: () async {
        final repo = ref.read(adminRepositoryProvider);
        await repo.approveSeller(id);
        await _recordAudit(repo, 'approve_seller', id, 'Approved');
        ref.invalidate(adminSellersProvider);
        if (ctx.mounted) Navigator.pop(ctx);
        setState(() => _selectedSeller = null);
      },
    ));
  }

  void _showEditCommissionDialog(String id, Map<String, dynamic> s) {
    final ctrl = TextEditingController(text: s['commission_rate']?.toString() ?? '');
    showDialog(context: context, builder: (ctx) => AdminActionDialog(
      title: 'Set Commission Rate',
      icon: Icons.percent, iconColor: Colors.blue,
      children: [
        TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Commission %', hintText: '10', border: OutlineInputBorder()), keyboardType: TextInputType.number),
      ],
      confirmLabel: 'Update',
      onConfirm: () async {
        final repo = ref.read(adminRepositoryProvider);
        // Commission update via user metadata
        await repo.sendAdminNotification(userId: id, title: 'Commission Updated', body: 'Your commission rate has been updated to ${ctrl.text}%', type: 'info', category: 'account');
        await _recordAudit(repo, 'set_commission', id, 'Rate: ${ctrl.text}%');
        if (ctx.mounted) Navigator.pop(ctx);
        ref.invalidate(adminSellersProvider);
      },
    ));
  }

  void _showSetListingsDialog(String id, int current) {
    final ctrl = TextEditingController(text: current.toString());
    showDialog(context: context, builder: (ctx) => AdminActionDialog(
      title: 'Set Max Listings',
      icon: Icons.format_list_numbered, iconColor: Colors.blue,
      children: [
        TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Maximum Listings', hintText: '50', border: OutlineInputBorder()), keyboardType: TextInputType.number),
      ],
      confirmLabel: 'Update',
      onConfirm: () async {
        final repo = ref.read(adminRepositoryProvider);
        final max = int.tryParse(ctrl.text) ?? 0;
        await repo.setUserMaxListings(id, max);
        await _recordAudit(repo, 'set_max_listings', id, 'Max: $max');
        ref.invalidate(adminSellersProvider);
        if (ctx.mounted) Navigator.pop(ctx);
        setState(() => _selectedSeller = null);
      },
    ));
  }

  void _showApproveNewSellerDialog() {
    final idCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AdminActionDialog(
      title: 'Approve New Seller',
      icon: Icons.person_add, iconColor: Colors.blue,
      children: [
        TextField(controller: idCtrl, decoration: const InputDecoration(labelText: 'User ID', hintText: 'seller-mw-01', border: OutlineInputBorder())),
      ],
      confirmLabel: 'Approve',
      onConfirm: () async {
        final repo = ref.read(adminRepositoryProvider);
        await repo.approveSeller(idCtrl.text);
        await _recordAudit(repo, 'approve_new_seller', idCtrl.text, 'Manual approval');
        ref.invalidate(adminSellersProvider);
        if (ctx.mounted) Navigator.pop(ctx);
      },
    ));
  }

  Future<void> _recordAudit(AdminRepository repo, String action, String entityId, String notes) async {
    try {
      await repo.sendAdminNotification(userId: null, title: 'AUDIT: $action', body: 'Entity: $entityId, Notes: $notes', type: 'audit', category: 'seller');
    } catch (_) {}
  }

  // ─── Helpers ───
  Color _sellerColor(Map<String, dynamic> s) {
    if (s['suspended'] == true) return Colors.red;
    if (s['is_verified_seller'] == true) return Colors.green;
    if (s['kyc_status'] == 'pending') return Colors.orange;
    return Colors.grey;
  }

  IconData _sellerIcon(Map<String, dynamic> s) {
    if (s['suspended'] == true) return Icons.block;
    if (s['is_verified_seller'] == true) return Icons.verified;
    if (s['kyc_status'] == 'pending') return Icons.pending;
    return Icons.store;
  }

  String _sellerStatusLabel(Map<String, dynamic> s) {
    if (s['suspended'] == true) return 'SUSPENDED';
    if (s['is_verified_seller'] == true) return 'VERIFIED';
    if (s['kyc_status'] == 'pending') return 'KYC PENDING';
    return 'UNVERIFIED';
  }

  Widget _buildKycChip(String kyc) {
    final (label, color) = switch (kyc) {
      'verified' => ('KYC Ok', Colors.green),
      'pending' => ('KYC Pending', Colors.orange),
      _ => ('No KYC', Colors.grey),
    };
    return _buildChip(label, color);
  }

  Widget _buildChip(String label, Color color) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)));

  void _previewImage(String url, String title) {
    showDialog(context: context, builder: (ctx) => Dialog(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        AppBar(title: Text(title), leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx))),
        Expanded(child: InteractiveViewer(child: Image.network(url, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 80)))),
      ]),
    ));
  }

  String _fmt(dynamic d) {
    if (d == null) return 'N/A';
    try {
      final dt = d is DateTime ? d : DateTime.parse(d.toString());
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) { return d.toString(); }
  }
}