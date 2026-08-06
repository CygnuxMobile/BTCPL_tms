import 'dart:convert';

String prepareTHCFullRequestToJson(PrepareTHCFullRequest data) => json.encode(data.toJson());

class PrepareTHCFullRequest {
  final String mandocno;
  final String docdt;
  final String actualDeptDateTime;
  final String toHubLast;
  final String toHubNext;
  final String loader;
  final String routeMode;
  final String routeCode;
  final String routeName;
  final String seal;
  final String outRemark;
  final String tripsheetno;
  final int toTLoadPkgs;
  final double toTLoadActwt;
  final int toTDkt;
  final String vendorcode;
  final String vendorname;
  final String panNo;
  final bool isAttechedVendor;
  final bool isContractualVendor;
  final String vehicleNo;
  final String vehicleType;
  final String ftltyPe;
  final String ismktVeh;
  final String engineNo;
  final String chasisNo;
  final String rcBookNo;
  final String registrationDt;
  final String vehprmdt;
  final String insuranceValDt;
  final String fitnessValDt;
  final double capacity;
  final double wtloaded;
  final double usedcapacity;
  final String ovleDYn;
  final double startKm;
  final String driverName;
  final String licenseNo;
  final String issueByRto;
  final String valdityDate;
  final String mobileno;
  final String advloc;
  final String balloc;
  final String balamtbrcd;
  final String fromCity;
  final String toCity;
  final String isBcProcess;
  final String baseUserName;
  final String baseCompanyCode;
  final String baseLocationCode;
  final String baseFinYear;
  final String docType;
  final int schG01;
  final int schG02;
  final int schG03;
  final int schG04;
  final List<TcListItem> tcList;

  PrepareTHCFullRequest({
    required this.mandocno,
    required this.docdt,
    required this.actualDeptDateTime,
    required this.toHubLast,
    required this.toHubNext,
    required this.loader,
    required this.routeMode,
    required this.routeCode,
    required this.routeName,
    required this.seal,
    required this.outRemark,
    required this.tripsheetno,
    required this.toTLoadPkgs,
    required this.toTLoadActwt,
    required this.toTDkt,
    required this.vendorcode,
    required this.vendorname,
    required this.panNo,
    required this.isAttechedVendor,
    required this.isContractualVendor,
    required this.vehicleNo,
    required this.vehicleType,
    required this.ftltyPe,
    required this.ismktVeh,
    required this.engineNo,
    required this.chasisNo,
    required this.rcBookNo,
    required this.registrationDt,
    required this.vehprmdt,
    required this.insuranceValDt,
    required this.fitnessValDt,
    required this.capacity,
    required this.wtloaded,
    required this.usedcapacity,
    required this.ovleDYn,
    required this.startKm,
    required this.driverName,
    required this.licenseNo,
    required this.issueByRto,
    required this.valdityDate,
    required this.mobileno,
    required this.advloc,
    required this.balloc,
    required this.balamtbrcd,
    required this.fromCity,
    required this.toCity,
    required this.isBcProcess,
    required this.baseUserName,
    required this.baseCompanyCode,
    required this.baseLocationCode,
    required this.baseFinYear,
    required this.docType,
    required this.schG01,
    required this.schG02,
    required this.schG03,
    required this.schG04,
    required this.tcList,
  });

  Map<String, dynamic> toJson() => {
    "mandocno": mandocno,
    "docdt": docdt,
    "actualDeptDateTime": actualDeptDateTime,
    "toHubLast": toHubLast,
    "toHubNext": toHubNext,
    "loader": loader,
    "routeMode": routeMode,
    "routeCode": routeCode,
    "routeName": routeName,
    "seal": seal,
    "outRemark": outRemark,
    "tripsheetno": tripsheetno,
    "toT_LOAD_PKGS": toTLoadPkgs,
    "toT_LOAD_ACTWT": toTLoadActwt,
    "toT_DKT": toTDkt,
    "vendorcode": vendorcode,
    "vendorname": vendorname,
    "pan_No": panNo,
    "isAttechedVendor": isAttechedVendor,
    "isContractualVendor": isContractualVendor,
    "vehicleNo": vehicleNo,
    "vehicle_Type": vehicleType,
    "ftltyPe": ftltyPe,
    "ismktVeh": ismktVeh,
    "engineNo": engineNo,
    "chasisNo": chasisNo,
    "rcBookNo": rcBookNo,
    "registrationDt": registrationDt,
    "vehprmdt": vehprmdt,
    "insuranceValDt": insuranceValDt,
    "fitnessValDt": fitnessValDt,
    "capacity": capacity,
    "wtloaded": wtloaded,
    "usedcapacity": usedcapacity,
    "ovleD_YN": ovleDYn,
    "startKM": startKm,
    "driver_Name": driverName,
    "license_No": licenseNo,
    "issue_By_RTO": issueByRto,
    "valdity_date": valdityDate,
    "mobileno": mobileno,
    "advloc": advloc,
    "balloc": balloc,
    "balamtbrcd": balamtbrcd,
    "from_City": fromCity,
    "to_City": toCity,
    "isBCProcess": isBcProcess,
    "baseUserName": baseUserName,
    "baseCompanyCode": baseCompanyCode,
    "baseLocationCode": baseLocationCode,
    "baseFinYear": baseFinYear,
    "doc_Type": docType,
    "schG01": schG01,
    "schG02": schG02,
    "schG03": schG03,
    "schG04": schG04,
    "tcList": List<dynamic>.from(tcList.map((x) => x.toJson())),
  };
}

class TcListItem {
  final String tcno;
  final String totaLDockets;
  final String loadpkgsno;
  final String loadactuwt;
  final String loadcftwt;
  final String sourceHub;
  final String toHubNext;
  final String thcdt;
  final String routeCode;
  final String routeName;
  final String vehicleNo;
  final String actualDeptDate;
  final String actualDeptTime;
  final String pkgsno;
  final String actuwt;

  TcListItem({
    required this.tcno,
    required this.totaLDockets,
    required this.loadpkgsno,
    required this.loadactuwt,
    required this.loadcftwt,
    required this.sourceHub,
    required this.toHubNext,
    required this.thcdt,
    required this.routeCode,
    required this.routeName,
    required this.vehicleNo,
    required this.actualDeptDate,
    required this.actualDeptTime,
    required this.pkgsno,
    required this.actuwt,
  });

  Map<String, dynamic> toJson() => {
    "tcno": tcno,
    "totaL_DOCKETS": totaLDockets,
    "loadpkgsno": loadpkgsno,
    "loadactuwt": loadactuwt,
    "loadcftwt": loadcftwt,
    "sourceHub": sourceHub,
    "toHubNext": toHubNext,
    "thcdt": thcdt,
    "routeCode": routeCode,
    "routeName": routeName,
    "vehicleNo": vehicleNo,
    "actualDeptDate": actualDeptDate,
    "actualDeptTime": actualDeptTime,
    "pkgsno": pkgsno,
    "actuwt": actuwt,
  };
}
