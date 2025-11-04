import 'package:flutter/material.dart';
import 'package:krishisetu/farmer_model.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:krishisetu/services/auth_services.dart';

class WhatsAppPage extends StatefulWidget {
  const WhatsAppPage({Key? key}) : super(key: key);

  @override
  _WhatsAppPageState createState() => _WhatsAppPageState();
}

class _WhatsAppPageState extends State<WhatsAppPage> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedPhones = {};
  bool _isSending = false;
  bool _isLoading = true;
  String _error = '';
  List<Map<String, dynamic>> _farmers = [];
  List<Map<String, dynamic>> _filteredFarmers = [];
  
  // Region filter variables
  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedCity;
  String? _selectedVillage;
  
  // Available filter options
  List<String> _states = [];
  List<String> _districts = [];
  List<String> _cities = [];
  List<String> _villages = [];

  @override
  void initState() {
    super.initState();
    _loadFarmers();
    _updateRegionLists();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadFarmers() async {
    try {
      final authService = AuthService();
      final farmers = await authService.fetchFarmers();
      
      if (mounted) {
        setState(() {
          _farmers = List<Map<String, dynamic>>.from(farmers);
          _filterFarmers();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load farmers. Please try again.';
          _isLoading = false;
        });
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading farmers: $e')),
          );
        }
      }
    }
  }

  void _updateRegionLists() {
    // Update available states
    _states = _farmers
        .map((f) => f['state']?.toString())
        .whereType<String>()
        .toSet()
        .toList()
      ..sort();
    
    // Update available districts based on selected state
    if (_selectedState != null) {
      _districts = _farmers
          .where((f) => f['state'] == _selectedState)
          .map((f) => f['district']?.toString())
          .whereType<String>()
          .toSet()
          .toList()
        ..sort();
    } else {
      _districts = [];
    }
    
    // Update available cities based on selected district
    if (_selectedDistrict != null) {
      _cities = _farmers
          .where((f) => f['district'] == _selectedDistrict)
          .map((f) => f['city']?.toString())
          .whereType<String>()
          .toSet()
          .toList()
        ..sort();
    } else {
      _cities = [];
    }
    
    // Update available villages based on selected city
    if (_selectedCity != null) {
      _villages = _farmers
          .where((f) => f['city'] == _selectedCity)
          .map((f) => f['village']?.toString())
          .whereType<String>()
          .toSet()
          .toList()
        ..sort();
    } else {
      _villages = [];
    }
  }

  void _filterFarmers({String? searchQuery}) {
    setState(() {
      _filteredFarmers = List.from(_farmers);
      
      // Apply region filters
      if (_selectedState != null) {
        _filteredFarmers = _filteredFarmers.where((f) => f['state'] == _selectedState).toList();
      }
      if (_selectedDistrict != null) {
        _filteredFarmers = _filteredFarmers.where((f) => f['district'] == _selectedDistrict).toList();
      }
      if (_selectedCity != null) {
        _filteredFarmers = _filteredFarmers.where((f) => f['city'] == _selectedCity).toList();
      }
      if (_selectedVillage != null) {
        _filteredFarmers = _filteredFarmers.where((f) => f['village'] == _selectedVillage).toList();
      }
      
      // Apply search filter if query is provided
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        _filteredFarmers = _filteredFarmers.where((farmer) {
          final name = (farmer['farmer_name'] ?? '').toString().toLowerCase();
          final phone = (farmer['contact_number'] ?? '').toString().toLowerCase();
          final village = (farmer['village'] ?? '').toString().toLowerCase();
          final city = (farmer['city'] ?? '').toString().toLowerCase();
          
          return name.contains(query) ||
              phone.contains(query) ||
              village.contains(query) ||
              city.contains(query);
        }).toList();
      }
      
      // Update region lists after filtering
      _updateRegionLists();
    });
  }

  void _toggleFarmerSelection(String phone) {
    setState(() {
      if (_selectedPhones.contains(phone)) {
        _selectedPhones.remove(phone);
      } else {
        _selectedPhones.add(phone);
      }
    });
  }

  // Toggle selection for all visible farmers
  void _toggleSelectAll(bool? select) {
    setState(() {
      if (select == true) {
        // Add all visible farmers' phones to selection
        for (var farmer in _filteredFarmers) {
          final phone = farmer['contact_number']?.toString();
          if (phone != null && phone.isNotEmpty) {
            _selectedPhones.add(phone);
          }
        }
      } else {
        // Remove all visible farmers' phones from selection
        for (var farmer in _filteredFarmers) {
          final phone = farmer['contact_number']?.toString();
          if (phone != null) {
            _selectedPhones.remove(phone);
          }
        }
      }
    });
  }

  Future<void> _sendWhatsAppMessages() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _selectedPhones.isEmpty) return;

    if (!mounted) return;
    setState(() {
      _isSending = true;
    });

    try {
      final authService = AuthService();
      int successCount = 0;

      for (final phone in _selectedPhones) {
        try {
          await authService.sendWhatsAppNotification(
            number: phone,
            message: message,
          );
          successCount++;
        } catch (e) {
          debugPrint('Failed to send to $phone: $e');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully sent to $successCount/${_selectedPhones.length} farmers'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending messages: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(_error),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadFarmers,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'No farmers found',
        style: TextStyle(fontSize: 16, color: Colors.grey),
      ),
    );
  }

  Widget _buildFarmerList() {
    // Check if all visible farmers are selected
    final allSelected = _filteredFarmers.isNotEmpty &&
        _filteredFarmers.every((farmer) => 
            _selectedPhones.contains(farmer['contact_number']?.toString()));

    return Column(
      children: [
        // Select All row
        if (_filteredFarmers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Checkbox(
                  value: allSelected,
                  onChanged: _toggleSelectAll,
                  activeColor: Colors.green[700],
                ),
                const Text('Select All'),
                const Spacer(),
                Text(
                  '${_selectedPhones.length} selected',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        // Farmer list
        Expanded(
          child: ListView.builder(
            itemCount: _filteredFarmers.length,
            itemBuilder: (context, index) {
              final farmer = _filteredFarmers[index];
              final phone = farmer['contact_number']?.toString() ?? '';
              final hasPhone = phone.isNotEmpty;
              final isSelected = hasPhone && _selectedPhones.contains(phone);
              final name = farmer['farmer_name']?.toString() ?? 'Farmer';
              final village = farmer['village']?.toString() ?? '';
              final city = farmer['city']?.toString() ?? '';
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: CheckboxListTile(
                  title: Text(name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasPhone) Text('📱 $phone'),
                      if (village.isNotEmpty || city.isNotEmpty)
                        Text('📍 $village${village.isNotEmpty && city.isNotEmpty ? ', ' : ''}$city'),
                    ],
                  ),
                  value: isSelected,
                  onChanged: hasPhone
                      ? (_) => _toggleFarmerSelection(phone)
                      : null,
                  secondary: CircleAvatar(
                    backgroundColor: Colors.green[100],
                    child: Text(
                      name.isNotEmpty ? name[0] : '?',
                      style: const TextStyle(color: Colors.green),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                maxLines: 3,
                minLines: 1,
                textInputAction: TextInputAction.send,
                keyboardType: TextInputType.multiline,
                onSubmitted: (_) {
                  if (!_isSending && _selectedPhones.isNotEmpty) {
                    _sendWhatsAppMessages();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            FloatingActionButton(
              onPressed: _isSending || _selectedPhones.isEmpty
                  ? null
                  : _sendWhatsAppMessages,
              backgroundColor: Colors.green[700],
              elevation: 2,
              mini: true,
              child: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send, size: 20, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  // Build filter chips for selected filters
  Widget _buildFilterChips() {
    final chips = <Widget>[];
    
    if (_selectedState != null) {
      chips.add(_buildFilterChip('State: $_selectedState', () {
        setState(() {
          _selectedState = null;
          _selectedDistrict = null;
          _selectedCity = null;
          _selectedVillage = null;
          _filterFarmers();
        });
      }));
    }
    
    if (_selectedDistrict != null) {
      chips.add(_buildFilterChip('District: $_selectedDistrict', () {
        setState(() {
          _selectedDistrict = null;
          _selectedCity = null;
          _selectedVillage = null;
          _filterFarmers();
        });
      }));
    }
    
    if (_selectedCity != null) {
      chips.add(_buildFilterChip('City: $_selectedCity', () {
        setState(() {
          _selectedCity = null;
          _selectedVillage = null;
          _filterFarmers();
        });
      }));
    }
    
    if (_selectedVillage != null) {
      chips.add(_buildFilterChip('Village: $_selectedVillage', () {
        setState(() {
          _selectedVillage = null;
          _filterFarmers();
        });
      }));
    }
    
    if (chips.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 4.0,
        children: chips,
      ),
    );
  }
  
  Widget _buildFilterChip(String label, VoidCallback onDeleted) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: onDeleted,
      backgroundColor: Colors.green[50],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.green[300]!),
      ),
    );
  }
  
  Widget _buildRegionFilter() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: ExpansionTile(
        title: const Text('Filter by Region', style: TextStyle(fontWeight: FontWeight.bold)),
        children: [
          // State Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: DropdownButtonFormField<String>(
              value: _selectedState,
              decoration: const InputDecoration(
                labelText: 'State',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: _states.map((state) => DropdownMenuItem(
                value: state,
                child: Text(state),
              )).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedState = value;
                  _selectedDistrict = null;
                  _selectedCity = null;
                  _selectedVillage = null;
                  _filterFarmers();
                });
              },
            ),
          ),
          
          // District Dropdown
          if (_selectedState != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: DropdownButtonFormField<String>(
                value: _selectedDistrict,
                decoration: const InputDecoration(
                  labelText: 'District',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _districts.map((district) => DropdownMenuItem(
                  value: district,
                  child: Text(district),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDistrict = value;
                    _selectedCity = null;
                    _selectedVillage = null;
                    _filterFarmers();
                  });
                },
              ),
            ),
            
          // City Dropdown
          if (_selectedDistrict != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: DropdownButtonFormField<String>(
                value: _selectedCity,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _cities.map((city) => DropdownMenuItem(
                  value: city,
                  child: Text(city),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCity = value;
                    _selectedVillage = null;
                    _filterFarmers();
                  });
                },
              ),
            ),
            
          // Village Dropdown
          if (_selectedCity != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 12.0),
              child: DropdownButtonFormField<String>(
                value: _selectedVillage,
                decoration: const InputDecoration(
                  labelText: 'Village',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _villages.map((village) => DropdownMenuItem(
                  value: village,
                  child: Text(village),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedVillage = value;
                    _filterFarmers();
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('WhatsApp Messages'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt),
            onPressed: () {
              // Show filter dialog
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (context) => _buildRegionFilter(),
              );
            },
          ),
        ],
      ),

      // ✅ Use SafeArea to prevent the list from going under the status bar.
      body: SafeArea(
        child: Column(
          children: [
            // Search and filter section
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  // Search bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search farmers...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.filter_alt),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => _buildRegionFilter(),
                          );
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (value) {
                      _filterFarmers(searchQuery: value);
                    },
                  ),
                  
                  // Selected filters
                  _buildFilterChips(),
                  
                  // Region filter summary (collapsed by default)
                  _buildRegionFilter(),
                ],
              ),
            ),
            
            // ✅ This Expanded list will now correctly shrink when
            // the keyboard appears, taking up the remaining space.
            Expanded(
              child: _isLoading
                  ? _buildLoadingState()
                  : _error.isNotEmpty
                      ? _buildErrorState()
                      : _filteredFarmers.isEmpty
                          ? _buildEmptyState()
                          : _buildFarmerList(),
            ),

            // ✅ REMOVED: _buildMessageInput() was here, which caused the problem.
          ],
        ),
      ),

      // ✅ ADDED: Put the message input here.
      bottomNavigationBar: Padding(
        // This padding is the key: it gets the keyboard's height
        // and pushes the input bar up by that exact amount.
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: _buildMessageInput(),
      ),
    );
  }

}
