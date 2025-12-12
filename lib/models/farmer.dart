class Farmer {
  int? id;
  String name;
  String mobile;
  String pincode;
  String state;
  String district;
  String taluka;
  String village;
  String cropName;
  double acreage;
  String harvestingDate;
  double? distance;

  Farmer({
    this.id,
    required this.name,
    required this.mobile,
    required this.pincode,
    required this.state,
    required this.district,
    required this.taluka,
    required this.village,
    required this.cropName,
    required this.acreage,
    required this.harvestingDate,
    this.distance,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'pincode': pincode,
      'state': state,
      'district': district,
      'taluka': taluka,
      'village': village,
      'crop_name': cropName,
      'acreage': acreage,
      'harvesting_date': harvestingDate,
      'distance': distance,
    };
  }

  factory Farmer.fromMap(Map<String, dynamic> map) {
    return Farmer(
      id: map['id'],
      name: map['name'],
      mobile: map['mobile'],
      pincode: map['pincode'],
      state: map['state'],
      district: map['district'],
      taluka: map['taluka'],
      village: map['village'],
      cropName: map['crop_name'],
      acreage: map['acreage'],
      harvestingDate: map['harvesting_date'],
      distance: map['distance'],
    );
  }
}