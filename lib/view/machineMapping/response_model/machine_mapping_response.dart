import 'package:flutter/material.dart';

class MachineMappingResponse {
  List<MachineMapping>? machineMappingList;

  MachineMappingResponse({this.machineMappingList});

  MachineMappingResponse.fromJson(Map<String, dynamic> json) {
    // In your project, ApiService usually returns the data inside 'ApiResponseData'
    if (json['machineMappingList'] != null) {
      machineMappingList = <MachineMapping>[];
      json['machineMappingList'].forEach((v) {
        machineMappingList!.add(MachineMapping.fromJson(v));
      });
    }
  }
}

class MachineMapping {
  String? partCode;
  String? partDescription;
  String? machine;
  String? machineName;
  int? preference;
  int? machineEfficiency;
  int? setupTime;
  int? cycleTime;
  int? outputUnits;
  String? tool;
  String? opType;
  String? operation;
  String? operationName;
  int? seqNo;

  MachineMapping({
    this.partCode,
    this.partDescription,
    this.machine,
    this.machineName,
    this.preference,
    this.machineEfficiency,
    this.setupTime,
    this.cycleTime,
    this.outputUnits,
    this.tool,
    this.opType,
    this.operation,
    this.operationName,
    this.seqNo,
  });

  MachineMapping.fromJson(Map<String, dynamic> json) {
    partCode = json['partCode']?.toString();
    partDescription = json['partDescription']?.toString();
    machine = json['machine']?.toString();
    machineName = json['machineName']?.toString();
    preference = json['preference'];
    machineEfficiency = json['machineEfficiency'];
    setupTime = json['setupTime'];
    cycleTime = json['cycleTime'];
    outputUnits = json['outputUnits'];
    tool = json['tool']?.toString();
    opType = json['opType']?.toString();
    operation = json['operation']?.toString();
    operationName = json['operationName']?.toString();
    seqNo = json['seqNo'];
  }
}