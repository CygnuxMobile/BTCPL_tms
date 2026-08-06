import 'dart:convert';

String prepareTHCRequestToJson(PrepareTHCRequest data) => json.encode(data.toJson());

class PrepareTHCRequest {
  final String thDate;
  final String routeName;
  final String vendorCode;
  final String vendorName;
  final String vehicleNo;
  final String vendorType;
  final String driverName;
  final String mobileNo;
  final String loadingSupervisor;
  final String baseUserName;
  final String baseLocationCode;
  final String baseCompanyCode;
  final String baseFinYear;
  final List<String> manifestList;

  PrepareTHCRequest({
    required this.thDate,
    required this.routeName,
    required this.vendorCode,
    required this.vendorName,
    required this.vehicleNo,
    required this.vendorType,
    required this.driverName,
    required this.mobileNo,
    required this.loadingSupervisor,
    required this.baseUserName,
    required this.baseLocationCode,
    required this.baseCompanyCode,
    required this.baseFinYear,
    required this.manifestList,
  });

  Map<String, dynamic> toJson() => {
    "thDate": thDate,
    "routeName": routeName,
    "vendorCode": vendorCode,
    "vendorName": vendorName,
    "vehicleNo": vehicleNo,
    "vendorType": vendorType,
    "driverName": driverName,
    "mobileNo": mobileNo,
    "loadingSupervisor": loadingSupervisor,
    "baseUserName": baseUserName,
    "baseLocationCode": baseLocationCode,
    "baseCompanyCode": baseCompanyCode,
    "baseFinYear": baseFinYear,
    "manifestList": List<dynamic>.from(manifestList.map((x) => x)),
  };
}
