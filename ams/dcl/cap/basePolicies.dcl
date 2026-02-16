
// ---------------------------------HEADER_START-----------------------------------------------
// Generated from a CAP model by the SAP AMS Plugin (@sap/ams) 3.3.0
// hash of generated content: 8a2bd27ec778d9ede679e9b190f09015cf1d0fa06b0b2ae4ef13896252bdfd67
// ----------------------------------HEADER_END------------------------------------------------

POLICY INCIDENT_SUPPORT{
	ASSIGN ROLE INCIDENT_SUPPORT WHERE supplierId IS NOT RESTRICTED;
}

POLICY INCIDENT_SUPPORT_SCENARIO_1_WORKING {
   USE INCIDENT_SUPPORT RESTRICT supplierId = 'Inverter';
}

POLICY INCIDENT_SUPPORT_SCENARIO_2_WORKING {
   USE INCIDENT_SUPPORT RESTRICT supplierId IN ('Inverter', 'Test123', 'Test124', 'Test12');
}

POLICY INCIDENT_SUPPORT_SCENARIO_1_NOT_WORKING {
   USE INCIDENT_SUPPORT RESTRICT supplierId = $user.supplierid;
}

POLICY INCIDENT_SUPPORT_SCENARIO_2_NOT_WORKING {
   USE INCIDENT_SUPPORT RESTRICT supplierId IN $user.supplierids;
}