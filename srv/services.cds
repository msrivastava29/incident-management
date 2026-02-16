using {sap.capire.incidents as my} from '../db/schema';

service ProcessorService {

  entity Incidents as
    projection on my.Incidents {
      *,
      supplierId
    };

  @readonly
  entity Customers as projection on my.Customers;

  annotate ProcessorService.Incidents with @ams.attributes: {supplierId: (supplierId)};
  annotate ProcessorService with @(requires: ['INCIDENT_SUPPORT']);

  annotate Incidents with @(restrict: [{
    grant: ['READ'],
    to   : 'INCIDENT_SUPPORT',
    where: ($user.supplierid = supplierId)
  }]);
}
