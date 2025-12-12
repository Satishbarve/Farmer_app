import 'package:flutter/material.dart';
import '../models/farmer.dart';
import '../database/firebase_database_helper.dart';

class FarmersListScreen extends StatefulWidget {
  const FarmersListScreen({super.key});

  @override
  _FarmersListScreenState createState() => _FarmersListScreenState();
}

class _FarmersListScreenState extends State<FarmersListScreen> {
  List<Farmer> _farmers = [];
  Farmer? _newlyRegisteredFarmer;

  @override
  void initState() {
    super.initState();
    // Check if there's a newly registered farmer passed as argument
    final farmer = ModalRoute.of(context)?.settings.arguments;
    if (farmer is Farmer) {
      setState(() => _newlyRegisteredFarmer = farmer);
    }
    _loadFarmers();
  }

  Future<void> _loadFarmers() async {
    List<Farmer> farmers = await FirebaseDatabaseHelper().getFarmers();
    setState(() => _farmers = farmers);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.people, color: Colors.white),
            SizedBox(width: 10),
            Text('Registered Farmers'),
          ],
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.indigo.shade600, Colors.blue.shade600, Colors.cyan.shade500],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadFarmers,
              tooltip: 'Refresh List',
            ),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade600, Colors.indigo.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.blue.shade300,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () async {
            await Navigator.pushNamed(context, '/register');
            _loadFarmers();
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Icon(Icons.add, color: Colors.white, size: 28),
          tooltip: 'Register New Farmer',
        ),
      ),
    );
  }

  Widget _buildBody() {
    // Show success message if a new farmer was just registered
    if (_newlyRegisteredFarmer != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Container(
              height: 80,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '🎉 Farmer registered successfully!',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      SizedBox(width: 36),
                      Expanded(
                        child: Text(
                          'Name: ${_newlyRegisteredFarmer!.name} | Mobile: ${_newlyRegisteredFarmer!.mobile} | Crop: ${_newlyRegisteredFarmer!.cropName}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      SizedBox(width: 36),
                      Expanded(
                        child: Text(
                          'Distance: ${_newlyRegisteredFarmer!.distance?.toStringAsFixed(2) ?? 'N/A'} KM from APMC Market',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            backgroundColor: Colors.green.shade700,
            duration: Duration(seconds: 6),
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.only(bottom: 70),
          ),
        );
        // Clear the newly registered farmer after showing the message
        setState(() => _newlyRegisteredFarmer = null);
      });
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.indigo.shade50,
            Colors.blue.shade50,
            Colors.cyan.shade50,
            Colors.white,
          ],
          stops: [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: _farmers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade100, Colors.cyan.shade100],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade200,
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.agriculture,
                      size: 60,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  SizedBox(height: 24),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          '📋 No farmers registered yet',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Tap the + button below to register your first farmer',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Container(
                  margin: EdgeInsets.all(16),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade100, Colors.indigo.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue.shade700),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '📊 Total Farmers: ${_farmers.length} | Scroll horizontally to view all details',
                          style: TextStyle(
                            color: Colors.blue.shade800,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(Colors.blue.shade50),
                        dataRowColor: WidgetStateProperty.resolveWith<Color?>(
                          (Set<WidgetState> states) {
                            if (states.contains(WidgetState.selected)) {
                              return Colors.blue.shade100;
                            }
                            return Colors.white;
                          },
                        ),
                        border: TableBorder.all(
                          color: Colors.blue.shade100,
                          width: 1,
                        ),
                        columns: [
                          DataColumn(label: Text('👤 Name', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('📱 Mobile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('📍 Pincode', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('🏛️ State', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('🏙️ District', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('🏘️ Taluka', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('🏠 Village', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('🌾 Crop', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('📏 Acreage', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('📅 Harvest Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                          DataColumn(label: Text('📍 Distance (KM)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800))),
                        ],
                        rows: _farmers.map((farmer) {
                          return DataRow(
                            cells: [
                              DataCell(Text(farmer.name, style: TextStyle(fontWeight: FontWeight.w500))),
                              DataCell(Text(farmer.mobile)),
                              DataCell(Text(farmer.pincode)),
                              DataCell(Text(farmer.state)),
                              DataCell(Text(farmer.district)),
                              DataCell(Text(farmer.taluka)),
                              DataCell(Text(farmer.village)),
                              DataCell(Text(farmer.cropName)),
                              DataCell(Text('${farmer.acreage} acres')),
                              DataCell(Text(farmer.harvestingDate)),
                              DataCell(
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: farmer.distance != null ? Colors.green.shade100 : Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    farmer.distance?.toStringAsFixed(2) ?? 'N/A',
                                    style: TextStyle(
                                      color: farmer.distance != null ? Colors.green.shade800 : Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}