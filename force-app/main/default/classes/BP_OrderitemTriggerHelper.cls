/**
* @Author  : Sameer Rath
* @Date : 01/06/2020
* @Project: Oral Health care
* @Description  : Helper class for BP_OrderProdTrigger to find and create auto opportunities dynamicall for
*                  order product(s) and roll up the revenue and quantity in account as well as in related opportunity.
@Test Class :  BP_OHCTestCheck

Updated By: Sameer Rath
Description: Added scenarios to by pass blank shipping dt check for other tracks
* */
public with sharing class BP_OrderitemTriggerHelper {
    static string excludeProd = Label.BP_Prod_Exclution;// Added by Ayan
    static string flagLine = 'Line no: ';
    static set<string> oppIDs ;
    static set<string> orderIDs;
    
    private static orderItem setOHCFieldSet(orderItem temp,List<BP_Fiscal_Year__mdt> listFiscalYr){  //added for US3119664
        try{
            if(temp.BP_Daylight_Saving_Dt__c != null){
                temp.BP_Shipped_Dt__c = convertDateTime(temp.BP_Daylight_Saving_Dt__c);
                temp.BP_Daylight_Saving_Dt__c = '';
            }
            if(temp.BP_DLS_Entered_Dt__c != null){
                temp.BP_Entered_Dt__c = convertDateTime(temp.BP_DLS_Entered_Dt__c);
                temp.BP_DLS_Entered_Dt__c = '';
            }
            if(!listFiscalYr.isEmpty()){											//added for US3119664
                for(BP_Fiscal_Year__mdt record : listFiscalYr){
                    //Abhinaba Poddar:16-May-2025:Added check for BP_Invoiced_Date__c in below if-condition
                    if((record.Month_End_Date__c >= temp.BP_Shipped_Dt__c && 
                       record.Month_Start_Date__c <= temp.BP_Shipped_Dt__c) || (record.Month_End_Date__c >= temp.BP_Invoiced_Date__c && record.Month_Start_Date__c <= temp.BP_Invoiced_Date__c)) 
                       {
                           temp.BP_FY_Shipping_Dt__c = record.FY_Month__c;
                       }
                }
            }	
        }
        catch(exception e){
            string errMsg = flagLine+e.getLineNumber()+' assignOpportunity failed message:  '+' ' +e.getMessage()+ ' Input: '+JSON.serialize(temp);
            captureErrorLog('BP_OrderitemTriggerHelper.assignOpportunity',errMsg,'assignOpportunity');
        }   
        return temp;
    }
    
    private static map<id,list<date>> createOrderFYDateMap(orderItem temp,map<id,list<date>> orderWithShippedDt){
        if(orderWithShippedDt.keySet().contains(temp.OrderId)){
            orderWithShippedDt.get(temp.OrderId).add(temp.BP_FY_Shipping_Dt__c);
        }
        else
            orderWithShippedDt.put(temp.OrderId,new list<date>{temp.BP_FY_Shipping_Dt__c});
        return orderWithShippedDt;
    }
    
    
    //Added By Jagadeesh - US:3644299
    public static list<orderItem> assignOpportunity(LIST<orderItem> newOrderItem){
        LIST<orderItem> allOHCOrderItem = new LIST<orderItem>();
        LIST<orderItem> allYBREOrderItem = new LIST<orderItem>();
        
        Set<id> parentOrderId = new set<id>();
        for(OrderItem newItem : newOrderItem){
           parentOrderId.add(newItem.orderId);  
        }  
        
        //Added By Jagadeesh - US:3644299
        Map<id,Order> parentOrder = new Map<id,Order>([Select Type,createdDate,AccountId,Account.name from order where id IN :parentOrderId]);
        Set<id> rmaAccountId = new Set<id>();
        map<id,list<date>> orderWithShippedDt = new map<id,list<date>>();
        map<id,date> orderWithRMADt = new map<id,date>();
        
        set < String > excludeProdSet = new set<string>();
        
        excludeProdSet.addAll(excludeProd.split( ';' ));
        
        Set<String> addOnName = new Set<String>{'YBRE'};
        //Jagadeesh : Added for Credit & Debit Order Types for the Opp Creation
        Set<String> orderType = new Set<String>{'YCR', 'YCRA', 'YCRB', 'YCRC', 'YCRD', 'YDR', 'YDRB', 'YDRC', 'YB1', 'YRFF', 'YRFD'};
       
        List<BP_Fiscal_Year__mdt> listFiscalYr = new List<BP_Fiscal_Year__mdt>();
       
        listFiscalYr = [SELECT Month_Start_Date__c,Month_End_Date__c,FY_Month__c FROM BP_Fiscal_Year__mdt]; //added for US3119664
      
        try{
            for(orderItem temp: newOrderItem){
                // Need to add check for creating opportunity 
                if(string.isNotBlank(temp.BP_Invoice_No__c)){
                    setOHCFieldSet(temp,listFiscalYr);			//added for US3119664
                }
                if(checkShippingDate(temp) &&
                   !excludeProdSet.contains(temp.BP_Product_Class_Description__c) && temp.BP_Net_Ext__c != 0 ){ 
                       orderWithShippedDt = createOrderFYDateMap(temp,orderWithShippedDt);
                       allOHCOrderItem.add(temp); 
                   }

            }
    
            if(orderWithShippedDt.keySet().size() > 0){
                map<string,string> orderTable = searchForOpportunity(orderWithShippedDt); 
                for(orderItem temp :allOHCOrderItem){
                    string keyF = temp.OrderId+'#'+string.valueOf(temp.BP_FY_Shipping_Dt__c);
                    if(orderTable.keySet().contains(keyF)){
                        temp.BP_Opportunity__c = orderTable.get(keyF);
                    }
                }    
            }  
        }
        catch(exception e){
            string errMsg = flagLine+e.getLineNumber()+' assignOpportunity failed message:  '+' ' +e.getMessage();
            captureErrorLog('BP_OrderitemTriggerHelper.assignOpportunity',errMsg,'assignOpportunity');
        }

        return allOHCOrderItem;
    }
    
    public static boolean checkShippingDate(orderItem temp){
        //Abhinaba Poddar:16-May-2025:Added BP_Invoiced_Date__c in below if-condition
        if(((temp.BP_Shipped_Dt__c!= null && temp.BP_Shipped_Dt__c >= Date.valueOf('2019-12-28')) || (temp.BP_Invoiced_Date__c!= null && temp.BP_Invoiced_Date__c >= Date.valueOf('2019-12-28'))) && temp.BP_FY_Shipping_Dt__c != null){
            return true;
        }
        else
            return false;
    }
    
    //get all the fiscal Year date of order item
    private static set<date> getAllFyDate(map<id,list<date>> orderShippedDtMap){
        set<date> fyDate = new set<date>();
        for(id temp :orderShippedDtMap.keySet()){
            fyDate.addAll(orderShippedDtMap.get(temp));
        }
        return fyDate;
    }
    private static map<string,string> orderTable;
    private static map<string,string> orderTable2;
    private static map<string,string> orderAccComb;
    private static map<string,string> accountComb;
    private static map<string,string> oppCombo;
    private static list<opportunity> newOpp;
    
    //Find related sales order's account related opportunity for a particular map
    public static map<string,string> searchForOpportunity(map<id,list<date>> orderShippedDtMap){
        set<date> fyDate = new set<date>();
        orderTable = new map<string,string>();
        orderTable2 = new map<string,string>();
        orderAccComb = new map<string,string>();
        accountComb = new map<string,string>();
        oppCombo = new map<string,id>();
        newOpp = new list<opportunity>();
        fyDate = getAllFyDate(orderShippedDtMap);
        for(order op: [select id,accountID,account.name from order where id in :orderShippedDtMap.keySet()]){
            orderAccComb.put(op.id,op.accountID);
            accountComb.put(op.accountId,op.account.name);
        }
        for(opportunity op: [select id, accountId, closeDate from opportunity where accountID in :orderAccComb.values() 
                             AND CloseDate in :fyDate AND BP_Auto_Opportunity__c = true FOR UPDATE]){
                                 oppCombo.put(op.accountId+'#'+string.valueOf(op.CloseDate),op.id);                         
                             }
        
        try{
            for(id temp :orderShippedDtMap.keySet()){
                for(date tempd :orderShippedDtMap.get(temp)){
                    opportunityCreateSetup(temp,tempD);
                }
            }
            if(newOpp.size() > 0){
                insert newOpp;
                Map<string,string> mapOpp = new map<string,string>(); 
                for(opportunity op: newOpp){
                    mapOpp.put(op.AccountId+'#'+string.valueOf(op.CloseDate),op.id);
                }
                for(string temp : orderTable2.keySet()){
                    orderTable.put(temp,mapOpp.get(orderTable2.get(temp)));
                }
            }
        }
        catch(exception e){
            string errMsg = flagLine+e.getLineNumber()+' searchForOpportunity failed message:  '+' ' +e.getMessage();
            captureErrorLog('BP_OrderitemTriggerHelper.searchForOpportunity',errMsg,'OpportunityRollup');
        }           
        return orderTable;
    }
    
    // Check for auto opportunity to be created or not
    public static void opportunityCreateSetup(id temp, date tempd){
        string flag = orderAccComb.get(temp)+'#'+string.valueOf(tempd);
        String oppRTID = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('BP_Oral_Health_Opportunity').getRecordTypeId();
        if(oppCombo.keySet().contains(flag)){
            if(oppCombo.get(flag) == null){
                orderTable2.put(temp+'#'+string.valueOf(tempd),
                                orderAccComb.get(temp)+'#'+string.valueOf(tempd));
            }
            else
                orderTable.put(temp+'#'+string.valueOf(tempd),oppCombo.get(flag));
        }
        else if(!orderTable2.keySet().contains(temp+'#'+string.valueOf(tempd))){
            newOpp.add(new opportunity(recordTypeID=oppRTID,AccountId=orderAccComb.get(temp),BP_Win_Loss_Reason__c='Won',BP_Win_Loss__c='Won'
                                       ,CloseDate=tempd,StageName='Order Booked',BP_Auto_Opportunity__c=true,
                                       BP_Close_Date__c = tempd,   
                                       name=oppName(tempd,accountComb.get(orderAccComb.get(temp)))));
            oppCombo.put(orderAccComb.get(temp)+'#'+string.valueOf(tempd), null);                      
            orderTable2.put(temp+'#'+string.valueOf(tempd),orderAccComb.get(temp)+'#'+string.valueOf(tempd));
        }
    }
    
    // Generate opportunity Name
    private static string oppName(date d, string aName){
        string mData = '';
        switch on d.month() {
            when 1 {mData = 'Jan';} when 2 {mData = 'Feb';} when 3 {mData = 'Mar';} when 4 {mData = 'Apr';}
            when 6 {mData = 'Jun';} when 5 {mData = 'May';} when 7 {mData = 'Jul';} when 8 {mData = 'Aug';} 
            when 9 {mData = 'Sep';}when 10 {mData = 'Oct';} when 11 {mData = 'Nov';} when 12 {mData = 'Dec';}  
            when else {
                System.debug('');
            }
        }
       
        String oppName = mData+' '+string.valueOf(d.year())+' - '+aName;
        if(oppName.length() > 120){
            oppName = oppName.substring(0,119);
        }
        
        return oppName;
    }
    
    //Create rollup of amount and quaantity of orderitem in opportunity level
    public static void rollupOnOpportunity(list<orderItem> newOItem, map<id,orderItem> oldOMap, boolean isInsert, boolean isUpdate)
    {
        
        oppIDs = new set<string>();
        orderIDs = new set<string>();
        for(orderItem temp: newOItem){
            if(string.isNotBlank(temp.BP_Invoice_No__c) && isInsert){
                 createOppIds(temp.BP_Opportunity__c);
            }
            if(isUpdate && string.isNotBlank(temp.BP_Opportunity__c) && temp.BP_Opportunity__c != oldOMap.get(temp.id).BP_Opportunity__c){
                createOppIds(temp.BP_Opportunity__c);
                createOppIds(oldOMap.get(temp.id).BP_Opportunity__c);
                
            } 
        }
        if(oppIDs.size() > 0){
           rollUpOnOpp(oppIDs);
        }
    } 
    
    
    //:Start - Added By Jagadeesh - US:3644299
    public static void rollupOppNegitive(List<Orderitem> newLine){
        List<String> nInvoice = Label.BP_InvoiceType_N.contains(';') ? Label.BP_InvoiceType_N.deleteWhitespace().split(';') : new List<string>();
            for (Orderitem oi : newLine ){
                if(nInvoice.contains(oi.BP_Invoice_Type__c)) {
                    oi.BP_Net_Ext__c = oi.BP_Net_Ext__c > 0 ? -(oi.BP_Net_Ext__c) : oi.BP_Net_Ext__c;
                    oi.BP_Ext_Price__c = oi.BP_Ext_Price__c > 0 ? -(oi.BP_Ext_Price__c) : oi.BP_Ext_Price__c;
                    oi.Quantity = oi.Quantity > 0 ? -(oi.Quantity) : oi.Quantity;
                }
            }        
    }
    //:End - Added By Jagadeesh - US:3644299
    
    public static void createOppIds(string oId){
        if(string.isNotBlank(oId)){
            oppIDs.add(oId);
        }
    }   
    
    //Check in database for related records to save rollup data on opportunity
    //  private static void rollUpOnOpp(set<string> opIds){
    public static void rollUpOnOpp(set<string> opIds){    
        try{
            List<String> nInvoice = Label.BP_InvoiceType_N.contains(';') ? Label.BP_InvoiceType_N.deleteWhitespace().split(';') : new List<string>();
            List<String> pInvoice = Label.BP_InvoiceType_P.contains(';') ? Label.BP_InvoiceType_P.deleteWhitespace().split(';') : new List<string>();
            //:Start - Added By Jagadeesh - US:3644299
            List<String> allInvoice = new List<String>();
            allInvoice.addAll(nInvoice);
            allInvoice.addAll(pInvoice);
            
            Map<id,Opportunity> opportunityAggegateMap = new Map<id,Opportunity>();
			//Abhinaba Poddar:03-Jul-2025:Added below variables to fix Aggregate Limit issue: START
			Decimal oi_Amount = 0;
			Decimal oi_Qty = 0;
			//Abhinaba Poddar:03-Jul-2025:Added below variables to fix Aggregate Limit issue: END

			//Abhinaba Poddar:03-Jul-2025:Commented below existing code to fix Aggregate Limit issue: START
            /*for(AggregateResult tempAr :[SELECT BP_Opportunity__c, SUM(BP_Net_Ext__c) actualAmount,
                                         SUM(Quantity) actualQ from orderitem where BP_Opportunity__c in :opIds and BP_Invoice_Type__c IN :allInvoice GROUP BY BP_Opportunity__c]){
                                             opportunityAggegateMap.put((id)tempAr.get('BP_Opportunity__c'),new Opportunity(id=(id)tempAr.get('BP_Opportunity__c'), 
                                                                                                                            BP_Actual_Sale_Amount1__c = (Decimal)tempAr.get('actualAmount'), 
                                                                                                                            BP_Actual_Quantity__c = ((decimal)tempAr.get('actualQ')).intValue()));                             
                                         }*/
            //Abhinaba Poddar:03-Jul-2025:Commented below existing code to fix Aggregate Limit issue: END
			
			//Abhinaba Poddar:03-Jul-2025:Added below code to fix Aggregate Limit issue: START
			for(OrderItem oItem: [SELECT BP_Opportunity__c, BP_Net_Ext__c, Quantity from orderitem where BP_Opportunity__c in :opIds and BP_Invoice_Type__c IN :allInvoice]){
				if(opportunityAggegateMap.get(oItem.BP_Opportunity__c) != null){
					oi_Amount = oItem.BP_Net_Ext__c + opportunityAggegateMap.get(oItem.BP_Opportunity__c).BP_Actual_Sale_Amount1__c;
					oi_Qty = oItem.Quantity + opportunityAggegateMap.get(oItem.BP_Opportunity__c).BP_Actual_Quantity__c;
					opportunityAggegateMap.put(oItem.BP_Opportunity__c,new Opportunity(Id = oItem.BP_Opportunity__c, BP_Actual_Sale_Amount1__c = oi_Amount, BP_Actual_Quantity__c = oi_Qty));					
				}
				else{
					opportunityAggegateMap.put(oItem.BP_Opportunity__c,new Opportunity(Id = oItem.BP_Opportunity__c, BP_Actual_Sale_Amount1__c = oItem.BP_Net_Ext__c, BP_Actual_Quantity__c = oItem.Quantity));
				}
			}
			//Abhinaba Poddar:03-Jul-2025:Added below code to fix Aggregate Limit issue: END        
          
            //Jagadeesh kumar:16-07-2025: Commented Line no : 306 to 308 due to OpportunityRollup failure
           /* for(Opportunity opp : [SELECT id,(SELECT id FROM Order_Products__r) FROM Opportunity WHERE id in :opIds FOR UPDATE]){
                if(opp.Order_Products__r.size() == 0) opportunityAggegateMap.put(opp.id,new Opportunity(id=opp.id,BP_Actual_Sale_Amount1__c = 0, BP_Actual_Quantity__c = 0));
            } */
            
            //Jagadeesh Kumar:16-Jul-2025:Added below code to fix Opportunity Rollup Aggregate Limit issue: Start 
            Set<Id> oppsWithItems = new Set<Id>();
            for (AggregateResult ar: [
                SELECT BP_Opportunity__c, COUNT(Id) total FROM OrderItem WHERE BP_Opportunity__c IN :opIds GROUP BY BP_Opportunity__c
            ]) {
                oppsWithItems.add((Id) ar.get('BP_Opportunity__c'));
       }        
            //Set Zero values for opportunities with no related orderitems
            for (Id oppId : opIds){
                if (!oppsWithItems.contains(oppId)) {
                    opportunityAggegateMap.put(oppId, new Opportunity(Id = oppId, BP_Actual_Sale_Amount1__c = 0, BP_Actual_Quantity__c = 0));
                }
           //Jagadeesh Kumar:16-Jul-2025:Added below code to fix Opportunity Rollup Aggregate Limit issue: End
            }
            if(opportunityAggegateMap.values().size() > 0) update opportunityAggegateMap.values();
        }
        catch(Exception e){//try catch added by Ayan
          string errMsg = flagLine+e.getLineNumber()+' Opportunity Rollup failed message:  '+' ' +e.getMessage();
            captureErrorLog('BP_OrderitemTriggerHelper.rollUpOnOpp',errMsg,'OpportunityRollup');
        }
    }
    
    public static void captureErrorLog(String objName,string errDesc,string extId){
        BP_OHC_Error_Log__c ohcEL = new BP_OHC_Error_Log__c();
        ohcEL.BP_Error_Description__c=errDesc;
        ohcEL.BP_Object_Name__c=objName;
        ohcEL.BP_Record_External_Id__c=extId;
        ohcEL.BP_Record_Failure_Time__c= system.now();
        insert ohcEL;
    }
    
    public static BP_OHC_Error_Log__c captureErrorLogs(String objName,string errDesc,string extId){
        BP_OHC_Error_Log__c ohcEL = new BP_OHC_Error_Log__c();
        ohcEL.BP_Error_Description__c=errDesc;
        ohcEL.BP_Object_Name__c=objName;
        ohcEL.BP_Record_External_Id__c=extId;
        ohcEL.BP_Record_Failure_Time__c= system.now();
        return ohcEL;
    }
    
    public static dateTime convertDateTime(string tempData){
        list<string> dd = tempData.split('-');
        return dateTime.newInstance(integer.valueOf(dd[0]),integer.valueOf(dd[1]),integer.valueOf(dd[2]),integer.valueOf(dd[3]),integer.valueOf(dd[4]),integer.valueOf(dd[5]));
    }
    
    @InvocableMethod(label='Update Order lines' description='Tag orderlines with opportunity')
    public static void updateOLI(LIST<List<orderItem>> oliList) {
        list<orderItem> listOLI = new list<orderItem>();
        for(list<orderItem> ss :oliList){
            listOLI.addAll(ss);
        }
        update listOLI;
    }
    
    //Abhinaba Poddar:02-Mar-2023:Added for US-2545180:START
    public static void SetPriceBookEntry(List<OrderItem> oItemList){
        List<PriceBookEntry> pBEntryList = new List<PriceBookEntry>();
        
        Set<String> product2Ids = new Set<String>();  //Added code
        //Added code: START
        for(OrderItem oItem:oItemList){
            product2Ids.add(oItem.Product2Id);
        }
        //Added code: END
        
        if(Test.isRunningTest()){
            pBEntryList = [Select Id, Product2Id, CurrencyISOCode, PriceBook2Id From PriceBookEntry where Product2.BP_Part_No__c = '7504257' and Pricebook2.Name = 'BP_PriceBook'];
        }
        else{
            pBEntryList = [Select Id, Product2Id, CurrencyISOCode, PriceBook2Id From PriceBookEntry Where PriceBook2Id = '01s5I000001uemqQAA' AND Product2Id IN: product2Ids];  //Updated code  
        }
        
        Map<String,String> orderItemMap = new Map<String,String>();
        Map<String,Id> pbEntryMap = new Map<String,Id>();
        
        for(OrderItem oItem: oItemList){
            if(oItem.BP_Order_Line_Unique_Identifier__c!=''){
                orderItemMap.put(oItem.BP_Order_Line_Unique_Identifier__c,oItem.Product2Id+'_'+oItem.BP_Currency__c);    
            }
        }
        for(PriceBookEntry pb:PBEntrylist){
            pbEntryMap.put(pb.Product2Id+'_'+pb.CurrencyIsoCode,pb.Id);
        }
        for(OrderItem oItem:oItemList){
            if(pbEntryMap.get(orderItemMap.get(oItem.BP_Order_Line_Unique_Identifier__c))!=null){
                oItem.PriceBookEntryId = pbEntryMap.get(orderItemMap.get(oItem.BP_Order_Line_Unique_Identifier__c));    
            }
        }
    }
    //Abhinaba Poddar:02-Mar-2023:Added for US-2545180:END1
    
    // Start :US 2700372 and US 2700378
    Public static void updateAccountBasedOnPrd(list<orderItem> newOItem){
        Set<Id> ordItmIdSet = new Set<Id>();
        for(OrderItem oIm : newOItem){
            ordItmIdSet.add(oIm.Id);
        }
        //get custom settings 
        Map<String, BP_OHC_Products__c> prdRecsmap = BP_OHC_Products__c.getAll();
        
        map<id,Account> mapidacc= new map<id,Account>();
        for(orderItem oitm :[Select id,order.EffectiveDate,Quantity,product2Id,order.AccountId,
                             BP_Market__c,Product2.BP_Part_No__c ,order.Account.BP_BKRefillOrderDate__c,
                             order.Account.BP_BKRefillPackageOrdered__c,order.Account.BP_StarterKitOrderDate__c,
                             order.Account.BP_PTP_StarterkitAvailable__c
                             from orderItem 
                             where order.Account.BP_Market__c = 'DACH' and id in:ordItmIdSet]){  
                                 if(prdRecsmap.containsKey(oitm.Product2.BP_Part_No__c) 
                                    && prdRecsmap.get(oitm.Product2.BP_Part_No__c).BP_ProductCategory__c == 'BK Refill Products'
                                    /*&& oitm.Order.Account.BP_BKRefillOrderDate__c != oitm.order.EffectiveDate
&& oitm.Order.Account.BP_BKRefillPackageOrdered__c != oitm.Quantity*/)
                                 {
                                     if(mapidacc.containsKey(oitm.order.AccountId)){
                                         mapidacc.get(oitm.order.AccountId).BP_BKRefillOrderDate__c =oitm.order.EffectiveDate;
                                         mapidacc.get(oitm.order.AccountId).BP_BKRefillPackageOrdered__c =oitm.Quantity;
                                     }else{
                                         mapidacc.put(oitm.order.AccountId,new Account(id = oitm.order.AccountId,
                                                                                       BP_BKRefillOrderDate__c =oitm.order.EffectiveDate,
                                                                                       BP_BKRefillPackageOrdered__c =oitm.Quantity));
                                     }
                                     
                                 }
                                 if(prdRecsmap.containsKey(oitm.Product2.BP_Part_No__c) && prdRecsmap.get(oitm.Product2.BP_Part_No__c).BP_ProductCategory__c == 'PTP Starter Kit')
                                 {
                                     if(mapidacc.containsKey(oitm.order.AccountId)){
                                         mapidacc.get(oitm.order.AccountId).BP_StarterKitOrderDate__c = oitm.order.EffectiveDate;
                                         mapidacc.get(oitm.order.AccountId).BP_PTP_StarterkitAvailable__c = oitm.Quantity;
                                     }else{
                                         mapidacc.put(oitm.order.AccountId,new Account(id = oitm.order.AccountId,
                                                                                       BP_StarterKitOrderDate__c =oitm.order.EffectiveDate,
                                                                                       BP_PTP_StarterkitAvailable__c =oitm.Quantity));
                                     }
                                 }
                                 
                             }
        if(mapidacc.keySet().size()>0){
            List<Id> allAccIds = new List<Id>();
            allAccIds.addAll(mapidacc.keySet());
            if(allAccIds.size() <= 20){   
                bulkUpdateRecords(json.serialize(mapidacc.values()));          
            }
            else{
                list<string> tempIds = new list<string>();
                for(integer i=allAccIds.size()-1;i>=0;i--){
                    tempIds.add(allAccIds[i]);
                    if(tempIds.size() == 20 && i != 0){
                        bulkUpdateRecords(json.serialize(mapidacc.values()));    
                        tempIds = new list<string>();
                    }
                    else if(i == 0 && tempIds.size()>0){
                        bulkUpdateRecords(json.serialize(mapidacc.values()));    
                    }
                }   
            } 
        }
        
    }
    
    @future
    public static void bulkUpdateRecords(String inp){
        List<Account> acc = (List<Account>) JSON.deserialize(inp, List<Account>.class);
        update acc;
    }
    //END :US 2700372 and US 2700378
    
      //Jagadeesh Kumar:06-Nov-2025:Added code for US4035963 - START
	
    //Recalculation on Opportunity
    public static void recalculateOpportunity(List<OrderItem> oItemList, Map<Id, OrderItem> oldItemMap, Boolean isDelete) {
        if ((oItemList == null || oItemList.isEmpty()) && (oldItemMap == null || oldItemMap.isEmpty())) return;
        
        Set<Id> oppIds = new Set<Id>();
    
        // Collect opportunity IDs depending on operation type
        if (isDelete) {
            for (OrderItem oi : oldItemMap.values()) {
                if (oi.BP_Opportunity__c != null) oppIds.add(oi.BP_Opportunity__c);
            }
        } else {
            for (OrderItem oi : oItemList) {
                if (oi.BP_Opportunity__c != null) oppIds.add(oi.BP_Opportunity__c);
                if (oldItemMap != null) {
                    OrderItem oldRec = oldItemMap.get(oi.Id);
                    if (oldRec != null && oldRec.BP_Opportunity__c != null) oppIds.add(oldRec.BP_Opportunity__c);
                }
            }
        }
    
        if (oppIds.isEmpty()) return;
    
        // Instead of SUM(), query native record values and aggregate manually
        List<OrderItem> allItems = [
            SELECT BP_Opportunity__c, Quantity, BP_Net_Ext__c
            FROM OrderItem
            WHERE BP_Opportunity__c IN :oppIds
        ];
    
        // Manual aggregation (keeps native currency intact)
        Map<Id, Decimal> qtyMap = new Map<Id, Decimal>();
        Map<Id, Decimal> amtMap = new Map<Id, Decimal>();
    
        for (OrderItem oi : allItems) {
            if (oi.BP_Opportunity__c == null) continue;
    
            qtyMap.put(oi.BP_Opportunity__c, (qtyMap.get(oi.BP_Opportunity__c) != null ? qtyMap.get(oi.BP_Opportunity__c) : 0) + (oi.Quantity != null ? oi.Quantity : 0));
            amtMap.put(oi.BP_Opportunity__c, (amtMap.get(oi.BP_Opportunity__c) != null ? amtMap.get(oi.BP_Opportunity__c) : 0) + (oi.BP_Net_Ext__c != null ? oi.BP_Net_Ext__c : 0));
        }
    
        // Prepare updates
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        for (Id oppId : oppIds) {
            Opportunity opp = new Opportunity(
                Id = oppId,
                BP_Actual_Quantity__c = qtyMap.containsKey(oppId) ? qtyMap.get(oppId) : 0,
                BP_Actual_Sale_Amount1__c = amtMap.containsKey(oppId) ? amtMap.get(oppId) : 0
            );
            oppsToUpdate.add(opp);
        }
    
        if (!oppsToUpdate.isEmpty()) update oppsToUpdate;
    }

}
      //Jagadeesh Kumar:06-Nov-2025:Added code for US4035963 - END