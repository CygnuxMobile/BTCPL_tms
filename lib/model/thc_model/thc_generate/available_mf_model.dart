import 'dart:convert';

AvailableMFResponse availableMFResponseFromJson(String str) => AvailableMFResponse.fromJson(json.decode(str));

class AvailableMFResponse {
  final int statusCode;
  final int status;
  final AvailableMFData data;
  final dynamic errors;
  final String message;

  AvailableMFResponse({
    required this.statusCode,
    required this.status,
    required this.data,
    this.errors,
    required this.message,
  });

  factory AvailableMFResponse.fromJson(Map<String, dynamic> json) => AvailableMFResponse(
    statusCode: json["statusCode"] ?? 0,
    status: json["status"] ?? 0,
    data: AvailableMFData.fromJson(json["data"] ?? {}),
    errors: json["errors"],
    message: json["message"] ?? "",
  );
}

class AvailableMFData {
  final List<AvailableMFItem> mfLists;

  AvailableMFData({
    required this.mfLists,
  });

  factory AvailableMFData.fromJson(Map<String, dynamic> json) => AvailableMFData(
    mfLists: json["mfLists"] != null 
        ? List<AvailableMFItem>.from(json["mfLists"].map((x) => AvailableMFItem.fromJson(x)))
        : [],
  );
}

class AvailableMFItem {
  final String tcno;
  final String manual;
  final String tcbr;
  final String tCDate;
  final String toBhCode;
  final int totDkt;
  final String packages;
  final String weight;
  final int totLoadPkgs;
  final double totLoadActwt;
  final String myRouteName;
  final String tcdtDdmmyyyy;

  AvailableMFItem({
    required this.tcno,
    required this.manual,
    required this.tcbr,
    required this.tCDate,
    required this.toBhCode,
    required this.totDkt,
    required this.packages,
    required this.weight,
    required this.totLoadPkgs,
    required this.totLoadActwt,
    required this.myRouteName,
    required this.tcdtDdmmyyyy,
  });

  factory AvailableMFItem.fromJson(Map<String, dynamic> json) => AvailableMFItem(
    tcno: json["tcno"] ?? "",
    manual: json["manual"] ?? "",
    tcbr: json["tcbr"] ?? "",
    tCDate: json["tC_Date"] ?? "",
    toBhCode: json["toBH_CODE"] ?? "",
    totDkt: json["toT_DKT"] ?? 0,
    packages: json["packages"] ?? "",
    weight: json["weight"] ?? "",
    totLoadPkgs: json["toT_LOAD_PKGS"] ?? 0,
    totLoadActwt: (json["toT_LOAD_ACTWT"] ?? 0).toDouble(),
    myRouteName: json["myRouteName"] ?? "",
    tcdtDdmmyyyy: json["tcdt_ddmmyyyy"] ?? "",
  );
}
