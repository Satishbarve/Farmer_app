import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/farmer.dart';
import '../database/firebase_database_helper.dart';
import '../services/location_service.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _talukaController = TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _acreageController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  bool _isLoading = false;
  bool _manualEntry = false;
  bool _distanceCalculated = false;
  double? _calculatedDistance;
  String? _locationSource;
  Map<String, dynamic>? _locationData;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _pincodeController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _talukaController.dispose();
    _villageController.dispose();
    _cropController.dispose();
    _acreageController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _fetchPincodeData(String pincode) async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse('https://api.postalpincode.in/pincode/$pincode'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data[0]['Status'] == 'Success') {
          final postOffice = data[0]['PostOffice'][0];
          setState(() {
            _stateController.text = postOffice['State'];
            _districtController.text = postOffice['District'];
            _talukaController.text = postOffice['Taluk'] ?? postOffice['Block'];
            _manualEntry = false;
          });
        } else {
          setState(() => _manualEntry = true);
        }
      } else {
        setState(() => _manualEntry = true);
      }
    } catch (e) {
      setState(() => _manualEntry = true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = "${picked.toLocal()}".split(' ')[0];
      });
    }
  }


  Future<void> _calculateAndShowDistance() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // Get comprehensive location data with fallbacks
        Map<String, dynamic> locationData = await LocationService.getLocationWithFallback();

        if (locationData.containsKey('error')) {
          // All location methods failed
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ ${locationData['error']}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
          setState(() => _isLoading = false);
          return;
        }

        // Store location data
        _locationData = locationData;
        _calculatedDistance = locationData['distanceToAPMC'];
        _locationSource = locationData['source'];

        // Show success message with location source
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '✅ Distance calculated using $_locationSource\n📏 ${LocationService.formatDistance(_calculatedDistance)} from APMC Market',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            duration: const Duration(seconds: 4),
          ),
        );

        setState(() {
          _isLoading = false;
          _distanceCalculated = true;
        });

      } catch (e) {
        print('Error in distance calculation: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error calculating distance: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate() && _distanceCalculated) {
      setState(() => _isLoading = true);
      Farmer farmer = Farmer(
        name: _nameController.text,
        mobile: _mobileController.text,
        pincode: _pincodeController.text,
        state: _stateController.text,
        district: _districtController.text,
        taluka: _talukaController.text,
        village: _villageController.text,
        cropName: _cropController.text,
        acreage: double.parse(_acreageController.text),
        harvestingDate: _dateController.text,
        distance: _calculatedDistance,
      );
      await FirebaseDatabaseHelper().insertFarmer(farmer);
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '🎉 Farmer registered successfully! Distance: ${_calculatedDistance?.toStringAsFixed(2) ?? 'N/A'} KM from APMC Market',
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            duration: Duration(seconds: 4),
          ),
        );
        // Navigate to farmers list screen with the newly registered farmer data
        Navigator.pushReplacementNamed(
          context,
          '/farmers',
          arguments: farmer,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '🌾 Farmer Registration',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            shadows: [
              Shadow(
                color: Colors.black26,
                offset: Offset(1, 1),
                blurRadius: 2,
              ),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal.shade600, Colors.green.shade600, Colors.lightGreen.shade500],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal.shade50,
              Colors.green.shade50,
              Colors.lightGreen.shade50,
              Colors.white,
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Form(
          key: _formKey,
          child: Stepper(
            currentStep: _currentStep,
            onStepContinue: () {
              if (_currentStep < 4) {
                setState(() => _currentStep += 1);
              } else {
                _submitForm();
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep -= 1);
              }
            },
            steps: [
              Step(
                title: Row(
                  children: [
                    Icon(Icons.person, color: Colors.teal.shade600),
                    SizedBox(width: 8),
                    Text('Personal Information', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal.shade800)),
                  ],
                ),
                content: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.teal.shade50, Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.teal.shade200, width: 2),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info, color: Colors.teal.shade700),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Please provide your basic information',
                                  style: TextStyle(color: Colors.teal.shade700, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: '👤 Farmer Name',
                            labelStyle: TextStyle(color: Colors.teal.shade700),
                            prefixIcon: Icon(Icons.person, color: Colors.teal.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.teal.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.teal.shade600, width: 2),
                            ),
                          ),
                          validator: (value) => value!.isEmpty ? 'Enter name' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _mobileController,
                          decoration: InputDecoration(
                            labelText: '📱 Mobile Number',
                            labelStyle: TextStyle(color: Colors.teal.shade700),
                            prefixIcon: Icon(Icons.phone, color: Colors.teal.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.teal.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.teal.shade600, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.phone,
                          validator: (value) {
                            if (value!.isEmpty) return 'Enter mobile number';
                            if (value.length != 10 || !RegExp(r'^\d+$').hasMatch(value)) return 'Enter valid 10-digit number';
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _pincodeController,
                          decoration: InputDecoration(
                            labelText: '📍 Pincode',
                            labelStyle: TextStyle(color: Colors.teal.shade700),
                            prefixIcon: Icon(Icons.location_on, color: Colors.teal.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.teal.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.teal.shade600, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            if (value.length == 6) {
                              _fetchPincodeData(value);
                            }
                          },
                          validator: (value) {
                            if (value!.isEmpty) return 'Enter pincode';
                            if (value.length != 6 || !RegExp(r'^\d+$').hasMatch(value)) return 'Enter valid 6-digit pincode';
                            return null;
                          },
                        ),
                        if (_isLoading) ...[
                          SizedBox(height: 20),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade600),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  '🔍 Fetching location details...',
                                  style: TextStyle(color: Colors.teal.shade700, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                isActive: _currentStep >= 0,
              ),
              Step(
                title: Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.blue.shade600),
                    SizedBox(width: 8),
                    Text('Location Details', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                  ],
                ),
                content: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade50, Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue.shade200, width: 2),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.blue.shade700),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Location details will be auto-filled from pincode',
                                  style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        TextFormField(
                          controller: _stateController,
                          decoration: InputDecoration(
                            labelText: '🏛️ State',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            prefixIcon: Icon(Icons.map, color: Colors.blue.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                            ),
                          ),
                          enabled: _manualEntry,
                          validator: (value) => value!.isEmpty ? 'Enter state' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _districtController,
                          decoration: InputDecoration(
                            labelText: '🏙️ District',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            prefixIcon: Icon(Icons.location_city, color: Colors.blue.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                            ),
                          ),
                          enabled: _manualEntry,
                          validator: (value) => value!.isEmpty ? 'Enter district' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _talukaController,
                          decoration: InputDecoration(
                            labelText: '🏘️ Taluka',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            prefixIcon: Icon(Icons.place, color: Colors.blue.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                            ),
                          ),
                          enabled: _manualEntry,
                          validator: (value) => value!.isEmpty ? 'Enter taluka' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _villageController,
                          decoration: InputDecoration(
                            labelText: '🏠 Village',
                            labelStyle: TextStyle(color: Colors.blue.shade700),
                            prefixIcon: Icon(Icons.home, color: Colors.blue.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
                            ),
                          ),
                          validator: (value) => value!.isEmpty ? 'Enter village' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                isActive: _currentStep >= 1,
              ),
              Step(
                title: Row(
                  children: [
                    Icon(Icons.agriculture, color: Colors.orange.shade600),
                    SizedBox(width: 8),
                    Text('Farm Details', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                  ],
                ),
                content: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade50, Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange.shade200, width: 2),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.agriculture, color: Colors.orange.shade700),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Tell us about your farming activities',
                                  style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        TextFormField(
                          controller: _cropController,
                          decoration: InputDecoration(
                            labelText: '🌾 Crop Name',
                            labelStyle: TextStyle(color: Colors.orange.shade700),
                            prefixIcon: Icon(Icons.grass, color: Colors.orange.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.orange.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.orange.shade600, width: 2),
                            ),
                          ),
                          validator: (value) => value!.isEmpty ? 'Enter crop name' : null,
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _acreageController,
                          decoration: InputDecoration(
                            labelText: '📏 Acreage (in acres)',
                            labelStyle: TextStyle(color: Colors.orange.shade700),
                            prefixIcon: Icon(Icons.landscape, color: Colors.orange.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.orange.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.orange.shade600, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value!.isEmpty) return 'Enter acreage';
                            if (double.tryParse(value) == null) return 'Enter valid number';
                            return null;
                          },
                        ),
                        SizedBox(height: 16),
                        TextFormField(
                          controller: _dateController,
                          decoration: InputDecoration(
                            labelText: '📅 Harvesting Date',
                            labelStyle: TextStyle(color: Colors.orange.shade700),
                            prefixIcon: Icon(Icons.calendar_today, color: Colors.orange.shade600),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.orange.shade300),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.orange.shade600, width: 2),
                            ),
                          ),
                          readOnly: true,
                          onTap: () => _selectDate(context),
                          validator: (value) => value!.isEmpty ? 'Select date' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                isActive: _currentStep >= 2,
              ),
              Step(
                title: Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.red.shade600),
                    SizedBox(width: 8),
                    Text('Distance Calculation', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade800)),
                  ],
                ),
                content: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.red.shade50, Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.shade200, width: 2),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.red.shade100, Colors.red.shade50],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: Colors.red.shade700, size: 28),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '📏 Calculate Distance to APMC Market',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red.shade800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Text(
                                'We need to calculate how far you are from Kalmeshwar APMC Market (Nagpur, Maharashtra) for logistics planning.',
                                style: TextStyle(
                                  color: Colors.red.shade700,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.red.shade200),
                                ),
                                child: Text(
                                  '📍 Market Location: 21.2400895°N, 78.9009647°E',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24),
                        if (!_distanceCalculated) ...[
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.red.shade600, Colors.deepOrange.shade600],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.shade300,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: _calculateAndShowDistance,
                              icon: Icon(Icons.my_location, size: 24),
                              label: Text(
                                '📍 Calculate Distance',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                          if (_isLoading) ...[
                            SizedBox(height: 20),
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.amber.shade200),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.red.shade600),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      '🔄 Getting your location and calculating distance...',
                                      style: TextStyle(
                                        color: Colors.red.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ] else ...[
                          Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.green.shade100, Colors.lightGreen.shade50],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.green.shade300, width: 2),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green.shade700,
                                  size: 48,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  '✅ Distance Calculated Successfully!',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Container(
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.green.shade200),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '📏 Your Distance from Kalmeshwar APMC Market:',
                                        style: TextStyle(
                                          color: Colors.green.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        '${_calculatedDistance?.toStringAsFixed(2) ?? 'N/A'} KM',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green.shade800,
                                        ),
                                      ),
                                      if (_locationSource != null) ...[
                                        SizedBox(height: 8),
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.blue.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: Colors.blue.shade200),
                                          ),
                                          child: Text(
                                            '📍 Location Source: $_locationSource',
                                            style: TextStyle(
                                              color: Colors.blue.shade700,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'This distance will be stored with your farmer registration for logistics planning.',
                                  style: TextStyle(
                                    color: Colors.green.shade600,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                isActive: _currentStep >= 3,
              ),
              Step(
                title: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.purple.shade600),
                    SizedBox(width: 8),
                    Text('Review & Submit', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple.shade800)),
                  ],
                ),
                content: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade50, Colors.white],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.purple.shade200, width: 2),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.purple.shade100, Colors.purple.shade50],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.visibility, color: Colors.purple.shade700, size: 28),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '📋 Please review your information carefully',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.purple.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24),
                        Text(
                          '👤 Personal Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        _buildReviewItem('Name', _nameController.text, Icons.person, Colors.teal),
                        _buildReviewItem('Mobile', _mobileController.text, Icons.phone, Colors.teal),
                        _buildReviewItem('Pincode', _pincodeController.text, Icons.location_on, Colors.teal),
                        SizedBox(height: 16),
                        Text(
                          '📍 Location Details',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        _buildReviewItem('State', _stateController.text, Icons.map, Colors.blue),
                        _buildReviewItem('District', _districtController.text, Icons.location_city, Colors.blue),
                        _buildReviewItem('Taluka', _talukaController.text, Icons.place, Colors.blue),
                        _buildReviewItem('Village', _villageController.text, Icons.home, Colors.blue),
                        SizedBox(height: 16),
                        Text(
                          '🌾 Farm Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        _buildReviewItem('Crop', _cropController.text, Icons.grass, Colors.orange),
                        _buildReviewItem('Acreage', '${_acreageController.text} acres', Icons.landscape, Colors.orange),
                        _buildReviewItem('Harvest Date', _dateController.text, Icons.calendar_today, Colors.orange),
                        SizedBox(height: 16),
                        Text(
                          '📍 Distance Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.red.shade100, Colors.red.shade50],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade300, width: 2),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: Colors.red.shade700, size: 24),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '📏 Distance from Kalmeshwar APMC Market',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red.shade800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.red.shade200),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${_calculatedDistance?.toStringAsFixed(2) ?? 'Not calculated'} KM',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'This distance has been calculated and will be stored with your registration data.',
                                style: TextStyle(
                                  color: Colors.red.shade600,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24),
                        if (_isLoading)
                          Container(
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: Column(
                              children: [
                                CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.purple.shade600),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  '🔄 Calculating distance and saving farmer data...',
                                  style: TextStyle(
                                    color: Colors.purple.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.purple.shade600, Colors.deepPurple.shade600],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.purple.shade300,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              onPressed: _submitForm,
                              icon: Icon(Icons.rocket_launch, size: 24),
                              label: Text(
                                '🚀 Submit Registration',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.symmetric(vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                isActive: _currentStep >= 4,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewItem(String label, String value, IconData icon, MaterialColor color) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.shade200, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color.shade600),
          SizedBox(width: 12),
          Text(
            '$label:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color.shade800,
              fontSize: 14,
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}