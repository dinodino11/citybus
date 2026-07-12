import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _selectedTab = 0;
  String _adminName = '';

  final List<String> _tabs = ['Fleet', 'Users', 'Complaints', 'Violations'];

  @override
  void initState() {
    super.initState();
    _loadAdminName();
  }

  Future<void> _loadAdminName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _adminName = prefs.getString('name') ?? 'Admin');
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1a3a5c),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Admin Dashboard',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            Text(_adminName,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.white),
              onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            color: const Color(0xFF1a3a5c),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_tabs.length, (i) {
                  return GestureDetector(
                    onTap: () => setState(() => _selectedTab = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _selectedTab == i
                                ? const Color(0xFF1D9E75)
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        _tabs[i],
                        style: TextStyle(
                          color: _selectedTab == i
                              ? const Color(0xFF1D9E75)
                              : Colors.white60,
                          fontWeight: _selectedTab == i
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Tab content
          Expanded(
            child: _selectedTab == 0
                ? const FleetTab()
                : _selectedTab == 1
                    ? const UsersTab()
                    : _selectedTab == 2
                        ? const ComplaintsTab()
                        : const ViolationsTab(),
          ),
        ],
      ),
    );
  }
}

// ===================== FLEET TAB =====================
class FleetTab extends StatefulWidget {
  const FleetTab({super.key});

  @override
  State<FleetTab> createState() => _FleetTabState();
}

class _FleetTabState extends State<FleetTab> {
  List<dynamic> _buses = [];
  List<dynamic> _routes = [];
  List<dynamic> _owners = [];
  List<dynamic> _drivers = [];
  bool _isLoading = true;
  bool _showAddForm = false;

  final _busNumberCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _capacityCtrl = TextEditingController();
  int? _selectedRouteID;
  int? _selectedOwnerID;
  int? _selectedDriverID;
  String _formMessage = '';
  bool _formSuccess = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final busResult = await ApiService.getBuses();
    final routeResult = await ApiService.getRoutes();
    final ownerResult = await ApiService.getUsers('bus_owner');
    final driverResult = await ApiService.getUsers('driver');
    setState(() {
      _isLoading = false;
      if (busResult['success']) _buses = busResult['buses'];
      if (routeResult['success']) _routes = routeResult['routes'];
      if (ownerResult['success']) _owners = ownerResult['users'];
      if (driverResult['success']) _drivers = driverResult['users'];
    });
  }

  Future<void> _addBus() async {
    if (_busNumberCtrl.text.isEmpty || _plateCtrl.text.isEmpty || _selectedRouteID == null) {
      setState(() { _formMessage = 'Please fill all required fields'; _formSuccess = false; });
      return;
    }
    final result = await ApiService.addBus(
      _busNumberCtrl.text.trim(),
      _plateCtrl.text.trim(),
      int.tryParse(_capacityCtrl.text) ?? 60,
      _selectedRouteID!,
      _selectedOwnerID ?? 0,
      _selectedDriverID ?? 0,
    );
    setState(() { _formMessage = result['message']; _formSuccess = result['success']; });
    if (result['success']) {
      _busNumberCtrl.clear();
      _plateCtrl.clear();
      _capacityCtrl.clear();
      setState(() { _selectedRouteID = null; _selectedOwnerID = null; _selectedDriverID = null; _showAddForm = false; });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Add bus button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => setState(() => _showAddForm = !_showAddForm),
                    icon: Icon(_showAddForm ? Icons.close : Icons.add),
                    label: Text(_showAddForm ? 'Cancel' : 'Add New Bus'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D9E75),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Add bus form
                if (_showAddForm)
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Add New Bus', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 12),
                          TextField(controller: _busNumberCtrl, decoration: InputDecoration(labelText: 'Bus Number *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                          const SizedBox(height: 8),
                          TextField(controller: _plateCtrl, decoration: InputDecoration(labelText: 'Plate Number *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                          const SizedBox(height: 8),
                          TextField(controller: _capacityCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Capacity (default 60)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: _selectedRouteID,
                            hint: const Text('Select Route *'),
                            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            items: _routes.map<DropdownMenuItem<int>>((r) => DropdownMenuItem(value: r['routeID'], child: Text('Route ${r['routeNumber']} - ${r['startLocation']} → ${r['endLocation']}}'))).toList(),
                            onChanged: (v) => setState(() => _selectedRouteID = v),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: _selectedOwnerID,
                            hint: const Text('Select Owner'),
                            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            items: _owners.map<DropdownMenuItem<int>>((o) => DropdownMenuItem(value: o['userID'], child: Text(o['name']))).toList(),
                            onChanged: (v) => setState(() => _selectedOwnerID = v),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<int>(
                            value: _selectedDriverID,
                            hint: const Text('Select Driver'),
                            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            items: _drivers.map<DropdownMenuItem<int>>((d) => DropdownMenuItem(value: d['userID'], child: Text(d['name']))).toList(),
                            onChanged: (v) => setState(() => _selectedDriverID = v),
                          ),
                          const SizedBox(height: 12),
                          if (_formMessage.isNotEmpty)
                            Text(_formMessage, style: TextStyle(color: _formSuccess ? Colors.green : Colors.red)),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _addBus,
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                              child: const Text('Add Bus'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 10),

                // Bus list
                ..._buses.map((bus) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFF1D9E75).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.directions_bus, color: Color(0xFF1D9E75)),
                    ),
                    title: Text('${bus['busNumber']} · Route ${bus['routeNumber']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${bus['startLocation']} → ${bus['endLocation']}\nDriver: ${bus['driverName'] ?? 'N/A'}'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(20)),
                      child: Text(bus['status'] ?? 'active', style: const TextStyle(color: Colors.green, fontSize: 11)),
                    ),
                  ),
                )).toList(),
              ],
            ),
          );
  }
}

// ===================== USERS TAB =====================
class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  List<dynamic> _users = [];
  bool _isLoading = true;
  bool _showAddForm = false;
  String _selectedRole = 'driver';

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String _newUserRole = 'driver';
  String _formMessage = '';
  bool _formSuccess = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    final result = await ApiService.getUsers(_selectedRole);
    setState(() {
      _isLoading = false;
      if (result['success']) _users = result['users'];
    });
  }

  Future<void> _addUser() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) {
      setState(() { _formMessage = 'Name, email and password are required'; _formSuccess = false; });
      return;
    }
    final result = await ApiService.addUser(_nameCtrl.text.trim(), _emailCtrl.text.trim(), _passwordCtrl.text.trim(), _newUserRole, _phoneCtrl.text.trim());
    setState(() { _formMessage = result['message']; _formSuccess = result['success']; });
    if (result['success']) {
      _nameCtrl.clear(); _emailCtrl.clear(); _passwordCtrl.clear(); _phoneCtrl.clear();
      setState(() => _showAddForm = false);
      _loadUsers();
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'driver': return Colors.blue;
      case 'bus_owner': return Colors.orange;
      case 'admin': return Colors.purple;
      default: return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Role filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['driver', 'bus_owner', 'passenger', 'admin'].map((role) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(role.replaceAll('_', ' ')),
                    selected: _selectedRole == role,
                    onSelected: (_) => setState(() { _selectedRole = role; _loadUsers(); }),
                    selectedColor: const Color(0xFF1D9E75).withOpacity(0.2),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          // Add user button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _showAddForm = !_showAddForm),
              icon: Icon(_showAddForm ? Icons.close : Icons.person_add),
              label: Text(_showAddForm ? 'Cancel' : 'Add New User'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1a3a5c),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Add user form
          if (_showAddForm)
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Add New User', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Full Name *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                    const SizedBox(height: 8),
                    TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                    const SizedBox(height: 8),
                    TextField(controller: _passwordCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Password *', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                    const SizedBox(height: 8),
                    TextField(controller: _phoneCtrl, decoration: InputDecoration(labelText: 'Phone', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)))),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _newUserRole,
                      decoration: InputDecoration(labelText: 'Role', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                      items: ['driver', 'bus_owner', 'passenger'].map((r) => DropdownMenuItem(value: r, child: Text(r.replaceAll('_', ' ')))).toList(),
                      onChanged: (v) => setState(() => _newUserRole = v!),
                    ),
                    const SizedBox(height: 12),
                    if (_formMessage.isNotEmpty)
                      Text(_formMessage, style: TextStyle(color: _formSuccess ? Colors.green : Colors.red)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _addUser,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a3a5c), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        child: const Text('Add User'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),

          // Users list
          _isLoading
              ? const CircularProgressIndicator()
              : _users.isEmpty
                  ? const Text('No users found')
                  : Column(
                      children: _users.map((user) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getRoleColor(user['role']).withOpacity(0.2),
                            child: Text(user['name'][0].toUpperCase(), style: TextStyle(color: _getRoleColor(user['role']), fontWeight: FontWeight.bold)),
                          ),
                          title: Text(user['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(user['email']),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: _getRoleColor(user['role']).withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                            child: Text(user['role'].replaceAll('_', ' '), style: TextStyle(color: _getRoleColor(user['role']), fontSize: 11)),
                          ),
                        ),
                      )).toList(),
                    ),
        ],
      ),
    );
  }
}

// ===================== COMPLAINTS TAB =====================
class ComplaintsTab extends StatefulWidget {
  const ComplaintsTab({super.key});

  @override
  State<ComplaintsTab> createState() => _ComplaintsTabState();
}

class _ComplaintsTabState extends State<ComplaintsTab> {
  List<dynamic> _complaints = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComplaints();
  }

  Future<void> _loadComplaints() async {
    setState(() => _isLoading = true);
    final result = await ApiService.getComplaints();
    setState(() {
      _isLoading = false;
      if (result['success']) _complaints = result['complaints'];
    });
  }

  Future<void> _resolve(int complaintID) async {
    final result = await ApiService.resolveComplaint(complaintID);
    if (result['success']) _loadComplaints();
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _complaints.isEmpty
            ? const Center(child: Text('No complaints found 🎉'))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _complaints.length,
                itemBuilder: (context, index) {
                  final c = _complaints[index];
                  final isPending = c['status'] == 'pending';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.report_problem, color: Colors.red, size: 18),
                              const SizedBox(width: 6),
                              Text('Bus: ${c['busNumber'] ?? 'N/A'}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isPending ? Colors.orange.shade50 : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(c['status'], style: TextStyle(color: isPending ? Colors.orange : Colors.green, fontSize: 11)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('From: ${c['passengerName'] ?? 'Unknown'}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(c['description'] ?? '', style: const TextStyle(fontSize: 13)),
                          if (isPending)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => _resolve(c['complaintID']),
                                icon: const Icon(Icons.check_circle, color: Colors.green, size: 16),
                                label: const Text('Mark Resolved', style: TextStyle(color: Colors.green)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
  }
}

// ===================== VIOLATIONS TAB =====================
class ViolationsTab extends StatefulWidget {
  const ViolationsTab({super.key});

  @override
  State<ViolationsTab> createState() => _ViolationsTabState();
}

class _ViolationsTabState extends State<ViolationsTab> {
  List<dynamic> _violations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadViolations();
  }

  Future<void> _loadViolations() async {
    setState(() => _isLoading = true);
    final result = await ApiService.getViolations();
    setState(() {
      _isLoading = false;
      if (result['success']) _violations = result['violations'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _violations.isEmpty
            ? const Center(child: Text('No violations recorded 🎉', style: TextStyle(color: Colors.green)))
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _violations.length,
                itemBuilder: (context, index) {
                  final v = _violations[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.warning, color: Colors.red),
                      ),
                      title: Text('${v['busNumber']} · ${v['driverName']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(v['description'] ?? ''),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(20)),
                        child: Text(v['type'] ?? '', style: const TextStyle(color: Colors.red, fontSize: 11)),
                      ),
                    ),
                  );
                },
              );
  }
}