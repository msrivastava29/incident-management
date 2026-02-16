# Incident Management System

A SAP CAP-based incident management application using custom schema with ias authorization, and AMS integration.

## Project Overview

This application manages support incidents with the following key features:

- **IAS Integration**: Custom schema with supplier-specific user attributes
- **Authorization Management System (AMS)**: Role-based access control with custom policies
- **CAP Framework**: Built on SAP Cloud Application Programming Model
- **UI5 Frontend**: Fiori Elements-based user interface

## Architecture

### Entities
- **Incidents**: Support tickets with customer, status, urgency, and supplier information
- **Customers**: Customer master data with contact information
- **Status/Urgency**: Code lists for incident classification

### Security Model
- Users are restricted to incidents based on their `supplierid` attribute
- Custom authorization policies defined in AMS DCL files
- Expression-based attribute mapping for fine-grained access control

## Deployment Instructions

### Prerequisites
- Node.js (v16 or higher)
- SAP CLI tools
- Access to SAP BTP subaccount
- IAS tenant with admin permissions

### Local Development

1. **Install dependencies**
   ```bash
   npm install
   ```

2. **Start development server**
   ```bash
   cds watch
   ```

3. **Access application**
   - Open http://localhost:4004
   - Use sample data for testing

### Cloud Deployment

1. **Build the application**
   ```bash
   npm run build
   ```

2. **Deploy to SAP BTP**
   ```bash
   cf push
   ```

3. **Deploy MTA archive**
   ```bash
   mbt build
   cf deploy mta_archives/incident-management_1.0.0.mtar
   ```

## IAS Custom Schema Configuration

### Step 1: Create Custom Schema

1. Open IAS Admin Console
2. Navigate to **Applications & Resources** > **Schemas**
3. Create new schema with the following attributes:

```json
{
  "schemas": ["urn:ietf:params:scim:schemas:core:2.0:User"],
  "attributes": [
    {
      "name": "supplierid",
      "type": "string",
      "description": "Supplier identifier for user",
      "required": false,
      "mutability": "readWrite"
    }
  ]
}
```

### Step 2: Configure Application

1. Navigate to **Applications & Resources** > **Applications**
2. Select your application
3. Go to **Assertion Attributes** tab
4. Add new assertion attribute:
   - **Attribute Name**: `supplierid`
   - **Source**: Custom Attribute
   - **Value**: `${user.supplierid}`

### Step 3: Custom Attribute Expression

Configure the following expression for dynamic supplier assignment:

```javascript
// Example expressions for different scenarios:

// Static assignment
"123"

// Based on user email domain
user.email.split("@")[1] === "supplier1.com" ? "SUP001" : 
user.email.split("@")[1] === "supplier2.com" ? "SUP002" : "DEFAULT"

// Based on user groups
user.groups.includes("Supplier_A") ? "SUPA" : 
user.groups.includes("Supplier_B") ? "SUPB" : null

// Based on organizational unit
user.department === "Support Team A" ? "123" : 
user.department === "Support Team B" ? "456" : "DEFAULT"
```

### Step 4: User Assignment

1. Navigate to **User Management**
2. Select users and assign to application
3. Set the `supplierid` custom attribute for each user
4. Verify assertion attributes are correctly mapped

## Application Configuration

### Service Layer (`srv/services.cds`)
```cds
annotate Incidents with @(restrict: [{
    grant: ['READ'],
    to   : 'INCIDENT_SUPPORT',
    where: ($user.supplierid = supplierId)
}]);
```

### AMS Policies (`ams/dcl/cap/basePolicies.dcl`)
The application uses AMS for authorization with custom attributes defined in the DCL files.

### Custom Attributes Annotation
```cds
annotate ProcessorService.Incidents with @ams.attributes: {
    supplierId: (supplierId)
};
```

## Testing the Configuration

1. **Verify IAS Setup**
   - Check assertion attributes in application configuration
   - Ensure users have correct `supplierid` values

2. **Test Access Control**
   - Login with different supplier users
   - Verify each user sees only their incidents
   - Check console logs for restriction debug information

3. **Debug Issues**
   - Enable debug logging in `srv/services.js`
   - Check `$user.supplierid` values in application logs
   - Verify database contains incidents with matching `supplierId`

## Sample Data

The application includes minimal sample data:
- 3 customers
- 2 incidents with different supplier IDs (Test123, 123)
- Status and urgency code lists

## Troubleshooting

### Common Issues

1. **User sees no incidents**
   - Check if `$user.supplierid` matches incident `supplierId`
   - Verify IAS assertion attribute configuration
   - Ensure user has the INCIDENT_SUPPORT role

2. **Attribute mapping errors**
   - Verify custom schema in IAS
   - Check assertion attribute expression syntax
   - Confirm application is using correct attribute name

3. **Authorization errors**
   - Review AMS policy configuration
   - Check service annotations
   - Verify role assignments

## Technology Stack

- **Backend**: SAP CAP (Node.js)
- **Frontend**: SAP UI5 with Fiori Elements
- **Database**: SAP HANA Cloud
- **Security**: IAS + AMS
- **Deployment**: SAP BTP Cloud Foundry
