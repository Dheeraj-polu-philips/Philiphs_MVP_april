trigger B2C_PTP_InteractionUpdate on BV2__Interaction__c (before Update) {
    
   B2B2C_ByPassClass b= new B2B2C_ByPassClass();
   B2C_PTP_ByPassSetting__c bp=b.checkBypass();
   if(!bp.Trigger_Bypass__c){

    Set<String> productCmpgnId = new Set<string>();
    Set<String> setEmailid = new set<String>();
    Map<String,Account> MapofAccemail = new Map<String,Account>();
    Map<String,Product_Test__c> MapofProductTesid = new Map<String,Product_Test__c>();
    Set<String> setPTid = new set<String>();
    Set<String> setAccid = new set<String>();
    //US625379
   // Set<String> setPTwithVoucher = new set<String>();
    
   // List<Product_Test_Registration__c> ptrVouList = new List<Product_Test_Registration__c>();
   // List<PTP_Voucher__c> voucherUpdatedList = new List<PTP_Voucher__c>();
    
    //Changes By Nishant for Report and Enhancement Line 10 to 11
    Map<Id,BV2__Interaction__c> bvPTMap = new Map<Id,BV2__Interaction__c>();
    Map<Id,BV2__Interaction__c> bvMap = new Map<Id,BV2__Interaction__c>();
    Boolean updateStatus= false;
    Boolean quesSet1 = false;
    Boolean quesSet2 = false;
    Boolean quesSet3 = false;
    //US625379
    Set<Id> ptIds = new Set<Id>();
    List<Product_Test_Registration__c> ptrsClosed = new List<Product_Test_Registration__c>();
    Map<String,List<PTP_Voucher__c>> ptVoucherMap = new Map<String,List<PTP_Voucher__c>>();
    Map<String,List<Product_Test_Registration__c>> ptPTRMap = new Map<String,List<Product_Test_Registration__c>>();
    List<PTP_Voucher__c> lstVouchUpdated = new List<PTP_Voucher__c>();
    List<PTP_Voucher__c> updateVoucherlst = new List<PTP_Voucher__c>();
    List<Product_Test_Registration__c> ptrsToBeUpdated = new List<Product_Test_Registration__c>();
    List<Product_Test__c> PTList = new List<Product_Test__c>();
    for(BV2__Interaction__c  bv: Trigger.new)
    {
        String productCmpID;
        productCmpID = bv.BV2__CampaignId__c;
        system.debug('productCmpID '+productCmpID);
        System.debug('Trigger.new=='+Trigger.new);
        System.debug('bv=='+bv);
        if(productCmpID!=Null)
        {
            productCmpgnId.add(productCmpID);
        }
        if(bv.BV2__Author_Email_Address__c!=Null)
        {
            setEmailid.add(bv.BV2__Author_Email_Address__c);
        }
    }
    
    System.debug('Account email: '+setEmailid);
    
    List<Product_Test__c> lstproducttest = [Select ID,product__r.Name,Locale__r.Name,Product_Test_Number__c,Campaign_ID__c,Campaign_ID_1__c,Campaign_ID_2__c,Campaign_ID_3__c,Campaign_ID_4__c  from Product_Test__c where Campaign_ID__c IN:productCmpgnId AND Status__c != 'Draft'];
    if(lstproducttest.size() > 0)
    {
        for(Product_Test__c ptr: lstproducttest)
        {
            String key = ptr.Campaign_ID__c;
            MapofProductTesid.put(key,ptr);
        }
        
    }
    List<Product_Test__c> lstproducttest1 = [Select ID,product__r.Name,Locale__r.Name,Product_Test_Number__c,Campaign_ID__c,Campaign_ID_1__c,Campaign_ID_2__c,Campaign_ID_3__c,Campaign_ID_4__c  from Product_Test__c where Campaign_ID_1__c IN:productCmpgnId AND Status__c != 'Draft'];
    if(lstproducttest1.size() > 0)
    {
        for(Product_Test__c ptr: lstproducttest1)
        {
            String key = ptr.Campaign_ID_1__c;
            MapofProductTesid.put(key,ptr);
        }
        
    }
    List<Product_Test__c> lstproducttest2 = [Select ID,product__r.Name,Locale__r.Name,Product_Test_Number__c,Campaign_ID__c,Campaign_ID_1__c,Campaign_ID_2__c,Campaign_ID_3__c,Campaign_ID_4__c  from Product_Test__c where Campaign_ID_2__c IN:productCmpgnId AND Status__c != 'Draft'];
    if(lstproducttest2.size() > 0)
    {
        for(Product_Test__c ptr: lstproducttest2)
        {
            String key = ptr.Campaign_ID_2__c;
            MapofProductTesid.put(key,ptr);
        }
        
    }
    List<Product_Test__c> lstproducttest3 = [Select ID,product__r.Name,Locale__r.Name,Product_Test_Number__c,Campaign_ID__c,Campaign_ID_1__c,Campaign_ID_2__c,Campaign_ID_3__c,Campaign_ID_4__c  from Product_Test__c where Campaign_ID_3__c IN:productCmpgnId AND Status__c != 'Draft'];
    if(lstproducttest3.size() > 0)
    {
        for(Product_Test__c ptr: lstproducttest3)
        {
            String key = ptr.Campaign_ID_3__c;
            MapofProductTesid.put(key,ptr);
        }
        
    }
    List<Product_Test__c> lstproducttest4 = [Select ID,product__r.Name,Locale__r.Name,Product_Test_Number__c,Campaign_ID__c,Campaign_ID_1__c,Campaign_ID_2__c,Campaign_ID_3__c,Campaign_ID_4__c  from Product_Test__c where Campaign_ID_4__c IN:productCmpgnId AND Status__c != 'Draft'];
    if(lstproducttest4.size() > 0)
    {
        for(Product_Test__c ptr: lstproducttest4)
        {
            String key = ptr.Campaign_ID_4__c;
            MapofProductTesid.put(key,ptr);
        }
        
    }
    System.debug('MapofProductTesid: '+MapofProductTesid);
    
    List<Account> lstaccount = [Select Id,PersonEmail,PersonContactId ,(select id, status__C from  Product_Test_Registrations__r where status__C = 'Review' OR status__C = 'Closed' OR  status__C = 'Return Product' )  from Account where PersonEmail IN: setEmailid and UUID__c != Null and Locale__c != Null];
    System.debug('Account: '+lstaccount);
    for(Account acc: lstaccount)
    {
        if (acc.Product_Test_Registrations__r.size() > 0)
            MapofAccemail.put(acc.PersonEmail,acc);
        
    }
    
    
    for(BV2__Interaction__c  bv: Trigger.new)
    {
        Account acc = new Account();
        acc= MapofAccemail.get(bv.BV2__Author_Email_Address__c);
        if(acc != Null)
        {
            bv.Account__c= acc.Id;
            bv.put('BV2__Contact__c', (String)acc.get('PersonContactId'));
            setAccid.add(acc.Id);
        }
        Product_Test__c ptr = new Product_Test__c();
        String bvkey;
        bvkey = bv.BV2__CampaignId__c;
        ptr = MapofProductTesid.get(bvkey);
        system.debug('ptr is--->'+ptr);
        system.debug('ptr map--->'+MapofProductTesid);
        if(ptr!=Null)
        {
            bv.Product_Test__c = ptr.Id;
            setPTid.add(ptr.Id);
            PTList.add(ptr);
            //Changes By Nishant for Report and Enhancement Line 116 to 117
            bvPTMap.put(ptr.Id,bv);
        }
        
    }
    
    System.debug('PT: '+setPTid+' AT: '+setAccid);
    System.debug('BTT: '+bvPTMap);
    
    
    
    if(setPTid.size() > 0 && setAccid.size() > 0)
    {
        List<Product_Test_Registration__c> ptrList = [Select Review_1__c,Return_Product_Reminder_Count__c,Response_Submitted__c,Voucher_Assigned__c,PTP_Hybris_Voucher_Code__c,Response_Submitted_2__c,Response_Submitted_3__c,Philips_Review_Submitted__c,Status__c,Number_of_Reviews_Left__c,Product_Test__c,Product_Test__r.PDLM_Return_Product__c,Product_Test__r.Allow_More_PDLM_Question__c From Product_Test_Registration__c 
                                                   where Review_1__c = null and Philips_Review_Submitted__c = false and Person_Account__c in: setAccid and Product_Test__c in: setPTid and Status__c!='Draft'];
        List<Questionnaire__c> quesLst = [Select Product_Test_ID__c,Questionnaire_Batch__c from Questionnaire__c where Product_Test_ID__c in: setPTid];
       
        List<Product_Test_Registration__c> ptr2 = new List<Product_Test_Registration__c>();
        System.debug('PTR: '+ptrList); 
       if(!bp.Specific_Line_ByPass__c) 

        if(ptrList.size() > 0)
        {
            for(Product_Test_Registration__c ptr : ptrList)
            {          
                
                boolean hasQuest = false;
                ptr.Review_1__c = 'True';
                ptr.Philips_Review_Submitted__c = true;
                
                if(quesLst.size() > 0)
                {
                    for(Questionnaire__c ques : quesLst)
                    {
                        if(ques.Product_Test_ID__c == ptr.Product_Test__c)
                        { hasQuest = true;
                         if(ques.Questionnaire_Batch__c == 'Questionnaire 1' || ques.Questionnaire_Batch__c == null)
                             quesSet1 = true;
                         if(ques.Questionnaire_Batch__c == 'Questionnaire 2')
                             quesSet2 = true;
                         if(ques.Questionnaire_Batch__c == 'Questionnaire 3')
                             quesSet3 = true;   
                        }
                    }
                    
                    if(ptr.Product_Test__r.Allow_More_PDLM_Question__c = true)
                    {
                        if(quesSet3 == true && ptr.Response_Submitted_3__c == true && ptr.Response_Submitted_2__c == true && ptr.Response_Submitted__c == true) 
                            updateStatus = true;
                        else if(quesSet2 == true && ptr.Response_Submitted_2__c == true && ptr.Response_Submitted__c == true) 
                            updateStatus = true; 
                        else if(quesSet1 == true && ptr.Response_Submitted__c == true) 
                            updateStatus = true;        
                    }
                    else
                    {
                        if(quesSet1 == true && ptr.Response_Submitted__c == true) 
                            updateStatus = true;
                    } 
                    
                    if(ptr.Status__c == 'Review' && ptr.Number_of_Reviews_Left__c == 1 && updateStatus == true)
                    {
                        if(ptr.Product_Test__r.PDLM_Return_Product__c == true)
                        {
                            ptr.Status__c= 'Return Product';
                            ptr.Return_Product_Reminder_Count__c = 1;
                        }
                        else
                            ptr.Status__c= 'Closed';    
                    } 
                    if(!hasQuest) 
                    { 
                        if(ptr.Status__c == 'Review' && ptr.Number_of_Reviews_Left__c == 1)
                        {
                            if(ptr.Product_Test__r.PDLM_Return_Product__c == true)
                            {
                                ptr.Status__c= 'Return Product';
                                ptr.Return_Product_Reminder_Count__c = 1;
                            }
                            else
                                ptr.Status__c= 'Closed';    
                        } 
                    }
                }
                else 
                { 
                    if(ptr.Status__c == 'Review' && ptr.Number_of_Reviews_Left__c == 1)
                    {
                        if(ptr.Product_Test__r.PDLM_Return_Product__c == true)
                        {
                            ptr.Status__c= 'Return Product';
                            ptr.Return_Product_Reminder_Count__c = 1;
                        }
                        else
                            ptr.Status__c= 'Closed';    
                    } 
                }
                
                ptr2.add(ptr);
            }
            System.Debug('|---Reached Bypass---|');
            Try{ 
              if(!bp.Specific_Line_ByPass__c)
              {
                 System.Debug('|---Inside PTR Update---|');
                update ptr2;
              }
            }
            catch(exception e){system.debug('Issue'+e); }
        }
//Change starts US625379-Philips review submission - remove "Confirm submission"
        List<PTP_Voucher__c> vouchrList = [Select PTP_Voucher_Code__c,Product_Test__c,Voucher_Used__c  from PTP_Voucher__c where Voucher_Used__c =: false AND Product_Test__c in: setPTid And Voucher_For__c ='Approved' ]; 
      
            
            if(vouchrList.size()>0){   
                for(PTP_Voucher__c voucher :vouchrList){
                    if(ptVoucherMap.containsKey(voucher.Product_Test__c)){
                        ptVoucherMap.get(voucher.Product_Test__c).add(voucher);
                    }
                    else{
                        ptVoucherMap.put(voucher.Product_Test__c,new List<PTP_Voucher__c>{voucher});
                    }    
                }
                
                if(ptrList.size()>0){
                for(Product_Test_Registration__c cPtr:ptrList){
                     if(cPtr.Voucher_Assigned__c == false){
                    if(ptPTRMap.containsKey(cPtr.Product_Test__c)){
                        ptPTRMap.get(cPtr.Product_Test__c).add(cPtr);
                    }
                    else{
                        ptPTRMap.put(cPtr.Product_Test__c, new List<Product_Test_Registration__c> {cPtr});
                    }
                 }
                }
                
                for(Product_Test__c pt:PTList){
                    if(ptPTRMap!= null && ptVoucherMap!= null & ptPTRMap.containsKey(pt.Id)){
                        List<Product_Test_Registration__c> ptrs = ptPTRMap.get(pt.Id);
                        if(ptVoucherMap.containsKey(pt.Id)){
                          List<PTP_Voucher__c> vouchers = ptVoucherMap.get(pt.Id); 
                            Integer i=0;
                            if(vouchers.size()>=ptrs.size()){
                                for(Product_Test_Registration__c ptr:ptrs){
                                    ptr.PTP_Hybris_Voucher_Code__c = vouchers[i].PTP_Voucher_Code__c;
                                    ptr.Voucher_Assigned__c = true;
                                    ptrsToBeUpdated.add(ptr);
                                    updateVoucherlst.add(vouchers[i]);
                                    i++;
                                }
                            }
                            else{
                                Integer j =0;
                                for(Product_Test_Registration__c ptr:ptrs){
                                    if(j<vouchers.size()){
                                        ptr.PTP_Hybris_Voucher_Code__c = vouchers[j].PTP_Voucher_Code__c;
                                        ptr.Voucher_Assigned__c = true;
                                        ptrsToBeUpdated.add(ptr);
                                        updateVoucherlst.add(vouchers[j]);
                                        j++;
                                    }
                                }   
                            }
                        }
                    }                       
                }
               }      
                
                if(ptrsToBeUpdated.size()>0 && !bp.Specific_Line_ByPass__c)
                {
                   System.Debug('|---Inside PTR Update Voucher---|');
                    update ptrsToBeUpdated;
                }
                
                if(updateVoucherlst.size()>0){  
                    
                    for(PTP_Voucher__c voucher :updateVoucherlst){
                        voucher.Voucher_Used__c = true;
                        lstVouchUpdated.add(voucher);
                    }
                }
                
                if(lstVouchUpdated.size()>0 && !bp.Specific_Line_ByPass__c){
                    System.Debug('|---Inside Voucher Update---|');
                    update lstVouchUpdated;
                }
            }
        
    }   
 //Change ends US625379-Philips review submission - remove "Confirm submission"
    
    //Changes By Nishant for Report and Enhancement Line 226 to 255
    if(setPTid.size() > 0 && setAccid.size() > 0)
    {
        List<Product_Test_Registration__c> ptrList = new List<Product_Test_Registration__c>();

        ptrList = [Select Review_1__c,Email__c,Return_Product_Reminder_Count__c,Response_Submitted__c,Response_Submitted_2__c,Response_Submitted_3__c,Philips_Review_Submitted__c,Status__c,Number_of_Reviews_Left__c,Product_Test__c,Product_Test__r.PDLM_Return_Product__c,Product_Test__r.Allow_More_PDLM_Question__c From Product_Test_Registration__c where Person_Account__c in: setAccid and Product_Test__c in: setPTid and Status__c!='Draft'];
        
        System.debug('PTR: '+ptrList); 
        if(ptrList.size() > 0)
        {
            for(Product_Test_Registration__c ptr : ptrList)
            {           
                BV2__Interaction__c b= new BV2__Interaction__c();
                b= bvPTMap.get(ptr.Product_Test__c);
                if(b!=null)
                {
                   
                    if(b.BV2__Author_Email_Address__c == ptr.Email__c){
                        System.debug('INSIDE>>>>>>');
                        b.Product_Test_Registration__c=ptr.id;
                        bvMap.put(b.id,b);  
                    }
                }
            }
        }
    }
    for(BV2__Interaction__c  bv: Trigger.new)
    {
        BV2__Interaction__c b=bvMap.get(bv.id);
        System.debug('Check Interaction::????::::'+b);
        if(b!=null){
            bv.Product_Test_Registration__c=b.Product_Test_Registration__c;
            bv.Summary_Review_Title__c=bv.BV2__Subject__c;
        }
    } 
    }  
    
}