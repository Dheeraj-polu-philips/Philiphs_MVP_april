@isTest
public class BP_OHCTestCheck {
    //Declaration of Static Values
    public static final String profileName = 'BP_OHC Integration Agent'; 
    public static final String emailStr = 'Test@philips.com'; 
    public static final String orderBooked = 'orderBooked';
    public static final String periodVal = '2020 Q2';
    public static final String periodVal2 = '2020 Q3';
    public static final String classDes = 'Sonicare Marketing';
    public static final String testDate1 = '2019-12-26 16:00:00';
    public static final String testDate2 = '2019-03-05-12-30-00';
    public static final String testDate3 = '2019-12-28 16:00:00';
    public static final String testDate4 = '2019-03-06-12-30-00';
    public static final String testDate5 = '2020-05-10 16:00:00';
    public static final String testDate6 = '2020-03-05-12-30-00';
    public static final String testDate7 = '2020-10-10 16:00:00';
    public static final String testDate8 = '2020-09-05-12-30-00';
    public static final String testDate9 = '2023-01-01-12-15-00';
    public static final String serialCode1 = '10001-1';
    public static final String serialCode2 = '10002-1';
    public static final String serialCode3 = '10003-1';
    public static final String serialCode4 = '10004-1';
    public static final String serialCode5 = '10005-1';
    
    
    

 // Define a public static method named ohcDataCheckup
    public static testMethod void ohcDataCheckup() {
        // Create a Profile object using the profileName method from BP_TestSetup
        Profile pf = BP_TestSetup.profileName(profileName);
        // Create a new User object with specified first name, last name, and profile ID
         User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        // Insert the newly created User into the database
        insert ohcUser;
         // Execute the following block of code as the created user
        system.runAs(ohcUser) {
            // Retrieve a list of Account objects using the ohcAccount method
            List<Account> accList = BP_TestSetup.ohcAccount();
            
            // Insert the retrieved Account objects into the database
            Insert accList;
            
            // Create a new Contact object with specified last name, associated Account ID, and email
            contact con = new contact(lastName='test', accountID=accList[0].id, email=emailStr);
            
            // Insert the Contact object into the database
            insert con;
            
            // Create a new Opportunity object associated with the first Account in accList
            Opportunity op = BP_TestSetup.ohcOpportunity(accList[0].id, 'Qualify');
            
            // Set the CloseDate for the Opportunity to 5 days from today
            op.CloseDate = System.today() + 5;
            
            // Insert the Opportunity object into the database
            insert op;
            
            // Create another Opportunity object for the same Account with a different stage
            Opportunity op1 = BP_TestSetup.ohcOpportunity(accList[0].id, orderBooked);
            
            // Set the CloseDate for the second Opportunity
            op1.CloseDate = System.today() + 5;
            
            // Insert the second Opportunity into the database
            insert op1;
            
            // Create the first BP_Quota__c record with associated Account ID and period
            BP_Quota__c accQuota1 = new BP_Quota__c(BP_Account__c = accList[0].id, Period__c = periodVal, Quota_Amount__c = 1000, Name = 'test_quota1');
            
            // Create the second BP_Quota__c record with a different period
            BP_Quota__c accQuota2 = new BP_Quota__c(BP_Account__c = accList[0].id, Period__c = periodVal2, Quota_Amount__c = 1000, Name = 'test_quota2');
            
            // Insert both quota records into the database
            insert accQuota1;
            insert accQuota2;
            
            // Create a new Account object with specified properties, including parent Account ID
            Account newAct1 = new Account();
            newAct1.Name = 'child nam'; 
            newAct1.BP_DLS_OHC_Created_Date__c = testDate2;
            newAct1.parentid = accList[1].id;
            newAct1.BillingPostalCode = '90201-2119';
            newAct1.BP_is_OHC_Account__c = true;
            newAct1.BillingCountry = 'United States';
            newAct1.BillingCity = 'California'; 
            newAct1.BillingCountryCode = 'US';
            newAct1.BP_Market__c = 'NAM';
            
            // Insert the new Account into the database
            insert newAct1;
            
            // Create another Opportunity object associated with the newly created Account
            Opportunity opc = BP_TestSetup.ohcOpportunity(newAct1.id, orderBooked);
            
            // Set the CloseDate for this Opportunity
            opc.CloseDate = System.today() + 5;
            
            // Insert this Opportunity into the database
            insert opc;
            
            // Change the parent Account of newAct1 to the first Account in accList
            newAct1.parentid = accList[0].id;
            
            // Update the new Account record in the database
            update newAct1;
            
            // Update the first Opportunity's StageName and CloseDate
            op.StageName = orderBooked;
            op.CloseDate = System.today() + 5;
            
            // Update the Opportunity in the database
            update op;
            
            // Create a new Pricebook2 object to represent a pricebook
            Pricebook2 pb = new Pricebook2(name = 'BP_PriceBook', isActive = true); 
            
            // Insert the Pricebook into the database
            insert pb;
            
            // Initialize a list to hold Order objects
            list<order> ordList = new list<order>();
            
            // Create the first Order object associated with the first Account
            Order order1 = BP_TestSetup.ohcOrder(accList[0].id, '75647362', pb.id);
            
            // Set the CurrencyISOCode for the first Order
            order1.CurrencyISOCode = 'USD';
            
            // Create the second Order object for the same Account
            Order order2 = BP_TestSetup.ohcOrder(accList[0].id, '75647363', pb.id);
            
            // Set the CurrencyISOCode for the second Order
            order2.CurrencyISOCode = 'USD';
            
            // Add both Order objects to the ordList
            ordList.add(order1);
            ordList.add(order2);
            
            // Insert the list of Orders into the database
            insert ordList;
            
            // Retrieve the standard Pricebook ID for future use
            Id pricebookId = Test.getStandardPricebookId();
            
            // Create a Product2 object using a specified part number
            product2 pr = BP_TestSetup.ohcProduct('7504257');
            
            // Insert the Product2 object into the database
            insert pr;
            
            // Initialize a list to hold PricebookEntry objects
            list<PricebookEntry> priceList = new list<PricebookEntry>();
            
            // Create and add PricebookEntry for standard pricebook with CurrencyISOCode
            PriceList.add(new PricebookEntry(Pricebook2Id = pricebookId, Product2Id = pr.Id,
                                             UnitPrice = 10000, IsActive = true, 
                                             CurrencyISOCode = 'USD'));	
            
            // Create and add PricebookEntry for the custom pricebook with CurrencyISOCode
            PriceList.add(new PricebookEntry(Pricebook2Id = pb.Id, Product2Id = pr.Id,
                                             UnitPrice = 10000, IsActive = true, 
                                             CurrencyISOCode = 'USD'));	
            
            // Insert the Pricebook entries into the database
            insert PriceList;
            
            // Retrieve a specific PricebookEntry associated with the Product2 based on its part number
            PricebookEntry tempPBE = [SELECT id FROM PricebookEntry WHERE Product2.BP_Part_No__c = '7504257' AND Pricebook2.Name = 'BP_PriceBook'];
            
            // Start the test context for performance measurement and isolation
            Test.startTest();
            
            // Initialize lists to hold various records for insertion
            list<sObject> allRecord = new list<sObject>();
            list<orderItem> orlList = new list<orderItem>();
            
            // Create order items and add them to the orlList
            orlList.add(BP_TestSetup.ohcOrderItem(testDate1, testDate2, tempPBE.id, serialCode1, pr.id, ordList[0].id));
            orlList.add(BP_TestSetup.ohcOrderItem(testDate3, testDate4, tempPBE.id,serialCode2, pr.id, ordList[0].id));
            orlList.add(BP_TestSetup.ohcOrderItem(testDate5, testDate6, tempPBE.id, serialCode3, pr.id, ordList[0].id));
            orlList.add(BP_TestSetup.ohcOrderItem_2(testDate7,testDate8,serialCode4, pr.id, ordList[0].id));		// Line added for US-2545180
            // Add all created order items to the allRecord list
            allRecord.addAll(orlList);
            
            // Create and add a Task associated with the first Account in accList
            allRecord.add(BP_TestSetup.createTask(accList[0].id)); 
            
            // Create and add an Event associated with the Contact and the first Account
            allRecord.add(BP_TestSetup.createEvent(accList[0].id, con.id));
            
            // Create and add an Activity associated with the Contact and the first Account
            allRecord.add(BP_TestSetup.createActivity(accList[0].id, con.id)); 
            
            // Insert all records in the allRecord list into the database
            insert allRecord;
            
            // Reinitialize the order item list for further operations
            orlList = new list<orderItem>();
            
            String tempDate = '2020-05-18-16-00-00';
            String tempDate2 = '2020-05-18 16:00:00';
            // Create the first order item with specific parameters and set its BP_Invoice_Type__c
            orderItem orderItem1 = BP_TestSetup.ohcOrderItem(tempDate2,tempDate , tempPBE.id, serialCode4, pr.id, ordList[0].id);
            orlList.add(orderItem1);
            
            // Create the second order item with specific parameters and set its BP_Invoice_Type__c
            orderItem orderItem2 = BP_TestSetup.ohcOrderItem(tempDate2, tempDate, tempPBE.id,serialCode5, pr.id, ordList[0].id);
            orlList.add(orderItem2);
            
            // Insert the new order items into the database
            insert orlList;
            
            // Retrieve the associated Opportunity ID from an order item using its invoice number
            orderItem opp = [SELECT BP_Opportunity__c FROM orderItem WHERE BP_Invoice_No__c = :serialCode4 LIMIT 1];
            
            // Initialize a set to hold Opportunity IDs
            set<String> setOp = new Set<String>();
            
            try {
                // Attempt to delete the Opportunity associated with the retrieved order item
                delete [SELECT id FROM opportunity WHERE id = :opp.BP_Opportunity__c];    
            } catch (exception ex) {
                // If deletion fails, initialize a new list for order items
                orlList = new list<orderItem>();
                
                // Retrieve order items associated with the Opportunity and add their IDs to the set
                for (orderItem opr : [SELECT id FROM orderItem WHERE BP_Opportunity__c = :opp.BP_Opportunity__c]) {
                    setOp.add(opr.Id);  // Add order item ID to the set
                    // Create a new order item object with the existing ID and associate it with the current Opportunity
                    orlList.add(new orderItem(id = opr.id, BP_Opportunity__c = op.id));
                }
                // Update the list of order items in the database
                update orlList;    
            }
            
            // Initialize a list to hold order items for further processing
            List<orderItem> orderItem12 = new List<orderItem>();
            orderItem12.add(orderItem1);  // Add the first order item to the list
            orderItem12.add(orderItem2);  // Add the second order item to the list
            
            // Create an Account object to update specific fields
            account accup = new account(id = accList[0].id, BP_Account_Winning_ID__c = accList[1].id, BP_Override_the_Customer_Number__c = true, BP_PowerCerv_Account_Id__c = '11223333444555');
            
            // Update the Account record in the database
            update accup;
            
            // Call a helper method to convert date and time for flow processing
            BP_OHCOpportunityHelper.convertDateTimeForFlow(new list<string>{testDate9});
            
            // Call a trigger helper method to roll up on opportunities based on the collected Opportunity IDs
            BP_OrderitemTriggerHelper.rollUpOnOpp(setOp);
            
            // Call a helper method to capture error logs
            BP_OrderitemTriggerHelper.captureErrorLog('Account', 'Test Error', null);
            
            // Call a helper method to update order line items with the specified order item list
            BP_OrderitemTriggerHelper.updateOLI(new List<List<orderItem>>{orderItem12});
            
            // End the test context, finalizing the test execution
            Test.stopTest();
        }    
    }
    
    //START: US 2700372 and US 2700378
    public static testMethod void ohcDataCheckup2() {
        // Set up a Profile object using a method from BP_TestSetup with a specified profile name
        Profile pf = BP_TestSetup.profileName(profileName);
        
        // Create a new User object with a first name, last name, and associated profile ID
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        
        // Insert the new user into the database
        insert ohcUser;
        
        // Run the following code block as the newly created user
        system.runAs(ohcUser) {
            // Initialize a new list to hold Account objects
            List<Account> accList = New List<Account>();
            
            // Add a new Account object to the list with specified attributes
            accList.add(new Account(
                Name = 'OHC Account Test', BillingPostalCode = '3701',
                BP_is_OHC_Account__c = true, BillingCountry = 'Switzerland',
                BillingCity = 'Minipolis', BillingCountryCode = 'CH',
                BP_Market__c = 'DACH'
            ));
            
            // Add another Account object to the list
            accList.add(new Account(
                Name = 'OHC Account Test3', BillingPostalCode = '3190',
                BP_is_OHC_Account__c = true, BillingCountry = 'Austria',
                BillingCity = 'Minipolis', BillingCountryCode = 'AT',
                BP_Market__c = 'DACH'
            ));
            
            // Add a third Account object to the list
            accList.add(new Account(
                Name = 'OHC Account Test5', BillingPostalCode = 'J6A 2N9',
                BP_is_OHC_Account__c = true, BillingCountry = 'Canada',
                BillingCity = 'Minipolis', BillingCountryCode = 'CA',
                BP_Market__c = 'DACH'
            ));
            
            // Insert all accounts from the list into the database
            Insert accList;
            
            // Create a new Contact associated with the first account in the accList
            contact con = new contact(lastName = 'test', accountID = accList[0].id, email = emailStr);
            
            // Insert the newly created contact into the database
            insert con;
            
            // Create an Opportunity object associated with the first account in the accList
            Opportunity op = BP_TestSetup.ohcOpportunity(accList[0].id, 'Qualify');
            
            // Set the close date for the opportunity to 5 days from today
            op.CloseDate = System.today() + 5;
            
            // Insert the opportunity into the database
            insert op;
            
            // Create a second Opportunity object associated with the first account in the accList
            Opportunity op1 = BP_TestSetup.ohcOpportunity(accList[0].id, orderBooked);
            
            // Set the close date for the second opportunity
            op1.CloseDate = System.today() + 5;
            
            // Insert the second opportunity into the database
            insert op1;
            
            // Create a BP_Quota__c record for the first account in the accList
            BP_Quota__c accQuota1 = new BP_Quota__c(BP_Account__c = accList[0].id, Period__c = periodVal, Quota_Amount__c = 1000, Name = 'test_quota1');
            
            // Create another BP_Quota__c record for the first account
            BP_Quota__c accQuota2 = new BP_Quota__c(BP_Account__c = accList[0].id, Period__c = '2021 Q3', Quota_Amount__c = 1000, Name = 'test_quota2');
            
            // Insert the first quota into the database
            insert accQuota1;
            
            // Insert the second quota into the database
            insert accQuota2;
            
            // Create a new child Account associated with the second account in the accList
            Account newAct1 = new Account();
                newAct1.Name = 'child nam';
                newAct1.BP_DLS_OHC_Created_Date__c = '2018-02-01-08-00-00';
                newAct1.parentid = accList[1].id; 
                newAct1.BillingPostalCode = '37017';
                newAct1.BP_is_OHC_Account__c = true; 
                newAct1.BillingCountry = 'Germany';
                newAct1.BillingCity = 'Minipolis'; 
                newAct1.BillingCountryCode = 'DE';
                newAct1.BP_Market__c = 'DACH';
           
            
            // Insert the new child account into the database
            insert newAct1;
            
            // Create an Opportunity object associated with the new child account
            Opportunity opc = BP_TestSetup.ohcOpportunity(newAct1.id, orderBooked);
            
            // Set the close date for the new opportunity
            opc.CloseDate = System.today() + 5;
            
            // Insert the new opportunity into the database
            insert opc;
            
            // Change the parent of the new account to the first account in the accList
            newAct1.parentid = accList[0].id;
            
            // Update the child account with the new parent ID
            update newAct1;
            
            // Update the stage name and close date for the first opportunity
            op.StageName = orderBooked;
            op.CloseDate = System.today() + 5;
            
            // Update the first opportunity in the database
            update op;
            
            // Create a new Pricebook2 object and insert it into the database
            Pricebook2 pb = new Pricebook2(name = 'BP_PriceBook', isActive = true);
            insert pb;
            
            // Initialize a list to hold Order objects
            list<order> ordList = new list<order>();
            
            // Create the first Order object associated with the first account
            Order order1 = BP_TestSetup.ohcOrder(accList[0].id, '75647362', pb.id);
            
            // Set the currency for the first order
            order1.CurrencyISOCode = 'USD';
            
            // Create the second Order object associated with the first account
            Order order2 = BP_TestSetup.ohcOrder(accList[0].id, '75647363', pb.id);
            
            // Set the currency for the second order
            order2.CurrencyISOCode = 'USD';
            
            // Add both orders to the ordList
            ordList.add(order1);
            ordList.add(order2);
            
            // Insert all orders from the list into the database
            insert ordList;
            
            // Get the standard pricebook ID for later use
            Id pricebookId = Test.getStandardPricebookId();
            
            // Retrieve the RecordTypeId for the Product2 record type named 'BP_Product_Hierarchy'
            ID recId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId();
            
            // Create a new Product2 object with specified attributes
            product2 pr = new product2(
                BP_Class_Description__c = classDes, BP_Class_No__c = 'SC5',
                BP_Commodity_Description__c = classDes, BP_Commodity_No__c = 'SC51',
                BP_Part_No__c = '881648150030', BP_Product_Line__c = 'Sonicare',
                Name = '881648150030', recordTypeId = recId
            );
            
            // Insert the new product into the database
            insert pr;
            
            // Create a new BP_OHC_Products__c record
            BP_OHC_Products__c cs = new BP_OHC_Products__c();
            cs.Name = '881648150030';
            cs.BP_ProductCategory__c = 'PTP Starter Kit';
            
            // Insert the new product record into the database
            insert cs;
            
            // Initialize a list to hold PricebookEntry objects
            list<PricebookEntry> priceList = new list<PricebookEntry>();
            
            // Add a PricebookEntry for the standard pricebook with currency code
            PriceList.add(new PricebookEntry(Pricebook2Id = pricebookId, 
                                             Product2Id = pr.Id, UnitPrice = 10000, 
                                             IsActive = true, CurrencyISOCode = 'USD'));
            
            // Add a PricebookEntry for the custom pricebook with currency code
            PriceList.add(new PricebookEntry(Pricebook2Id = pb.Id, 
                                             Product2Id = pr.Id, UnitPrice = 10000,
                                             IsActive = true, CurrencyISOCode = 'USD'));
            
            // Insert all pricebook entries into the database
            insert PriceList;
            
            // Retrieve a PricebookEntry for the specified product and pricebook
            PricebookEntry tempPBE = [SELECT id FROM PricebookEntry where Product2.BP_Part_No__c = '881648150030' and Pricebook2.Name = 'BP_PriceBook'];
            
            // Start the test context
            Test.startTest();
            
            // Initialize lists to hold sObjects and OrderItem objects
            list<sObject> allRecord = new list<sObject>();
            list<orderItem> orlList = new list<orderItem>();
            
            // Create a new OrderItem associated with the retrieved PricebookEntry
            orlList.add(BP_TestSetup.ohcOrderItem('2019-12-26 17:00:00', '2019-03-07-12-30-00', tempPBE.id, serialCode2, pr.id, ordList[0].id));
            
            // Add all order items to the allRecord list
            allRecord.addAll(orlList);
            
            // Insert all records in the allRecord list into the database
            insert allRecord;
            
            // Create an Account update with a winning account ID
            account accup = new account(id = accList[0].id, BP_Account_Winning_ID__c = accList[1].id);
            
            // Update the account with the new winning ID
            update accup;
            
            // Call a helper method to convert a string date-time to the required format
            BP_OHCOpportunityHelper.convertDateTimeForFlow(new list<string>{'2023-01-02-12-15-00'});
            
            // End the test context
            Test.stopTest();
        }    
    }
    
    
    public static testMethod void ohcDataCheckup3() {
        // Retrieve a Profile object using a predefined setup method with the profileName variable.
        Profile pf = BP_TestSetup.profileName(profileName);
        
        // Create a new User with a specified first name, last name, and associated Profile ID.
        User ohcUser = BP_TestSetup.createUser('firstName', 'LastName', pf.Id);
        
        // Insert the newly created User into the database.
        insert ohcUser;
        
        // Execute the following block of code as the created User (ohcUser).
        system.runAs(ohcUser) {
            // Initialize a new list to hold Account records.
            List<Account> accList = New List<Account>();
            
            // Add a new Account to the list with specified attributes.
                accList.add(new Account(
                Name='OHC Account Test', BillingPostalCode='5654NS',
                BP_is_OHC_Account__c=true, BillingCountry='Netherlands',
                BillingCity='Eindhoven', BillingCountryCode='NL',
                BP_Market__c='DACH'
            )); 
            
            // Add another Account to the list with different attributes.
            accList.add(new Account(
                Name='OHC Account Test3', BillingPostalCode='3190',
                BP_is_OHC_Account__c=true, BillingCountry='Belgium',
                BillingCity='Minipolis', BillingCountryCode='BE',
                BP_Market__c='DACH'
            ));
            
            // Add a third Account to the list with different attributes.
                accList.add(new Account(
                Name='OHC Account Test5', BillingPostalCode='M4Y 2W4',
                BP_is_OHC_Account__c=true, BillingCountry='Canada',
                BillingCity='TORONTO', BillingCountryCode='CA',
                BP_Market__c='DACH'
            )); 
            
            // Insert all Accounts from the list into the database.
            Insert accList;
            
            // Create a new Contact associated with the first Account in the list.
            contact con = new contact(lastName='test', accountID=accList[0].id, email=emailStr);
            
            // Insert the newly created Contact into the database.
            insert con;
            
            // Create a new Opportunity associated with the first Account, using a predefined setup method.
            Opportunity op = BP_TestSetup.ohcOpportunity(accList[0].id, 'Qualify');
            
            // Set the CloseDate of the Opportunity to 5 days from today.
            op.CloseDate = System.today() + 5;
            
            // Insert the Opportunity into the database.
            insert op;
            
            // Create another Opportunity associated with the same Account.
            Opportunity op1 = BP_TestSetup.ohcOpportunity(accList[0].id, orderBooked);
            
            // Set the CloseDate for this Opportunity as well.
            op1.CloseDate = System.today() + 5;
            
            // Insert the second Opportunity into the database.
            insert op1;
            
            // Create a quota record for the first Account with specified attributes.
            BP_Quota__c accQuota1 = new BP_Quota__c(BP_Account__c = accList[0].id, Period__c = periodVal, Quota_Amount__c = 1000, Name = 'test_quota1');
            
            // Create another quota record for the same Account but for a different period.
            BP_Quota__c accQuota2 = new BP_Quota__c(BP_Account__c = accList[0].id, Period__c = '2022 Q3', Quota_Amount__c = 1000, Name = 'test_quota2');
            
            // Insert both quota records into the database.
            insert accQuota1;
            insert accQuota2;
            
            // Mark the second Opportunity as automated.
            op1.BP_Auto_Opportunity__c = true;
            
            // Update the second Opportunity record in the database.
            update op1;
            
            // Create a new child Account associated with the second Account in the list.
            Account newAct1 = new Account();
                newAct1.Name='child nam2';
                newAct1.BP_DLS_OHC_Created_Date__c='2018-02-02-08-00-00';
                newAct1.parentid=accList[1].id;
                newAct1.BillingPostalCode='IV';
                newAct1.BP_is_OHC_Account__c=true;
                newAct1.BillingCountry='United Kingdom';
                newAct1.BillingCity='Minipolis'; 
                newAct1.BillingCountryCode='GB';
                newAct1.BP_Market__c='DACH';
            
            
            // Insert the newly created child Account into the database.
            insert newAct1;
            
            // Create a new Opportunity for the child Account using a predefined setup method.
            Opportunity opc = BP_TestSetup.ohcOpportunity(newAct1.id, orderBooked);
            
            // Set the CloseDate for this Opportunity.
            opc.CloseDate = System.today() + 5;
            
            // Insert the Opportunity for the child Account into the database.
            insert opc;
            
            // Change the parent of the child Account back to the first Account.
            newAct1.parentid = accList[0].id;
            
            // Update the child Account in the database to reflect the new parent.
            update newAct1;
            
            // Update the original Opportunity to reflect a new Stage and other attributes.
            op.StageName = orderBooked;
            op.CloseDate = System.today() + 5;
            op.BP_Auto_Opportunity__c = true;
            
            // Update the original Opportunity in the database.
            update op;
            
            // Create a new Pricebook2 record to represent a pricing structure.
            Pricebook2 pb = new Pricebook2(name='BP_PriceBook', isActive=true);
            
            // Insert the new Pricebook2 into the database.
            insert pb;
            
            // Initialize a list to hold Order records.
            list<Order> ordList = new list<Order>();
            
            // Create the first Order associated with the first Account.
            Order order1 = BP_TestSetup.ohcOrder(accList[0].id, '75647362', pb.id);
            
            // Set the Currency for the first Order.
            order1.CurrencyISOCode = 'USD';
            
            // Create the second Order associated with the same Account.
            Order order2 = BP_TestSetup.ohcOrder(accList[0].id, '75647363', pb.id);
            
            // Set the Currency for the second Order.
            order2.CurrencyISOCode = 'USD';
            
            // Add both Orders to the list.
            ordList.add(order1);
            ordList.add(order2);
            
            // Insert all Orders from the list into the database.
            insert ordList;
            
            // Retrieve the standard Pricebook ID for use in the next steps.
            Id pricebookId = Test.getStandardPricebookId();
            
            // Retrieve the RecordType ID for a specific Product2 record type.
            ID recId = Schema.SObjectType.Product2.getRecordTypeInfosByDeveloperName().get('BP_Product_Hierarchy').getRecordTypeId();
            
            // Create a new Product2 record with specified attributes.
            product2 pr = new product2(
                BP_Class_Description__c = classDes, BP_Class_No__c = 'SC5',
                BP_Commodity_Description__c = classDes, BP_Commodity_No__c = 'SC51',
                BP_Part_No__c = '881648160030', BP_Product_Line__c = 'Sonicare', 
                Name = '881648160030', recordTypeId = recId
            );
            
            // Insert the new Product2 record into the database.
            insert pr;
            
            // Create a new BP_OHC_Products__c record to represent the product.
            BP_OHC_Products__c cs = new BP_OHC_Products__c();
            cs.Name = '881648160030';
            cs.BP_ProductCategory__c = 'BK Refill Products';
            
            // Insert the product record into the database.
            insert cs;
            
            // Initialize a list to hold PricebookEntry records.
            list<PricebookEntry> priceList = new list<PricebookEntry>();
            
            // Add a PricebookEntry for the standard Pricebook with specified attributes.
            PriceList.add(new PricebookEntry(
                Pricebook2Id = pricebookId, 
                Product2Id = pr.Id, UnitPrice = 10000, 
                IsActive = true, CurrencyISOCode = 'USD'
            ));
            
            // Add another PricebookEntry for the custom Pricebook.
            PriceList.add(new PricebookEntry(
                Pricebook2Id = pb.Id, 
                Product2Id = pr.Id, UnitPrice = 10000, 
                IsActive = true, CurrencyISOCode = 'USD'
            ));
            
            // Insert all PricebookEntries from the list into the database.
            insert PriceList;
            
            // Query to get the PricebookEntry associated with the specific Product and Pricebook.
            PricebookEntry tempPBE = [SELECT id FROM PricebookEntry WHERE Product2.BP_Part_No__c = '881648160030' AND Pricebook2.Name = 'BP_PriceBook'];
            
            // Start a test context for bulk operations.
            Test.startTest();
            
            // Initialize a list to hold various records.
            list<sObject> allRecord = new list<sObject>();
            
            // Initialize a list to hold OrderItem records.
            list<OrderItem> orlList = new list<OrderItem>();
            
            // Create an OrderItem associated with the previously inserted Order and Product.
            orlList.add(BP_TestSetup.ohcOrderItem('2019-12-26 18:00:00', '2019-03-08-12-30-00', tempPBE.id, '10001-3', pr.id, ordList[0].id));
            
            // Add all OrderItem records to the main record list.
            allRecord.addAll(orlList);
            
            // Insert all records (OrderItems) into the database.
            insert allRecord;
            
            // Update the first Account with a reference to the second Account's winning ID.
            account accup = new account(id = accList[0].id, BP_Account_Winning_ID__c = accList[1].id);
            
            // Perform the update in the database.
            update accup;
            
            // Call a helper method to convert date-time strings for a flow process.
            BP_OHCOpportunityHelper.convertDateTimeForFlow(new list<string>{'2023-01-03-12-15-00'});
            
            // End the test context for bulk operations.
            Test.stopTest();
        }
    }
    
    //END :US 2700372 and US 2700378
    
}