@isTest(SeeAllData = false)
public class B2C_ReplacementOrderInvokeServiceTest
{
    static testMethod void replacementOrderSrvcTest1()
    {
        Account workShop = B2C_TestDataUtility.getWorkShop();
        Account pAcc = B2C_TestDataUtility.getPersonAcc();
        Account dAcc = B2C_TestDataUtility.getDealerAcc();
        pAcc.personOtherCountry = 'Brazil';
        pAcc.personOtherCountryCode = 'BR';
        dAcc.BillingCountry = 'Brazil';
        dAcc.BillingCountryCode = 'BR';
        List<account> allAcc = new List<account>();
        allAcc.add(dAcc);
        allAcc.add(pAcc);
        update allAcc;
        system.assertequals(allAcc[0].Name,'Test Dealer');
        product2 prod = B2C_TestDataUtility.getWOProd();
        prod.Product_Country__c = 'BR';
        update prod;
        system.assertequals(prod.Name,'456654');
        Asset woBAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
        Asset woPAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
    
        list<case> roBCaseLst = B2C_TestDataUtility.getROCase(prod, dAcc, workShop, woBAsset);
        
        for(case cs: roBCaseLst)
        {
            cs.RO_Sales_Info__c = 'ROSI2342';
            cs.RO_Sold_To__c = 'ROST2342';
            cs.RO_Ship_To__c = 'ROSHT2342';
            cs.Currency_Code__c = 'EUR';
            cs.Consumer_Contribution_Amount__c = 50000;
            cs.Product__c = prod.Id;
            cs.Work_Order_Warranty__c = 'In Warranty';
            cs.Ship_To_Consumer__c = false;
        }
        update roBCaseLst;
        system.assertequals(roBCaseLst[0].Product__r.name,null);
        
        test.startTest();
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roBCaseLst[0].id);
        test.stopTest();
    }
    
    static testMethod void replacementOrderSrvcTest2()
    {
        Account workShop = B2C_TestDataUtility.getWorkShop();
        Account pAcc = B2C_TestDataUtility.getPersonAcc();
        Account dAcc = B2C_TestDataUtility.getDealerAcc();
        pAcc.personOtherCountry = 'Brazil';
        pAcc.personOtherCountryCode = 'BR';
        dAcc.BillingCountry = 'Brazil';
        dAcc.BillingCountryCode = 'BR';
        List<account> allAcc = new List<account>();
        allAcc.add(dAcc);
        allAcc.add(pAcc);
        update allAcc;
        system.assertequals(allAcc[0].Name,'Test Dealer');
        product2 prod = B2C_TestDataUtility.getWOProd();
        prod.Product_Country__c = 'BR';
        update prod;
        system.assertequals(prod.Name,'456654');
        Asset woBAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
        Asset woPAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
        list<case> roPCaseLst = B2C_TestDataUtility.getROCase(prod, pAcc, workShop, woPAsset);
        for(case cs: roPCaseLst)
        {
            cs.RO_Sales_Info__c = 'ROSI2342';
            cs.RO_Sold_To__c = 'ROST2342';
            cs.RO_Ship_To__c = 'ROSHT2342';
            cs.Currency_Code__c = 'EUR';
            cs.Consumer_Contribution_Amount__c = 50000;
            cs.Product__c = prod.Id;
            cs.Work_Order_Warranty__c = 'In Warranty';
        }
        roPCaseLst[0].Ship_To_Consumer__c = true;
        roPCaseLst[1].Ship_To_Consumer__c = false;
        //update roPCaseLst;
        
        test.startTest();
        update roPCaseLst;
        system.assertequals(roPCaseLst[0].Product__r.name,null);
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roPCaseLst[0].Id);
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roPCaseLst[1].Id);
        test.stopTest();
    }
    static testMethod void replacementOrderSrvcTest3()
    {
        B2C_CountrySettings__c cs1 = new B2C_CountrySettings__c();
        cs1.Name='IN';
        cs1.Order_Interface__c = 'SAP PIL';
        cs1.Automated_Repl_Order__c = 'Y';
        cs1.Conditions_InWarranty__c = '|||002||';
        cs1.Conditions_OutOfWarranty__c = '|||002||';
        cs1.Default_Currency__c = 'INR';
        cs1.InWarranty_StorageLocation__c = 'SERV';
        cs1.InWarranty_OrderType__c = 'YBFF';
        cs1.OutOfWarranty_StorageLocation__c= 'SERV';
        cs1.OutOfWarranty_orderType__c = 'YBFF';
        cs1.InWarranty_OTC_Number__c = '123';
        insert cs1;
        Account workShop = B2C_TestDataUtility.getWorkShop();
        Account pAcc = B2C_TestDataUtility.getPersonAcc();
        Account dAcc = B2C_TestDataUtility.getDealerAcc();
        pAcc.personOtherCountry = 'India';
        pAcc.personOtherCountryCode = 'IN';
        pAcc.Validated_Home_Address__c = true;
        dAcc.BillingCountry = 'India';
        dAcc.BillingCountryCode = 'IN';
        dAcc.Validated_Home_Address__c = true;
        List<account> allAcc = new List<account>();
        allAcc.add(dAcc);
        allAcc.add(pAcc);
        update allAcc;
        system.assertequals(allAcc[0].Name,'Test Dealer');
        product2 prod = B2C_TestDataUtility.getWOProd();
        prod.Product_Country__c = 'IN';
        update prod;
        system.assertequals(prod.Name,'456654');
        Asset woBAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
        Asset woPAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
        list<case> roPCaseLst = B2C_TestDataUtility.getROCase(prod, pAcc, workShop, woPAsset);
        for(case cs: roPCaseLst)
        {
            cs.RO_Sales_Info__c = 'ROSI2342';
            cs.RO_Sold_To__c = 'ROST2342';
            cs.RO_Ship_To__c = 'ROSHT2342';
            cs.Currency_Code__c = 'INR';
            cs.Consumer_Contribution_Amount__c = 50000;
            cs.Product__c = prod.Id;
            cs.Work_Order_Warranty__c = 'In Warranty';
        }
        roPCaseLst[0].Ship_To_Consumer__c = true;
        roPCaseLst[1].Ship_To_Consumer__c = false;
        update roPCaseLst;
        System.debug('Sujit-->'+roPCaseLst[0].Country__c);
                System.debug('Sujit-->'+roPCaseLst[1].Country__c);
        test.startTest();
        update roPCaseLst;
        system.assertequals(roPCaseLst[0].Product__r.name,null);
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roPCaseLst[0].Id);
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roPCaseLst[1].Id);
        test.stopTest();
    }
    static testMethod void replacementOrderSrvcTest4()
    {
        B2C_CountrySettings__c cs1 = new B2C_CountrySettings__c();
        cs1.Name='IN';
        cs1.Order_Interface__c = 'SAP PIL';
        cs1.Automated_Repl_Order__c = 'Y';
        cs1.Conditions_InWarranty__c = '|||002||';
        cs1.Conditions_OutOfWarranty__c = '|||002||';
        cs1.Default_Currency__c = 'INR';
        cs1.InWarranty_StorageLocation__c = 'SERV';
        cs1.InWarranty_OrderType__c = 'YBFF';
        cs1.OutOfWarranty_StorageLocation__c= 'SERV';
        cs1.OutOfWarranty_orderType__c = 'YBFF';
        cs1.OutOfWarranty_OTC_Number__c = '123';
        insert cs1;
        Account workShop = B2C_TestDataUtility.getWorkShop();
        Account pAcc = B2C_TestDataUtility.getPersonAcc();
        Account dAcc = B2C_TestDataUtility.getDealerAcc();
        pAcc.personOtherCountry = 'India';
        pAcc.personOtherCountryCode = 'IN';
        pAcc.Validated_Home_Address__c = true;
        dAcc.BillingCountry = 'India';
        dAcc.BillingCountryCode = 'IN';
        dAcc.Validated_Home_Address__c = true;
        List<account> allAcc = new List<account>();
        allAcc.add(dAcc);
        allAcc.add(pAcc);
        update allAcc;
        system.assertequals(allAcc[0].Name,'Test Dealer');
        product2 prod = B2C_TestDataUtility.getWOProd();
        prod.Product_Country__c = 'IN';
        update prod;
        system.assertequals(prod.Name,'456654');
        Asset woBAsset = B2C_TestDataUtility.getWOAsset(dAcc, prod);
        Asset woPAsset = B2C_TestDataUtility.getWOAsset(pAcc, prod);
        list<case> roPCaseLst = B2C_TestDataUtility.getROCase(prod, pAcc, workShop, woPAsset);
        for(case cs: roPCaseLst)
        {
            cs.RO_Sales_Info__c = 'ROSI2342';
            cs.RO_Sold_To__c = 'ROST2342';
            cs.RO_Ship_To__c = 'ROSHT2342';
            cs.Currency_Code__c = 'INR';
            cs.Consumer_Contribution_Amount__c = 50000;
            cs.Product__c = prod.Id;
            cs.Work_Order_Warranty__c = 'Out of Warranty';
        }
        roPCaseLst[0].Ship_To_Consumer__c = true;
        roPCaseLst[1].Ship_To_Consumer__c = false;
        update roPCaseLst;
        System.debug('Sujit-->'+roPCaseLst[0].Country__c);
                System.debug('Sujit-->'+roPCaseLst[1].Country__c);
        test.startTest();
        update roPCaseLst;
        system.assertequals(roPCaseLst[0].Product__r.name,null);
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roPCaseLst[0].Id);
        B2C_ReplacementOrderInvokeService.sendReplacementOrderRequest(roPCaseLst[1].Id);
        test.stopTest();
    }
}