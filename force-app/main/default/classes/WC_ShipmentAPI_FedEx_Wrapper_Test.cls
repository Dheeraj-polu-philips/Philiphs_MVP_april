@isTest
public class WC_ShipmentAPI_FedEx_Wrapper_Test {

    @testSetup
    static void setupUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniqueUsername = 'fedexuser_' + DateTime.now().getTime() + '@example.com';

        User u = new User(
            Alias = 'fedex',
            Email = 'fedexuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'FedExUser',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = uniqueUsername
        );
        insert u;
    }

    @isTest
    static void testWrapperConstruction() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'fedex' LIMIT 1];
        System.runAs(testUser) {
            Test.startTest();

            WC_ShipmentAPI_FedEx_Wrapper.Contact shipperContact = new WC_ShipmentAPI_FedEx_Wrapper.Contact();
            shipperContact.companyName = 'Test Company';
            shipperContact.personName = 'John Doe';
            shipperContact.phoneNumber = '1234567890';

            WC_ShipmentAPI_FedEx_Wrapper.Address shipperAddress = new WC_ShipmentAPI_FedEx_Wrapper.Address();
            shipperAddress.city = 'Bangalore';
            shipperAddress.countryCode = 'IN';
            shipperAddress.postalCode = '560001';
            shipperAddress.stateOrProvinceCode = 'KA';
            shipperAddress.streetLines = new List<String>{'123 MG Road'};

            WC_ShipmentAPI_FedEx_Wrapper.Shipper shipper = new WC_ShipmentAPI_FedEx_Wrapper.Shipper();
            shipper.contact = shipperContact;
            shipper.address = shipperAddress;

            WC_ShipmentAPI_FedEx_Wrapper.Contact2 recipientContact = new WC_ShipmentAPI_FedEx_Wrapper.Contact2();
            recipientContact.companyName = 'Recipient Inc';
            recipientContact.personName = 'Jane Smith';
            recipientContact.phoneNumber = '9876543210';

            WC_ShipmentAPI_FedEx_Wrapper.Address2 recipientAddress = new WC_ShipmentAPI_FedEx_Wrapper.Address2();
            recipientAddress.city = 'New York';
            recipientAddress.countryCode = 'US';
            recipientAddress.postalCode = '10001';
            recipientAddress.stateOrProvinceCode = 'NY';
            recipientAddress.streetLines = new List<String>{'456 Broadway'};

            WC_ShipmentAPI_FedEx_Wrapper.Recipients recipient = new WC_ShipmentAPI_FedEx_Wrapper.Recipients();
            recipient.contact = recipientContact;
            recipient.address = recipientAddress;

            WC_ShipmentAPI_FedEx_Wrapper.Weight weight = new WC_ShipmentAPI_FedEx_Wrapper.Weight();
            weight.units = 'KG';
            weight.value = 2.5;

            WC_ShipmentAPI_FedEx_Wrapper.RequestedPackageLineItems packageItem = new WC_ShipmentAPI_FedEx_Wrapper.RequestedPackageLineItems();
            packageItem.weight = weight;

            WC_ShipmentAPI_FedEx_Wrapper.LabelSpecification labelSpec = new WC_ShipmentAPI_FedEx_Wrapper.LabelSpecification();
            labelSpec.imageType = 'PDF';
            labelSpec.labelStockType = 'PAPER_4X6';

            WC_ShipmentAPI_FedEx_Wrapper.AccountNumber accountNum = new WC_ShipmentAPI_FedEx_Wrapper.AccountNumber();
            accountNum.value = '123456789';

            WC_ShipmentAPI_FedEx_Wrapper.ResponsibleParty responsibleParty = new WC_ShipmentAPI_FedEx_Wrapper.ResponsibleParty();
            responsibleParty.accountNumber = accountNum;

            WC_ShipmentAPI_FedEx_Wrapper.Payor payor = new WC_ShipmentAPI_FedEx_Wrapper.Payor();
            payor.responsibleParty = responsibleParty;

            WC_ShipmentAPI_FedEx_Wrapper.ShippingChargesPayment shippingPayment = new WC_ShipmentAPI_FedEx_Wrapper.ShippingChargesPayment();
            shippingPayment.paymentType = 'SENDER';
            shippingPayment.payor = payor;

            WC_ShipmentAPI_FedEx_Wrapper.CommercialInvoice invoice = new WC_ShipmentAPI_FedEx_Wrapper.CommercialInvoice();
            invoice.shipmentPurpose = 'Gift';
            invoice.specialInstructions = 'Handle with care';

            WC_ShipmentAPI_FedEx_Wrapper.CustomsOption customsOption = new WC_ShipmentAPI_FedEx_Wrapper.CustomsOption();
            customsOption.type = 'NON_DOCUMENTS';

            WC_ShipmentAPI_FedEx_Wrapper.Commodities commodity = new WC_ShipmentAPI_FedEx_Wrapper.Commodities();
            commodity.description = 'Books';
            commodity.countryOfManufacture = 'IN';
            commodity.quantity = '2';
            commodity.quantityUnits = 'EA';
            commodity.weight = weight;

            WC_ShipmentAPI_FedEx_Wrapper.TotalCustomsValue customsValue = new WC_ShipmentAPI_FedEx_Wrapper.TotalCustomsValue();
            customsValue.amount = 50.00;
            customsValue.curr = 'USD';

            WC_ShipmentAPI_FedEx_Wrapper.customsClearanceDetail customsDetail = new WC_ShipmentAPI_FedEx_Wrapper.customsClearanceDetail();
            customsDetail.commercialInvoice = invoice;
            customsDetail.customsOption = customsOption;
            customsDetail.commodities = new List<WC_ShipmentAPI_FedEx_Wrapper.Commodities>{commodity};
            customsDetail.totalCustomsValue = customsValue;

            WC_ShipmentAPI_FedEx_Wrapper.RequestedShipment shipment = new WC_ShipmentAPI_FedEx_Wrapper.RequestedShipment();
            shipment.blockInsightVisibility = true;
            shipment.labelSpecification = labelSpec;
            shipment.packagingType = 'YOUR_PACKAGING';
            shipment.pickupType = 'REGULAR_PICKUP';
            shipment.recipients = new List<WC_ShipmentAPI_FedEx_Wrapper.Recipients>{recipient};
            shipment.requestedPackageLineItems = new List<WC_ShipmentAPI_FedEx_Wrapper.RequestedPackageLineItems>{packageItem};
            shipment.serviceType = 'FEDEX_GROUND';
            shipment.shipDatestamp = Date.today();
            shipment.shipper = shipper;
            shipment.shippingChargesPayment = shippingPayment;
            shipment.customsClearanceDetail = customsDetail;

            WC_ShipmentAPI_FedEx_Wrapper wrapper = new WC_ShipmentAPI_FedEx_Wrapper();
            wrapper.accountNumber = new WC_ShipmentAPI_FedEx_Wrapper.AccountNumber2();
            wrapper.accountNumber.value = '987654321';
            wrapper.labelResponseOptions = 'URL_ONLY';
            wrapper.requestedShipment = shipment;

            Test.stopTest();

            // Assertions
            System.assertEquals('987654321', wrapper.accountNumber.value);
            System.assertEquals('FEDEX_GROUND', wrapper.requestedShipment.serviceType);
            System.assertEquals('Books', wrapper.requestedShipment.customsClearanceDetail.commodities[0].description);
            System.assertEquals('Test Company', wrapper.requestedShipment.shipper.contact.companyName);
            System.assertEquals('Recipient Inc', wrapper.requestedShipment.recipients[0].contact.companyName);
        }
    }
}