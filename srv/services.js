const cds = require('@sap/cds');

class ProcessorService extends cds.ApplicationService {

  init() {
    this.before("READ", "Incidents", async (req) => {
      console.log("Restrict check -> user:", req.user);
      console.log("Restrict check -> supplierids List:", req.user?.attr?.supplierids);
      console.log("Restrict check -> supplierid:", req.user?.attr?.supplierid);

      console.log("Incoming query:", JSON.stringify(req.query, null, 2));
    });

    return super.init();
  }
}

module.exports = { ProcessorService };
