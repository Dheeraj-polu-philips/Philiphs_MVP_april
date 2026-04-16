/**
* @ClassName : B2C_PTP_Product_Test_Registration
* @Description : Helper class for Asset trigger B2C_PTP_Product_Test_RegistrationTrigger
* @Author :   
* @CreateDate:    
* #############Change Request Log#############
*  Modified by     Version     Change Date   Change Description
Bindesh Kushwaha  1.1       25-May-2018   Updated the logic to enable the flag "Did they register for previous tests" on PTR; Line 61
Bindesh Kushwaha  1.2       02-Dec-2018   Updated the logic for Did they Complete all Tests field on PTR; Line
* Modified by Mehaboob Arshiya - 08-Aug-2025 - US3776763 - ApexGuruFix - soql_using_in_bind_variable_comparison at line 242 and soql_with_negative_expressions at line 131
**/  
public class B2C_PTP_Product_Test_Registration {
    
    String  personAcctId;
    public static Boolean completed=false, stat=false;
    public List<Product_Test_Registration__c> ptList=new List<Product_Test_Registration__c>();
    public List<Product_Test_Registration__c> ProductTestRegList=new List<Product_Test_Registration__c>();
    public   Product_Test_Registration__c pptr;
    public   List<Product_Test_Registration__c> ptrList2;
    
    //Method to populate the EnlistmentQuestionAndAnswers fields as these fields are long text area 
    //and cannot be used in formula fields
    public static void updateEnlistmentQuestionAndAnswers(List<Product_Test_Registration__c> ptrList){
        
        for(Product_Test_Registration__c ptr:ptrList)
        {
            if(ptr.Enlistment_Question_1__c!=NULL || ptr.Enlistment_Answer_1__c!=NULL) 
                ptr.Enlistment_Question_and_Answer_1__c='Question 1:'+ptr.Enlistment_Question_1__c+'\n\nAnswer 1:'+ptr.Enlistment_Answer_1__c;
            
            if(ptr.Enlistment_Question_2__c!=NULL || ptr.Enlistment_Answer_2__c!=NULL)
                ptr.Enlistment_Question_and_Answer_2__c='Question 2:'+ptr.Enlistment_Question_2__c+'\n\nAnswer 2:'+ptr.Enlistment_Answer_2__c;
            
            if(ptr.Enlistment_Question_3__c!=NULL || ptr.Enlistment_Answer_3__c!=NULL) 
                ptr.Enlistment_Question_and_Answer_3__c='Question 3:'+ptr.Enlistment_Question_3__c+'\n\nAnswer 3:'+ptr.Enlistment_Answer_3__c;
            
            if(ptr.Enlistment_Question_4__c!=NULL || ptr.Enlistment_Answer_4__c!=NULL) 
                ptr.Enlistment_Question_and_Answer_4__c='Question 4:'+ptr.Enlistment_Question_4__c+'\n\nAnswer 4:'+ptr.Enlistment_Answer_4__c;
            
            
            if(ptr.Enlistment_Question_5__c!=NULL || ptr.Enlistment_Answer_5__c!=NULL)
                ptr.Enlistment_Question_and_Answer_5__c='Question 5:'+ptr.Enlistment_Question_5__c+'\n\nAnswer 5:'+ptr.Enlistment_Answer_5__c;
            
        }
    }
    
    //Method to check if the users have previously registered for the test and if so whether they have
    //successfully completed the tests
    
    public void checkRegistrationForPreviousTests(List<Product_Test_Registration__c> ptrList)
    {
        System.debug('@@Inside checkRegistrationForPreviousTests');
        // if(ptrList!=NULL) {
        Set<Id> SetofPersonAccountId = new Set<Id>();
        Set<Id> SetofPTId = new Set<Id>();
        List<Product_Test_Registration__c> ptrList2 = new List<Product_Test_Registration__c>();
        for(Product_Test_Registration__c ptr : ptrList)
        {
            SetofPersonAccountId.add(ptr.Person_Account__c);
            SetofPTId.add(ptr.Id);
        }
        System.debug('@@SetofPersonAccountId'+SetofPersonAccountId);
        System.debug('@@SetofPTId'+SetofPTId);
        if(SetofPersonAccountId!=NULL)
            ptrList2=[SELECT Id,Name,Status__c,Did_they_complete_all_tests__c,Did_they_register_for_previous_tests__c
                      from Product_Test_Registration__c 
                      WHERE Person_Account__c IN:SetofPersonAccountId
                      AND Id NOT IN:SetofPTId] ; 
        
        System.debug('@@ptrList2'+ptrList2);
        //1st For-loop to loop Trigger.New records coming from the trigger 
        for(Product_Test_Registration__c ptr:ptrList)
        {
            //check if they have registered for any test before
            if(ptrList2.size()>=1){
                ptr.Did_they_register_for_previous_tests__c=true;
                //If registered whether they have completed the test 
                //2nd for loop to iterate thru the list of ptr recods fetched from the ptrList2 list     
                for(Product_Test_Registration__c ptr2:ptrList2)
                {
                    if(ptr2.Status__c=='Closed' || ptr2.Status__c=='Closed - Incomplete')
                    { 
                        completed=true;
                    }
                }
                if(completed==true)
                    ptr.Did_they_complete_all_tests__c=true;
            } 
            else
            {
                ptr.Did_they_register_for_previous_tests__c=false;  
                ptr.Did_they_complete_all_tests__c=false; 
            }
            
            if(ptr.Blacklisted__c==true)
                ptr.Status__c='Rejected';
        } //end of 1st ptr for loop
        
        
    }//end of method
    
    //Method to check the PTR is blacklisted, if yes make the Status as 'Rejected'     
    public static void markBlacklistedPTRAsRejected(List<Product_Test_Registration__c> listRegistrations){
        system.debug('***in markBlacklistedPTRAsRejected');
        system.debug('***stat:'+stat);
        if(listRegistrations != null && !listRegistrations.isEmpty()){
            for(Product_Test_Registration__c ptrObj : listRegistrations){
                if(ptrObj.Blacklisted__c == true && stat==false && ptrObj.Status__c != 'Rejected' && ptrObj.Status__c != 'Closed' 
                   && ptrObj.Status__c != 'Closed - Incomplete'){
                       system.debug('***ptrObj:'+ptrObj);
                       ptrObj.Status__c = 'Rejected';
                   }
            }
            stat=true;
        }    
    }
    
    public static void markPTRAccountBlacklisted(List<Product_Test_Registration__c> listRegistrations){
        system.debug('***in markPTRAccountBlacklisted');
        if(listRegistrations != null && !listRegistrations.isEmpty()){
            set<Id> accountIdSet = new set<Id>();
            Map<Id,String> MapofAccountandLocale = new Map<Id,String>();
            for(Product_Test_Registration__c ptrObj : listRegistrations){
                if(ptrObj.Blacklisted__c == true && ptrObj.Status__c == 'Rejected'){
                    accountIdSet.add(ptrObj.Person_Account__c);
                    MapofAccountandLocale.put(ptrObj.Person_Account__c,ptrObj.Locale__c);
                }
            }
            system.debug('***accountIdSet :'+accountIdSet);
            List<Account> listAccountToUpdate = new List<Account>();
            if(accountIdSet != null && !accountIdSet.isEmpty()){
                List<Account> listAccount = [SELECT Id, PTP_Blacklisted__c FROM Account WHERE Id IN : accountIdSet AND PTP_Blacklisted__c = false];
                system.debug('***listAccount:'+listaccount);
                if(listAccount != null && !listAccount.isEmpty()){
                    for(Account accObj : listAccount){
                        accObj.PTP_Blacklisted__c = true;
                        listAccountToUpdate.add(accObj);
                    }
                    system.debug('***listAccountToUpdate:'+listAccountToUpdate);
                    if(listAccountToUpdate.size() > 0 && listAccountToUpdate != null && !listAccountToUpdate.isEmpty()){
                        update listAccountToUpdate;
                    }
                }
            }
        }
    }
    

/**
* @US213297
* @Name:    Product Tester in active tests.
* @description : Method to check the Product Tester is participating in more than one test at a time.
*/
    public static void CheckPersonAccountActive(List<Product_Test_Registration__c> ProductTestRegList) {
        Set<ID> ptrId =new Set<ID>();
        for (Product_Test_Registration__c ptestreg : ProductTestRegList) {
            Product_Test_Registration__c oldptestreg = (Product_Test_Registration__c)Trigger.oldMap.get(ptestreg.Id);
            if (oldptestreg.Status__c <> ptestreg.Status__c) {
                ptrId.add(ptestreg.Id); 
            }
        }
        System.debug('System.isFuture()>>>>>>>>>>>>>>>'+System.isFuture());
        System.debug('System.isBatch()>>>>>>>>>>>>>>>'+System.isBatch());
        if(System.isBatch()){
            System.debug('Future>>>>>>>>>>>>>>>');
            if(!ptrId.isEmpty())
            CheckPersonAccountActiveNONFuture(ptrId);
        }        
        else{
            System.debug('Future>>>>>>NOT>>>>>>>>>');
            if(!ptrId.isEmpty())
            CheckPersonAccountActiveFuture(ptrId);
        }
       
    }
    @future
    public static void CheckPersonAccountActiveFuture(Set<ID> ProductTestRegID) {
        List<Account> UpdateList=new List<Account>();
        
        List<Product_Test_Registration__c> PtrLst = [Select id,Person_Account__c,Person_Account__r.In_Active_Tests__c,Status__c from Product_Test_Registration__c where id=:ProductTestRegID];
        System.debug('PtrLst>>>>>>?????>>>>>>'+PtrLst);
        
        for (Product_Test_Registration__c ptestreg : PtrLst) {
            if(ptestreg.Person_Account__r.In_Active_Tests__c == false && ptestreg.Status__c!='Draft' && ptestreg.Status__c!='Rejected' &&  ptestreg.Status__c!='Closed'){
                Account acc = new Account();
                acc.id = ptestreg.Person_Account__c;
                acc.In_Active_Tests__c= true;
                UpdateList.add(acc);
            }
            else if(ptestreg.Person_Account__r.In_Active_Tests__c == True && ptestreg.Status__c=='Closed'){
                Account acc = new Account();
                acc.id= ptestreg.Person_Account__c;
                acc.In_Active_Tests__c= false;
                UpdateList.add(acc);
            }
        }
        
        if(!UpdateList.isEmpty()){
            Map<Id, Account> mapAccount = new Map<Id, Account>();
            for(Account acc : UpdateList){
                mapAccount.put(acc.Id, acc);
            }
            update mapAccount.values();
        } 
    }
    
    public static void CheckPersonAccountActiveNONFuture(Set<ID> ProductTestRegID) {
        List<Account> UpdateList=new List<Account>();
        
        List<Product_Test_Registration__c> PtrLst = [Select id,Person_Account__c,Person_Account__r.In_Active_Tests__c,Status__c from Product_Test_Registration__c where id=:ProductTestRegID];
        System.debug('PtrLst>>>>>>?????>>>>>>'+PtrLst);
        
        for (Product_Test_Registration__c ptestreg : PtrLst) {
            if(ptestreg.Person_Account__r.In_Active_Tests__c == false && ptestreg.Status__c!='Draft' && ptestreg.Status__c!='Rejected' &&  ptestreg.Status__c!='Closed'){
                Account acc = new Account();
                acc.id = ptestreg.Person_Account__c;
                acc.In_Active_Tests__c= true;
                UpdateList.add(acc);
            }
            else if(ptestreg.Person_Account__r.In_Active_Tests__c == True && ptestreg.Status__c=='Closed'){
                Account acc = new Account();
                acc.id= ptestreg.Person_Account__c;
                acc.In_Active_Tests__c= false;
                UpdateList.add(acc);
            }
        }
        
        if(!UpdateList.isEmpty()){
            Map<Id, Account> mapAccount = new Map<Id, Account>();
            for(Account acc : UpdateList){
                mapAccount.put(acc.Id, acc);
            }
            update mapAccount.values();
        } 
    }
  
    /**
* @Description : This method will create an asset for the Product on Person Account when PTR status is Product Sent and 
Product Test is of known type
US230542 changes
*/
    public static void createAsset(List<Product_Test_Registration__c> productTestRegList) {
        Map<Id, Product_Test_Registration__c> productTestRegListMap = new Map<Id, Product_Test_Registration__c>(productTestRegList);
        List<Product_Test_Registration__c> listProductTestRegistrations = [SELECT Id, Status__c, Person_Account__c,
                                                                           Product_Test__c, Product_Test__r.Product__r.Name, Product_Test__r.Product__c,
                                                                           Product_Test__r.RecordType.Name, Product_Test__r.Product_Name__c
                                                                           FROM Product_Test_Registration__c WHERE Id IN: productTestRegListMap.keyset()];
        
        List<Asset> listAsset = new List<Asset>();
        if(listProductTestRegistrations != null && !listProductTestRegistrations.isEmpty()){
            for(Product_Test_Registration__c ptrObj : listProductTestRegistrations){
                if(ptrObj.Status__c == 'Product Sent' && ptrObj.Product_Test__r.RecordType.Name != 'UnKnown Products'){
                    Asset assetObj = new Asset();
                    assetObj.Product2Id = ptrObj.Product_Test__r.Product__c;
                    assetObj.Name = ptrObj.Product_Test__r.Product__r.Name +' ['+system.now().format()+']';
                    assetObj.AccountId = ptrObj.Person_Account__c;
                    listAsset.add(assetObj);
                }         
            }            
            insert listAsset;
        }         
    }
    
    
    public static void ParticipatedEarlier(List<Product_Test_Registration__c> ProductTestRegList1) {
        
        Set<ID> acctIDSet=new Set<ID>();
        Set<ID> accIDSetPart=new Set<ID>();
        
        List<Account> UpdateParticipateEarlier =new List<Account>();
        
        List<Product_Test_Registration__c> ptrLst=new List<Product_Test_Registration__c>();
        
        for (Product_Test_Registration__c ptestreg : ProductTestRegList1) {
            Product_Test_Registration__c oldptestreg = (Product_Test_Registration__c)Trigger.oldMap.get(ptestreg.Id);
            if (oldptestreg.Status__c <> ptestreg.Status__c) {
                acctIDSet.add(ptestreg.Person_Account__c);
                
            }
        }
        
        ptrLst=[SELECT Id,Status__c,Person_Account__c from Product_Test_Registration__c WHERE Person_Account__r.Id=:acctIDSet];
        
        
        for (Product_Test_Registration__c ptestreg : ptrLst) {
            
            if(ptestreg.Status__c =='Closed' || ptestreg.Status__c =='Closed - Incomplete'){
                accIDSetPart.add(ptestreg.Person_Account__c);
                
            }
        }
        for(Account acc : [SELECT Id, Participated_before__c from Account where Id IN :accIDSetPart]){
            acc.Participated_before__c  = True;
            UpdateParticipateEarlier.add(acc);
            
            
        }
        if(UpdateParticipateEarlier.size()>0)
            update UpdateParticipateEarlier;
        
        
        
    }
    
    Public static void EnlistmentValidation(List<Product_Test_Registration__c> lstptr)
    {
        Set<Id> producttestid = new Set<Id>();
        Set<Id> personaccountid = new Set<Id>();
        Map<Id,Id> mapofptandaccount = new Map<Id,Id>();
        system.debug('ptr List is--->'+lstptr);
        for(Product_Test_Registration__c ptr: lstptr)
        {
            producttestid.add(ptr.Product_Test__c);
        }
        
        List<Product_Test_Registration__c> lstallptr = [Select Id,Person_Account__c,Product_Test__c from Product_Test_Registration__c where Product_Test__c IN: producttestid];
        for(Product_Test_Registration__c ptrold: lstallptr)
        {
            
            personaccountid.add(ptrold.Person_Account__c);
            
        }
        
        system.debug('set here contains'+personaccountid);
        
        for(Product_Test_Registration__c ptr: lstptr)
        {
            system.debug('set contains'+personaccountid);
            
            
            if(personaccountid.contains(ptr.Person_Account__c))
            {
                system.debug('Inside error');
                String errormessage = System.Label.B2C_PTP_EnlistTwiceError;
                ptr.addError(errormessage);
                
            }
            
            
            
        } 
        
        
    }
    
    // Get unanswered Review @Rahul Sharma, PTP
    public static void reviewsNotSubmitted(List<Product_Test_Registration__c> listRegistrations)
    {
        system.debug('reviewsNotSubmitted'+listRegistrations);
        if(listRegistrations.size() > 0)
        {
            set<String> ptrIds = new set<String>();
            List<Product_Test_Registration__c> listRegistrations2 = new List<Product_Test_Registration__c>();
            for(Product_Test_Registration__c pt: listRegistrations)
            {
                ptrIds.add(pt.Id);
            }
            if(ptrIds.size() > 0)  
            {
                List<Product_Test_Registration__c> listRegistrations1 = [Select Product_Test__r.Number_of_Reviews__c,Review_1__c ,Review_2__c ,Review_3__c ,Review_4__c ,Review_5__c ,Review_6__c ,Review_7__c ,Review_8__c ,Review_9__c ,Review_10__c,
                                                                         Product_Test__r.Platform_Name_1__c,Philips_Review_Submitted__c,Product_Test__r.Platform_Name_2__c,Product_Test__r.Platform_Name_3__c,Product_Test__r.Platform_Name_4__c,Product_Test__r.Platform_Name_5__c,
                                                                         Product_Test__r.Platform_Name_6__c,Review_Submitted_Platforms__c,Status__c,Temporary_Philips_Review_Submitted__c, Number_of_Reminders_Sent__c,Number_of_Reviews_Left__c,Review_Left_Platforms_1__c,Product_Test__r.Platform_Name_7__c,Product_Test__r.Platform_Name_8__c,Product_Test__r.Platform_Name_9__c,Product_Test__r.Platform_Name_10__c  
                                                                         from Product_Test_Registration__c  where id in : ptrIds];
                if(listRegistrations1.size() > 0)
                {   
                    for(Product_Test_Registration__c ptr: listRegistrations1)
                    {
                        integer j = (ptr.Product_Test__r.Number_of_Reviews__c).intValue();
                        string platforms,platforms1,platformName;
                        if(ptr.Status__c == 'Review' && ptr.Number_of_Reviews_Left__c > 0)
                        {
                            integer i = 1;  
                            //US625379
                            if(ptr.Philips_Review_Submitted__c == false && i<= j)
                            {
                                platforms = ptr.Product_Test__r.Platform_Name_1__c;
                            } 
                            if(ptr.Review_1__c != null  && i<= j)
                            {
                                platforms1 = ptr.Product_Test__r.Platform_Name_1__c;   
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1;
                            platformName = ptr.Product_Test__r.Platform_Name_2__c;
                            if(ptr.Review_2__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_2__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);      
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1; 
                            platformName = ptr.Product_Test__r.Platform_Name_3__c;
                            if(ptr.Review_3__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_3__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);    
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1; 
                            platformName = ptr.Product_Test__r.Platform_Name_4__c;
                            if(ptr.Review_4__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_4__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);                        
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1; 
                               system.debug('Value of i-->'+i);
                            platformName = ptr.Product_Test__r.Platform_Name_5__c;
                            if(ptr.Review_5__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_5__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);                        
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1;        
                            platformName = ptr.Product_Test__r.Platform_Name_6__c;
                            if(ptr.Review_6__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_6__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);                        
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1;        
                            platformName = ptr.Product_Test__r.Platform_Name_7__c;
                            if(ptr.Review_7__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_7__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);                        
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1;        
                            platformName = ptr.Product_Test__r.Platform_Name_8__c;
                            if(ptr.Review_8__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_8__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);                        
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1;        
                            platformName = ptr.Product_Test__r.Platform_Name_9__c;
                            if(ptr.Review_9__c == null && i<= j)
                            {   
                                platforms = leftPlatformValue(i,j,platforms,platformName);
                            }
                            if(ptr.Review_9__c != null && i<= j)
                            {
                                platforms1 = submitPlatformValue(i,j,platforms1,platformName);                        
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                            i = i+1;        
                            if(ptr.Review_10__c == null && i == j)
                            {   
                                if(platforms != null)
                                    platforms = platforms + ' and '+ ptr.Product_Test__r.Platform_Name_10__c;
                                else
                                    platforms = ptr.Product_Test__r.Platform_Name_10__c;
                            }
                            if(ptr.Review_10__c != null && i == j)
                            {
                                if(platforms1 != null)
                                    platforms1 = platforms1 + ' and '+ ptr.Product_Test__r.Platform_Name_10__c;
                                else
                                    platforms1 = ptr.Product_Test__r.Platform_Name_10__c;
                            }
                            if(i==j)
                            {
                                ptr.Review_Left_Platforms_1__c = platforms;
                                ptr.Review_Submitted_Platforms__c = platforms1;
                                listRegistrations2.add(ptr);      
                                continue;
                            }
                            
                        }
                    } 
                    system.debug('reviewsNotSubmitted'+listRegistrations2);
                    try{//update the record         
                        update listRegistrations2;  
                    }catch(Exception e){ System.debug(e); }    
                }
            }
        }
    }
    
    public static string leftPlatformValue(Integer i, Integer j, String platforms, String PlatformName)
    {
        if(platforms != null)
        {
            if(i<j)
                platforms = platforms + ', '+ PlatformName;
            else
                platforms = platforms + ' and '+ PlatformName;
        }
        else
            platforms = PlatformName;
        
        return platforms;
    }
    
    public static string submitPlatformValue(Integer i, Integer j, String platforms1, String PlatformName)
    {
        if(platforms1 != null)
        {
            if(i<j)
                platforms1 = platforms1 + ', '+ PlatformName;
            else
                platforms1 = platforms1 + ' and '+ PlatformName;
        }
        else
            platforms1 = PlatformName;
        
        return platforms1;
        
    } 
    
    public static void updateVoucherStatustoClosed(List<Product_Test_Registration__c> lstptr){
        Set<Id> producttestid = new Set<Id>();
        List<Product_Test_Registration__c> ptrtoApproveUpdate = new List<Product_Test_Registration__c>();
        List<String> strPASplit = new List<String>();
        List<PTP_Voucher__c> completedVouchrs = new List<PTP_Voucher__c>();
        List<PTP_Voucher__c> vouchrsList = new List<PTP_Voucher__c>();
        for(Product_Test_Registration__c ptrTwo: lstptr)
        {
            producttestid.add(ptrTwo.Product_Test__c);
        }
        List<Product_Test__c> prdtTst = [Select Id,Send_discount_code__c From Product_Test__c where Id IN: producttestid limit 1];
        System.debug('prdtTst:::::'+prdtTst);
        completedVouchrs =[Select id,Voucher_Used__c,Voucher_For__c,PTP_Voucher_Code__c,Voucher_Used_In_PTR__c from PTP_Voucher__c where Voucher_Used_In_PTR__c =: false And Product_Test__c IN: producttestid And Voucher_For__c ='Upon completion'];
        System.debug('completedVouchrs::::::::::'+completedVouchrs);
        If(prdtTst.size() > 0 && prdtTst[0].Send_discount_code__c != null){
            strPASplit = (prdtTst[0].Send_discount_code__c).split(';');//PTP
            for(Product_Test_Registration__c ptr: lstptr){
                Integer j = 0;
                if(ptr.Status__c =='Closed'){
                    //if(ptr.PTP_Voucher_Code__c == '' || ptr.PTP_Voucher_Code__c == null){
                    System.debug('PTP_Voucher_Code__c is blank:::::');
                    if(prdtTst[0].Send_discount_code__c != null && strPASplit.contains('Upon Completion')){
                        System.debug('For Upon Completion::::::::::::::');
                        
                        if(completedVouchrs.size() > 0)  {                  
                            ptr.PTP_Voucher_Code__c = completedVouchrs[j].PTP_Voucher_Code__c;
                            completedVouchrs[j].Voucher_Used_In_PTR__c = true;
                            System.debug('vouchrsList::::::::'+vouchrsList);
                            vouchrsList.add(completedVouchrs[j]);
                        }
                        System.debug('vouchrsList::::::After::'+vouchrsList);
                        j = j+1;
                        ptrtoApproveUpdate.add(ptr);
                    }                    
                }
            }
            try{
                System.debug('vouchrsList::::At time of ::::'+vouchrsList);
                update vouchrsList;
            }
            Catch(Exception e){System.debug('An error occurs'+ e.getMessage());}
        }
    }
}