const cds = require('@sap/cds')

class ProcessorService extends cds.ApplicationService {
  /** Registering custom event handlers */
  init() {
    this.before("UPDATE", "Incidents", (req) => this.onUpdate(req));
    this.before("CREATE", "Incidents", (req) => this.changeUrgencyDueToSubject(req.data));
    this.before("READ", "Incidents", (req) => this.onRead(req));

    return super.init();
  }
  /** Before READ: filter data based on user custom attributes */
  async onRead(req) {
    const userCustom = req.user?.custom; // IAS custom attributes
    const userRole = userCustom?.role;   // example: "support", "manager", etc.

    // Example: filter incidents by department from IAS
    // if (userCustom?.department) {
    //   req.query.where({ department: userCustom.department });
    // }
    console.log('************Custom Attr************', req.user)
    // Optional: log the user info for debugging
    console.log(`*******User ${req.user.id} with role ${userRole} reading incidents`);
  }
  changeUrgencyDueToSubject(data) {
    let urgent = data.title?.match(/urgent/i)
    if (urgent) data.urgency_code = 'H'
  }

  /** Custom Validation */
  async onUpdate(req) {
    let closed = await SELECT.one(1).from(req.subject).where`status.code = 'C'`
    if (closed) req.reject`Can't modify a closed incident!`
  }
}
module.exports = { ProcessorService }
