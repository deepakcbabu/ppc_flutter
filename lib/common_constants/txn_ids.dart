// ignore_for_file: constant_identifier_names

class TxnID {
  // Login TXNID
  static const String login = "CRE_USER_LOGIN";
  // User Permission TXNID
  static const String userpermission = "LOGIN_COMPONENT_GET";
  static const String menuPermissionList = "PRODUCTION_REPORTING_INIT";

  //Quick Transfer
  static const String quickTransfer = "QUICK_TRANSFER_MATERIAL_GET";
  static const String getFacilityLocation = "TRANSFER_FACILITY_LOCATION_GET";
  static const String productLookupInit = "PRODUCT_LOOKUP_INIT";
  // static const String transferGetDetails = "TRANSFER_GET_DETAIL";
  static const String transferSubmit = "TRANSFER_MATERIAL";
  static const String transferDownloadPDF = "GET_TRANSFER_OUT_PDF";
  static const String toFacility = "ORG_GET_FACILITY";
  static const String getOrganization = "ORGANISATION_DROPDOWN";

  // Search Production Reporting
  static const String getFacility = "SHIPMENT_GET_FACILITY";
  static const String getWorkcenter = "WORK_CENTER_GET";
  static const String getShift = "PROD_SHIFT_INIT";
  static const String searchProdReporting = "SEARCH_PROD_REPORTING";
  static const String getMachineNumber = "PROD_MACHINE_NUMBER_INIT";
  static const String getProducts = "PROD_PRODUCT_ID_INIT";
  static const String getDownTimeReason = "PROD_DOWNTIME_REASON";
  static const String searchProductionReportingAPI = "SEARCH_PROD_REPORTING";
  //. Create Production Reporting
  static const String createToolList = "GET_PRODUCT_TOOLS";
  static const String operatorInspectedBy = "PROD_WC_INIT";
  static const String rejectReasonDropDown = "PROD_REJECTION_REASON";
  static const String reWorkReasonDropDown = "PROD_REWORK_REASON";
  // View Production Reporting
  static const String editReporting = "VIEW_PROD_REPORTING";
  static const String removeTableAPI = "UPDATE_PRODUCTION_STATUS";
  static const String cancelConsumption = "CANCEL_CONSUMPTION_DETAIL";
  static const String downLoadProductionRunPdf = 'GET_PRODUCTION_RUN_PDF';
  // create Consumer Reporting
  static const String createReporting = "CREATE_QUICK_PRODUCTION_RUN";
  static const String getConsumptionProduct = "GET_PRODUCT_DROPDOWN";
  static const String getBomAddtionalItem = "GET_BOM_ADDITIONAL_ITEM";
  static const String getBomItem = "GET_BOM_ITEMS";
  static const String getAddScarp = "GET_ADDITIONAL_SCRAP_LIST";
  static const String getAddScarpDetails = "GET_SCRAP_DETAILS";
  static const String submitBomItem = "CREATE_BOM_ITEM";
  static const String viewSummary = "VIEW_SUMMARY";
  static const String finalComplete = "UPDATE_REMARKS";
  static const String completeConsumption = "COMPLETE_CONSUMPTION_DETAIL";
  static const String removeConsumerAPI = "REMOVE_PROD_RUN_CUSTOM";

  // view Consumption Reporting
  static const String viewConsumptionReporting = "GET_CONSUMPTION_DETAILS";

  // Transfer Screen
  static const String transferGetDetails = "TRANSFER_GET_DETAIL";
  static const String searchProductIdLookUp = "PRODUCT_LOOKUP_LIST";
  static const String transferFromFacility = "TRANSFER_INIT";
  static const String transferFromLocation = "TRANSFER_FACILITY_LOCATION_GET";
  static const String transferSubmitData = "TRANSFER_MATERIAL";

  //pagination
  static const List<String> pageList = ['10', '20', '30', '50', '100', '200'];

  //Production Reporting IoT
  static const String getIotData = "GET_PRODUCTION_RUN_DATA_IOT";
  static const String createIotData = "CREATE_QUICK_PRODUCTION_RUN_IOT";

  // Machine Mapping
  static const String getMachineMappingList = "GET_MACHINE_MAPPING_LIST";
  static const String getMachineMappingInit = "MAC_MAP_INIT";
  static const String createMachineMapping = "CREATE_MACHINE_MAPPING";
  static const String updateMachineMapping = "UPDATE_MACHINE_MAPPING";
  static const String deleteMachineMapping = "DELETE_MACHINE_MAPPING";

  // Part Schedule
  static const String GET_PART_SCHEDULE_LIST = "GET_PART_SCHEDULE_LIST";
  static const String GET_ORDER_LIST_PART_SCHEDULE =
      "GET_ORDER_LIST_PART_SCHEDULE";
  static const String GET_ORDER_PRODUCT_LIST_PART_SCHEDULE =
      "GET_ORDER_PRODUCT_LIST_PART_SCHEDULE";
  static const String CREATE_PART_SCHEDULE = "CREATE_PART_SCHEDULE";
  static const String UPDATE_PART_SCHEDULE = "UPDATE_PART_SCHEDULE";
  static const String DELETE_PART_SCHEDULE = "DELETE_PART_SCHEDULE";
  static const String runMrp = "RUN_MRP";

  // MRP Output
  static const String getMrpList = "GET_MRP_LIST";
  static const String createRequirement = "CREATE_REQUIREMENT";
  static const String getRequirementType = "GET_REQUIREMENT_TYPE_INIT";

  // Plan
  static const String getPartPlanList = "GET_PART_PLAN_LIST";
  static const String createPartPlan = "CREATE_PART_PLAN";
  static const String updatePartPlan = "UPDATE_PART_PLAN";
  static const String deletePartPlan = "DELETE_PART_PLAN";
  static const String createPartPlanMrp = "CREATE_PART_PLAN_MRP";
  static const String runCrpPlan = "RUN_CRP_PLAN";

  // Holidays
  static const String GET_HOLIDAYS_LIST = "GET_HOLIDAYS_LIST";
  static const String CREATE_HOLIDAYS = "CREATE_HOLIDAYS";
  static const String UPDATE_HOLIDAYS = "UPDATE_HOLIDAYS";
  static const String DELETE_HOLIDAYS = "DELETE_HOLIDAYS";
}
