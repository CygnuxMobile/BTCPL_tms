import 'dart:convert';

List<UpdatePartBResponse> updatePartBResponseFromJson(String str) {
  final jsonData = json.decode(str);
  if (jsonData["data"] != null && jsonData["data"] is List) {
    return List<UpdatePartBResponse>.from(
        jsonData["data"].map((x) => UpdatePartBResponse.fromJson(x)));
  }
  return [];
}

class UpdatePartBResponse {
  final int srNo;
  final String response;
  final String ewayBillNo;
  final String entryDate;
  final String vehicleNo;
  final String dockno;
  final int status;
  final String errorMsg;
  final dynamic tcno;

  UpdatePartBResponse({
    required this.srNo,
    required this.response,
    required this.ewayBillNo,
    required this.entryDate,
    required this.vehicleNo,
    required this.dockno,
    required this.status,
    required this.errorMsg,
    this.tcno,
  });

  factory UpdatePartBResponse.fromJson(Map<String, dynamic> json) => UpdatePartBResponse(
        srNo: json["srNo"] ?? 0,
        response: json["response"] ?? "",
        ewayBillNo: json["ewayBillNo"] ?? "",
        entryDate: json["entryDate"] ?? "",
        vehicleNo: json["vehicleNo"] ?? "",
        dockno: json["dockno"] ?? "",
        status: json["status"] ?? 0,
        errorMsg: json["errorMsg"] ?? "",
        tcno: json["tcno"],
      );
}

class PartBInnerResponse {
  final Results results;

  PartBInnerResponse({required this.results});

  factory PartBInnerResponse.fromJson(Map<String, dynamic> json) => PartBInnerResponse(
        results: Results.fromJson(json["results"]),
      );
}

class Results {
  final Message message;
  final String status;
  final int code;

  Results({required this.message, required this.status, required this.code});

  factory Results.fromJson(Map<String, dynamic> json) => Results(
        message: Message.fromJson(json["message"]),
        status: json["status"],
        code: json["code"],
      );
}

class Message {
  final String vehUpdDate;
  final String validUpto;
  final bool error;
  final String url;

  Message({required this.vehUpdDate, required this.validUpto, required this.error, required this.url});

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        vehUpdDate: json["vehUpdDate"] ?? "",
        validUpto: json["validUpto"] ?? "",
        error: json["error"] ?? false,
        url: json["url"] ?? "",
      );
}
