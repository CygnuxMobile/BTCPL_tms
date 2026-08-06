import 'dart:convert';

TripsheetNoResponse tripsheetNoResponseFromJson(String str) => TripsheetNoResponse.fromJson(json.decode(str));

class TripsheetNoResponse {
  int statusCode;
  int status;
  List<TripsheetItem> data;
  dynamic errors;
  String message;

  TripsheetNoResponse({
    required this.statusCode,
    required this.status,
    required this.data,
    this.errors,
    required this.message,
  });

  factory TripsheetNoResponse.fromJson(Map<String, dynamic> json) => TripsheetNoResponse(
    statusCode: json["statusCode"] ?? 0,
    status: json["status"] ?? 0,
    data: json["data"] != null 
        ? List<TripsheetItem>.from(json["data"].map((x) => TripsheetItem.fromJson(x)))
        : [],
    errors: json["errors"],
    message: json["message"] ?? "",
  );
}

class TripsheetItem {
  String vSlipNo;

  TripsheetItem({
    required this.vSlipNo,
  });

  factory TripsheetItem.fromJson(Map<String, dynamic> json) => TripsheetItem(
    vSlipNo: json["vSlipNo"] ?? "",
  );
}
