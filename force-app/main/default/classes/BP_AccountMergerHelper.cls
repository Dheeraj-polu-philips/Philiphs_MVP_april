/***************************************************************************************************************************
Name: BP_AccountMergerHelper
Copyright : Philips
Project: Oral Health care
============================================================================================================================
Purpose: This class will merge the loosing account with winning account by merging the order, opportunity, orderline
standard activities, task, event and account and delete the related opportunity and account..
============================================================================================================================
Test Class:  BP_OHCTestCheck,BP_AccountMergerHelper_Test 
History

VERSION     AUTHOR                  DATE            DETAIL 
1.0 		Sameer Rath      		04-Jun-2020     This class will merge the loosing account with winning account by merging 
                                                    the order, opportunity, orderline standard activities, task, event and 
                                                    account and delete the related opportunity and account..
1.1 		Sameer Rath      		01-Sep-2020     Mulitple secondary account should merge in a single transaction. 
1.2 		Naresh Chenikkayala		13-Oct-2023     Related to 2847024. As part of this story Primary Account Powerserv id 
                                                    will update with Secondary account PowerCervID if user is enbled Override 
                                                    the Customer Number flag during the merge.
1.3 		Naresh Chenikkayala		13-Oct-2023     Related to 2920096. As part of this story when I merge accounts all the 
                                                    related information should be transferred to primary account. 
1.4 		Naresh Chenikkayala		01-Jan-2024     Related to 2952978. As part of this story when I merge accounts all the 
                                                    related information (Visit and Child Account of Secondary account) should 
                                                    be transferred to primary account
1.5			Hrishikesh Upadhye		25-04-2024		Related to fix - US3128044 to add marketing attribute while merging prospect
												    account into Customer account 

***************************************************************************************************************************/

public with Sharing class BP_AccountMergerHelper implements Queueable {
    public string winId; // winning ID or primary account
    public list<string> loseIds; // All the related secondary accounts of primary
    public map<string,string> pwIdCombo; // collect powercerv ids of all the secondary accounts
    public list<sObject> updateObjList; // Update sobject list
    public string secAccPowercervId;
    public Boolean updatePowercervIdFlag;
    public MarketingAttrWrapper wrapAccDetails;
    public Boolean isErrorFlag;

    
    // Constructor defination
    public BP_AccountMergerHelper(string wId, list<string> lIds){
        winId = wId;
        loseIds = lIds;
        updateObjList = new list<sObject>();
        pwIdCombo = new map<string,string>();
        wrapAccDetails = new MarketingAttrWrapper();
        List<Database.SaveResult> updateResults = new List<Database.SaveResult>();      
        for(account acc:[SELECT id, BP_PowerCerv_Account_Id__c FROM Account where id in :lIds]){
            pwIdCombo.put(acc.id,acc.BP_PowerCerv_Account_Id__c);
        }
        //update Primary Account Powercerv id Only when User is enabled the Override the Customer Number flag during Merge.
        updatePowercervIdFlag = false;
        for(account ac:[SELECT id, BP_PowerCerv_Account_Id__c ,BP_Account_Winning_ID__c FROM Account where id in :lIds and BP_Override_the_Customer_Number__c = true limit 1]){    
            updatePowercervIdFlag = true;
            secAccPowercervId = ac.BP_PowerCerv_Account_Id__c;            
        }

		/*Start Related to fix - US3128044 by Hrishikesh 25-04-2024 */        
        //update marketing attribute into winning account for DACH market.
        for(account acc:[SELECT id, BP_PowerCerv_Account_Id__c ,BP_Market__c,BP_ZoomClassification__c,BP_SonicareRecommendationLadder__c,
                         BP_ZoomRecommendationLadder__c,BP_Specialty__c,BP_Customer_Type__c,BP_Total_Ops__c,
                         BP_ProphylaxisDept__c,BP_Total_ProphylaxisRoom__c,BP_Hygienists__c,BP_Avg_patients_day__c,
                         BP_Toothbrush_Technology__c,BP_Recommender_Status__c,BP_Toothbrush_Sales__c,BP_TeethWhiteningPractice__c,
                         BP_ToothWhiteningSessions__c,BP_BleachingMaterialUsed__c,BP_In_Chair_Whitening_Status__c,
                         BP_Take_Home_Whitening_Status__c,BP_Zoom_LetterOfAgreement__c,BP_Zoom_finder__c,BP_ETPTrialsOffered__c,
                         BP_AirflossDemoModels__c,BP_Total_SonicareDemoModels__c,BP_TotalSonicareForKidsDemoModels__c,BP_PowerFlosserDemoModels__c,
                         BP_Number_Soni_models__c,BP_Take_home_materials__c,BP_Zoom_materials_demo__c,BP_Flyers__c,BP_Posters__c,
                         BP_ZoomCustomerLoyaltyProgram__c,BP_Sales_Group__c,BP_RecommenderStatusInterDental__c FROM Account where id in :lIds and BP_Market__c = 'DACH' limit 1]){
            wrapAccDetails.zoomClassification = acc.BP_ZoomClassification__c;
            wrapAccDetails.sonicareRecomLadder=acc.BP_SonicareRecommendationLadder__c;
            wrapAccDetails.zoomRecomLadder=acc.BP_ZoomRecommendationLadder__c;
            wrapAccDetails.speciality=acc.BP_Specialty__c;
            wrapAccDetails.customerType=acc.BP_Customer_Type__c;
            wrapAccDetails.totalOps=(Integer)acc.BP_Total_Ops__c;
            wrapAccDetails.prophylaxisDept=acc.BP_ProphylaxisDept__c;
            wrapAccDetails.totalProphylRoom=(Integer)acc.BP_Total_ProphylaxisRoom__c;
            wrapAccDetails.hygienists=(Integer)acc.BP_Hygienists__c;
            wrapAccDetails.avgPatientPerDay=(Integer)acc.BP_Avg_patients_day__c;
            wrapAccDetails.toothbrushTech=acc.BP_Toothbrush_Technology__c;
            wrapAccDetails.recommenderStatus=acc.BP_Recommender_Status__c;
            wrapAccDetails.toothbrushSales=acc.BP_Toothbrush_Sales__c;
            wrapAccDetails.teethWhiteningPract=acc.BP_TeethWhiteningPractice__c;
            wrapAccDetails.toothWhiteningSession=acc.BP_ToothWhiteningSessions__c;
            wrapAccDetails.bleechingMaterial=acc.BP_BleachingMaterialUsed__c;
            wrapAccDetails.inChairWhitening=acc.BP_In_Chair_Whitening_Status__c;
            wrapAccDetails.takeHomeWhitening=acc.BP_Take_Home_Whitening_Status__c;
            wrapAccDetails.zoomLetterAggrement=acc.BP_Zoom_LetterOfAgreement__c;
            wrapAccDetails.zoomfinder=acc.BP_Zoom_finder__c;
            wrapAccDetails.etpTrialOffered=acc.BP_ETPTrialsOffered__c;
            wrapAccDetails.airflossdemo=(Integer)acc.BP_AirflossDemoModels__c;
            wrapAccDetails.totalSonicareDemo =(Integer)acc.BP_Total_SonicareDemoModels__c;
            wrapAccDetails.totalSonicareKidsDemo =(Integer)acc.BP_TotalSonicareForKidsDemoModels__c;
            wrapAccDetails.powerFlosseDemo =(Integer)acc.BP_PowerFlosserDemoModels__c;
            wrapAccDetails.numberSoniModel =(Integer)acc.BP_Number_Soni_models__c;
            wrapAccDetails.takeHomeMaterials =(Integer)acc.BP_Take_home_materials__c;
            wrapAccDetails.zoomMaterialDemo =(Integer)acc.BP_Zoom_materials_demo__c;
            wrapAccDetails.flyers = acc.BP_Flyers__c;
            wrapAccDetails.posters = acc.BP_Posters__c;
            wrapAccDetails.zoomCustomerLoyalty = acc.BP_ZoomCustomerLoyaltyProgram__c;
            wrapAccDetails.salesGroup = acc.BP_Sales_Group__c;
            wrapAccDetails.recommStatusInterDental = acc.BP_RecommenderStatusInterDental__c;
        }
        /*End Related to fix - US3128044 by Hrishikesh 25-04-2024 */
        //changes related to WCMS fields START by Hrishikesh 19-08-2025
            /*if(a.WC_Unique_Identification__c!=null && a.WC_SAP_Identification__c!=null){
                a.WC_Unique_Identification__c
                a.WC_SAP_Identification__c
                a.WC_Deletion_Flag__c
                a.WC_Email__c
                a.WC_Home_Address__CountryCode__s
                a.WC_Home_District__c
                a.WC_Home_Address__StateCode__s
                a.WC_Home_Address__PostalCode__s
                a.WC_Home_Address__City__s
                a.WC_Home_Address__Street__s
                a.WC_Language__c
                a.WC_Group_Code__c
                a.WC_Customer_Classification_Code__c
                a.WC_Central_order_block_for_customer__c
                a.WC_Central_billing_block_for_customer__c
                a.WC_Central_deliveryblock_for_customer__c
                a.WC_Reporting_Organization__c
            }
            */

            //changes related to WCMS fields END 

        addElements(getAllOrder());
        addElements(getManualOpportunity());
        addElements(getAllActivites());
        addElements(getAllAssets());
        addElements(getAllContacts());
        addElements(getAllCases());        
        addElements(getAllSamplings());
        addElements(getAllVisits());
        addElements(getAllSecchildAccounts());
        addElements(getAllSurveys());
        getAllFiles();
        getAllAccountQuotas();
        
        if(updateObjList.size() > 0){
            Savepoint sp = Database.setSavepoint(); //Added US 3250580 
            updateResults = Database.UPDATE(updateObjList, false);
            //Start US 3250580          
            Boolean isError = false;
            for(Integer i=0;i<updateResults.size();i++){
                if(!updateResults.get(i).isSuccess()){
                    isError = true;
                    break;
                }
            }
            if(isError) {
                Database.rollback(sp);
            }
            //End US 3250580
        }
        if(updateResults!=Null && !updateResults.isEmpty()){
            checkRecords(updateResults, updateObjList);
        }
        
    }
    
    // Asynchronus Execution
    public void execute(QueueableContext context) {     
        LIST<sObject> objList = new LIST<sObject>();
        List<Database.SaveResult> updateResults = new List<Database.SaveResult>();   
        objList = checkForAutoOpportunity();
        if(objList.size() > 0){
            Savepoint sp = Database.setSavepoint();			//Added US 3250580 
            updateResults = Database.UPDATE(objList, false);
            //Start US 3250580
            Boolean isError = false;
            for(Integer i=0;i<updateResults.size();i++){
                if(!updateResults.get(i).isSuccess()){
                    isError = true;
                    break;
                }
            }
            if(isError) {
                Database.rollback(sp);
            }
            //End US 3250580
        }
        if(updateResults!=Null && !updateResults.isEmpty()){
            checkRecords(updateResults,objList);   
        }
      
        
        
        //deleteAccount();			//Commented for US 3250580 
        //update Primary Account Powercerv id Only when User is enabled the Override the Customer Number flag during Merge.
        /*Start Related to fix - US3128044 by Hrishikesh 25-04-2024 */
        //    updateWiningAccount(updatePowercervIdFlag,secAccPowercervId,wrapAccDetails);
        /*End Related to fix - US3128044 by Hrishikesh 25-04-2024 */
        
        //Start US 3250580
        Boolean isError = false;
        for(Integer i=0;i<updateResults.size();i++){
            if(!updateResults.get(i).isSuccess()){
                isError = true;
                break;
            }
        }     
		if(!isError && (isErrorFlag == null || !isErrorFlag)) {
            updateWiningAccount(updatePowercervIdFlag,secAccPowercervId,wrapAccDetails);
 			deleteAccount();
        	}
        //END US 3250580
    	}
    
    // Evaluate all the auto opportunity of secondary
    private list<sObject> checkForAutoOpportunity(){
        list<sObject> objList = new list<sObject>();
        list<string> autoOppId = new list<string>();
        for( opportunity opp: [SELECT id FROM opportunity WHERE accountId in :loseIds AND 
                               BP_Auto_Opportunity__c = true]){ 
                                   autoOppId.add(opp.id);
                               }
        
        list<OrderItem> allOHCOrderItem = new list<orderItem>();
        map<id,list<date>> orderWithShippedDt = new map<id,list<date>>();
        for(OrderItem temp : [select id,OrderId,BP_FY_Shipping_Dt__c from OrderItem
                              where BP_Opportunity__c in :autoOppId]){
                                  if(orderWithShippedDt.keySet().contains(temp.OrderId)){
                                      orderWithShippedDt.get(temp.OrderId).add(temp.BP_FY_Shipping_Dt__c);
                                  }
                                  else{
                                    orderWithShippedDt.put(temp.OrderId,new list<date>{temp.BP_FY_Shipping_Dt__c});
                                    //allOHCOrderItem.add(temp);            
                                  }  
                                  allOHCOrderItem.add(temp); //Related to fix - US3176835 14-06-2024
                              }
        if(orderWithShippedDt.keySet().size() > 0){
            map<string,string> orderTable = BP_OrderitemTriggerHelper.searchForOpportunity(orderWithShippedDt);            
            for(orderItem temp :allOHCOrderItem){
                string keyF = temp.OrderId+'#'+string.valueOf(temp.BP_FY_Shipping_Dt__c);                
                if(orderTable.keySet().contains(keyF)){                    
                    objList.add(new orderItem(id=temp.id,BP_Opportunity__c = orderTable.get(keyF)));
                }
            }    
        }
        return objList;
    }
    
    public void addElements(list<sObject> tempData){
        if(tempData.size() > 0){
            updateObjList.addAll(tempData);
        }
    }
    
    // get all the orders of secondary account
    private list<sObject> getAllOrder(){
        list<sObject> tempObj = new list<sObject>();
        for(order orx :[SELECT id, accountId, BP_Merged_Account_Powercerv_Id__c FROM Order Where accountID in :loseIds]){
            tempObj.add(new order(id=orx.id, accountId=winId, BP_Merged_Account_Powercerv_Id__c=pwIdCombo.get(orx.accountId)));
        }
        return tempObj;
    }
    
    // get all manual opportunities of secondary account
    private list<sObject> getManualOpportunity(){
        string sendTerritory;
        list<sObject> objList = new list<sObject>();
        list<ObjectTerritory2Association> tempType = [SELECT Territory2Id FROM ObjectTerritory2Association 
                                                      WHERE Territory2.Territory2Type.DeveloperName = 'Territory' 
                                                      AND ObjectId=:winId LIMIT 1];
        if(tempType.size()> 0){
            sendTerritory = tempType[0].Territory2Id; 
        }   
        else{
            sendTerritory = null; 
        }
            
        for(opportunity opp: [SELECT id,accountID,territory2Id,BP_Merged_Account_Powercerv_Id__c FROM opportunity where accountId in :loseIds AND BP_Auto_Opportunity__c = false]){ 
              opp.BP_Merged_Account_Powercerv_Id__c = pwIdCombo.get(opp.accountId);
              opp.accountId = winId;
              opp.territory2Id = sendTerritory;                                  
              objList.add(opp);
         }  
        return objList;      
    }
    
    // Get all the activities including task, events and standard activities
    private list<sObject> getAllActivites(){
        list<sObject> objList = new list<sObject>();
        for(BP_Activities__c temp :[SELECT BP_Account__c,BP_Merged_Account_Powercerv_Id__c FROM BP_Activities__c where BP_Account__c in :loseIds]){
            temp.BP_Merged_Account_Powercerv_Id__c = pwIdCombo.get(temp.BP_Account__c);
            temp.BP_Account__c = winId;
            objList.add(temp);
        }
        for(Task temp :[SELECT whatId, BP_Merged_Account_Powercerv_Id__c FROM Task where whatId in :loseIds]){
            temp.BP_Merged_Account_Powercerv_Id__c = pwIdCombo.get(temp.whatId);
            temp.whatId = winId;         
            objList.add(temp);
        }
        for(Event temp :[SELECT whatId, BP_Merged_Account_Powercerv_Id__c,BP_RelatedVisit__c FROM Event where whatId in :loseIds]){
            temp.BP_Merged_Account_Powercerv_Id__c = pwIdCombo.get(temp.whatId);
            temp.whatId = winId;           
            objList.add(temp);
        }
        return objList;
    }
    
    // get all the assets of secondary account
    private list<sObject> getAllAssets(){
        list<sObject> objAssetList = new list<sObject>();
        for(Asset ast :[SELECT id, AccountId FROM Asset Where accountID in :loseIds]){
            objAssetList.add(new Asset(id=ast.id, accountId=winId));
        }
        return objAssetList;
    }

    // get all the Contacts of secondary account
    private list<sObject> getAllContacts(){
        list<sObject> objContactList = new list<sObject>();
        for(Contact con :[SELECT id, AccountId, BP_PowerCerv_Contact_ID__c FROM Contact Where accountID in :loseIds]){     
            objContactList.add(new Contact(id=con.id, accountId=winId ));
        }
        return objContactList;
    }

    // get all the Cases of secondary account
    private list<sObject> getAllCases(){
        list<sObject> objCasetList = new list<sObject>();
        for(Case c :[SELECT id, AccountId FROM Case Where accountID in :loseIds]){
            objCasetList.add(new Case(id=c.id, accountId=winId  ));
        }
        return objCasetList;
    }
    
    // get all the Samplings of secondary account
    private list<sObject> getAllSamplings(){
        list<sObject> objSamplingList = new list<sObject>();
        for(BP_Sampling__c smpl :[SELECT id, BP_AccountDetail__c FROM BP_Sampling__c Where BP_AccountDetail__c in :loseIds]){
            objSamplingList.add(new BP_Sampling__c(id=smpl.id, BP_AccountDetail__c=winId  ));
        }
        return objSamplingList;
    }    

    // cloning all the Notes & Attachments of secondary account to primary account.
    private Void getAllFiles(){        
        list<ContentDocumentLink> insertLinks = new list<ContentDocumentLink>();
        list<ContentDocumentLink> deleteLinks = new list<ContentDocumentLink>();
        for (ContentDocumentLink file : [SELECT id, LinkedEntityId FROM ContentDocumentLink where  LinkedEntityId in :loseIds ]){
            ContentDocumentLink newclnk = file.clone();
            newclnk.linkedentityid = winId;
            insertLinks.add(newclnk);
            deleteLinks.add(file);            
        }              
        insert insertLinks; 
        Delete deleteLinks;
    }

    // cloning all the Account Quotas of secondary account to primary account. 
    private void getAllAccountQuotas(){
        list<BP_Quota__c> objQuotaList = new list<BP_Quota__c>();
        for(BP_Quota__c quota :[SELECT id, BP_Account__c,Period__c, Name FROM BP_Quota__c Where BP_Account__c in :loseIds]){            
            BP_Quota__c bpqota = quota.clone();
            bpqota.BP_Account__c=winId;
            objQuotaList.add(bpqota);
        }
        //insert objQuotaList; 
        List<Database.SaveResult> insertQuotaResults = new List<Database.SaveResult>();   
        insertQuotaResults = Database.insert(objQuotaList, false);
        if(insertQuotaResults!=Null && !insertQuotaResults.isEmpty()){
            checkUpdatedAccRecords(insertQuotaResults, objQuotaList);    
        }
    }
    
    // cloning all the Visits of secondary account to primary account. 
    private list<sObject> getAllVisits(){
        list<BP_Visit__c> objVisitList = new list<BP_Visit__c>();
        for(BP_Visit__c v :[SELECT id, BP_Account__c , BP_Status__c,  BP_TypeOfActivity__c, BP_Type_Of_Contact__c, BP_End__c, BP_Start__c FROM BP_Visit__c Where BP_Account__c in :loseIds]){                                    
           // objVisitList.add(new BP_Visit__c(id = v.id, BP_Account__c = winId ));
            v.BP_Account__c = winId;
			objVisitList.add(v);
        }     
        system.debug('objVisitList---'+objVisitList);
        return objVisitList;
    }

    // get all the child accounts of secondary account
    private list<sObject> getAllSecchildAccounts(){
        list<sObject> objChildAccList = new list<sObject>();
        for(Account acc :[SELECT id, ParentId FROM Account Where ParentId in :loseIds]){
            acc.ParentId = winId;
            objChildAccList.add(acc);
           // objChildAccList.add(new Account(id=acc.id, ParentId=winId  ));
        }
        return objChildAccList;
    }
    
    //Start US3908714 related changes by Hrishikesh
    //Moving Survey details of secondary account to primary account.
    private list<sObject> getAllSurveys(){
        list<BP_Sample_Survey__c> objSurveyList = new list<BP_Sample_Survey__c>();
        for(BP_Sample_Survey__c survey :[SELECT id,BP_Survey_Id__c, BP_Account__c FROM BP_Sample_Survey__c Where BP_Account__c in :loseIds]){                                    
            survey.BP_Account__c = winId;
			objSurveyList.add(survey);
        }     
        system.debug('objSurveyList---'+objSurveyList);
        return objSurveyList;
    }
    //End US3908714 related changes by Hrishikesh
            
    // Delete existing secondary account and related auto opporutnity
    public void deleteAccount(){
        try{
            DELETE [SELECT id from opportunity where accountId in :loseIds];  
            DELETE [SELECT id from account where Id in :loseIds];
        }catch(Exception e){//try catch added by Ayan            
            BP_OrderitemTriggerHelper.captureErrorLog('For BP_AccountMergerHelper.DeleteAccount',e.getMessage(),'Merge Delete primary account: '+ winId);
        }

    }
    
    // Check for all the DML rows
    public void checkRecords(List<Database.SaveResult> checkResults,List<sObject> objectListfordml ){
        Map<String,String> mapFailedSaveResult = new Map<String,String>();
        for(Integer i=0;i<checkResults.size();i++){
            if(!checkResults.get(i).isSuccess()){
                isErrorFlag = true;		//Added US 3250580
                Database.Error error = checkResults[i].getErrors().get(0);
                String failedDML = 'Record id is 11: '  + (String) objectListfordml[i].get('Id') + ' failed with errors  : ' +error.getMessage(); 
                //mapFailedSaveResult.put(checkResults[i].Id,failedDML);   //Commented US 3250580   
                mapFailedSaveResult.put(i+'',failedDML);            	   //Added US 3250580
            }   
        }           
        if(mapFailedSaveResult.keySet().size() > 0){
            //BP_OrderitemTriggerHelper.captureErrorLog('BP_AccountMergerHelper', String.valueof(mapFailedSaveResult),'Merge issue for Primary:: '+winId); //Commented US 3250580
            // Start US 3250580
            List<BP_OHC_Error_Log__c> ochList = new List<BP_OHC_Error_Log__c>();
            for(String faildId : mapFailedSaveResult.keySet()) {
              BP_OHC_Error_Log__c ochl =  BP_OrderitemTriggerHelper.captureErrorLogs('BP_AccountMergerHelper',
                                                  String.valueof(mapFailedSaveResult.get(faildId)),'Merge issue for Primary:: '+winId);   
											  
            ochList.add(ochl);
            }
            insert ochList;           // End US 3250580
            
            list<account> accL = new list<account>();
            for(string lId : loseIds){
                accL.add(new account(id=lId,BP_Merge_Error__c = true));
            }
            update accL;       
        }
    }
    //Primary Account Powerserv id will update with Secondary account PowerCervID if user is enbled Override the Customer Number flag during the merge.
    public void updateWiningAccount(Boolean updatePowercervIdFlag,string updatedpowercerv,MarketingAttrWrapper wrapAccDetails){        
        List<Database.SaveResult> updateAccResults = new List<Database.SaveResult>();   
        list<sObject> accobjList = new list<sObject>();            
        for(account a : [SELECT id, BP_PowerCerv_Account_Id__c,BP_Market__c,BP_ZoomClassification__c,BP_SonicareRecommendationLadder__c,
                         BP_ZoomRecommendationLadder__c,BP_Specialty__c,BP_Customer_Type__c,BP_Total_Ops__c,
                         BP_ProphylaxisDept__c,BP_Total_ProphylaxisRoom__c,BP_Hygienists__c,BP_Avg_patients_day__c,
                         BP_Toothbrush_Technology__c,BP_Recommender_Status__c,BP_Toothbrush_Sales__c,BP_TeethWhiteningPractice__c,
                         BP_ToothWhiteningSessions__c,BP_BleachingMaterialUsed__c,BP_In_Chair_Whitening_Status__c,
                         BP_Take_Home_Whitening_Status__c,BP_Zoom_LetterOfAgreement__c,BP_Zoom_finder__c,BP_ETPTrialsOffered__c,
                         BP_AirflossDemoModels__c,BP_Total_SonicareDemoModels__c,BP_TotalSonicareForKidsDemoModels__c,BP_PowerFlosserDemoModels__c,
                         BP_Number_Soni_models__c,BP_Take_home_materials__c,BP_Zoom_materials_demo__c,BP_Flyers__c,BP_Posters__c,
                         BP_ZoomCustomerLoyaltyProgram__c,BP_Sales_Group__c,BP_RecommenderStatusInterDental__c FROM Account where id =:winId ]){
            if (updatePowercervIdFlag){
            	a.BP_PowerCerv_Account_Id__c = updatedpowercerv;
            }
            /*Start Related to fix - US3128044 by Hrishikesh 25-04-2024 */                 
            if(a.BP_Market__c == 'DACH'){
                //override marketing attributes
                a.BP_ZoomClassification__c = wrapAccDetails.zoomClassification;
                a.BP_SonicareRecommendationLadder__c = wrapAccDetails.sonicareRecomLadder;
                a.BP_ZoomRecommendationLadder__c = wrapAccDetails.zoomRecomLadder;
                a.BP_Specialty__c = wrapAccDetails.speciality;
                a.BP_Customer_Type__c = wrapAccDetails.customerType;
                a.BP_Total_Ops__c = wrapAccDetails.totalOps;
                a.BP_ProphylaxisDept__c = wrapAccDetails.prophylaxisDept;
                a.BP_Total_ProphylaxisRoom__c = wrapAccDetails.totalProphylRoom;
                a.BP_Hygienists__c = wrapAccDetails.hygienists;
                a.BP_Avg_patients_day__c = wrapAccDetails.avgPatientPerDay;
                a.BP_Toothbrush_Technology__c = wrapAccDetails.toothbrushTech;
                a.BP_Recommender_Status__c = wrapAccDetails.recommenderStatus;
                a.BP_Toothbrush_Sales__c = wrapAccDetails.toothbrushSales;
                a.BP_TeethWhiteningPractice__c = wrapAccDetails.teethWhiteningPract;
                a.BP_ToothWhiteningSessions__c = wrapAccDetails.toothWhiteningSession;
                a.BP_BleachingMaterialUsed__c = wrapAccDetails.bleechingMaterial;
                a.BP_In_Chair_Whitening_Status__c = wrapAccDetails.inChairWhitening;
                a.BP_Take_Home_Whitening_Status__c = wrapAccDetails.takeHomeWhitening;
                a.BP_Zoom_LetterOfAgreement__c = wrapAccDetails.zoomLetterAggrement;
                a.BP_Zoom_finder__c = wrapAccDetails.zoomfinder;
                a.BP_ETPTrialsOffered__c = wrapAccDetails.etpTrialOffered;
                a.BP_AirflossDemoModels__c = wrapAccDetails.airflossdemo;
                a.BP_Total_SonicareDemoModels__c = wrapAccDetails.totalSonicareDemo;
                a.BP_TotalSonicareForKidsDemoModels__c = wrapAccDetails.totalSonicareKidsDemo;
				a.BP_PowerFlosserDemoModels__c = wrapAccDetails.powerFlosseDemo;
                a.BP_Number_Soni_models__c = wrapAccDetails.numberSoniModel;
                a.BP_Take_home_materials__c = wrapAccDetails.takeHomeMaterials;
                a.BP_Zoom_materials_demo__c = wrapAccDetails.zoomMaterialDemo;
				a.BP_Flyers__c = wrapAccDetails.flyers;
                a.BP_Posters__c = wrapAccDetails.posters;
                a.BP_ZoomCustomerLoyaltyProgram__c = wrapAccDetails.zoomCustomerLoyalty;
				a.BP_Sales_Group__c = wrapAccDetails.salesGroup;
                a.BP_RecommenderStatusInterDental__c = wrapAccDetails.recommStatusInterDental;
            } 
            /*End Related to fix - US3128044 by Hrishikesh 25-04-2024 */                 
            //a.BP_PowerCerv_Account_Id__c = updatedpowercerv;
            //changes related to WCMS fields START by Hrishikesh 19-08-2025

            //changes related to WCMS fields END
            accobjList.add(a);
        } 

        if(accobjList.size() > 0){
            updateAccResults = Database.UPDATE(accobjList, false);
        }

        if(updateAccResults!=Null && !updateAccResults.isEmpty()){
            checkUpdatedAccRecords(updateAccResults, accobjList);    
        }        
    }
    
    public void checkUpdatedAccRecords(List<Database.SaveResult> checkResults,List<sObject> objectListfordml ){
        Map<String,String> mapFailedSaveResult = new Map<String,String>();
        for(Integer i=0;i<checkResults.size();i++){
            if(!checkResults.get(i).isSuccess()){
                isErrorFlag = true;		//Added US 3250580
                Database.Error error = checkResults[i].getErrors().get(0);
                String failedDML = 'Record id is 12: '  + (String) objectListfordml[i].get('Id') + ' failed with errors  : ' +error.getMessage(); 
                //mapFailedSaveResult.put(checkResults[i].Id,failedDML);  //Commented US 3250580
                mapFailedSaveResult.put(i+'',failedDML);      //Added US 3250580          
            }   
        }
        if(mapFailedSaveResult.keySet().size() > 0){
            //BP_OrderitemTriggerHelper.captureErrorLog('BP_AccountMergerHelper', String.valueof(mapFailedSaveResult),'Merge issue for Primary:: '+winId);   //Commented US 3250580                   
        	//Start US 3250580
            List<BP_OHC_Error_Log__c> ochList = new List<BP_OHC_Error_Log__c>();
            for(String faildId : mapFailedSaveResult.keySet()) {
              BP_OHC_Error_Log__c ochl =  BP_OrderitemTriggerHelper.captureErrorLogs('BP_AccountMergerHelper',
                                                          String.valueof(mapFailedSaveResult.get(faildId)),'Merge issue for Primary:: '+winId);                      
            ochList.add(ochl);
            }
            insert ochList; //End US 3250580
        }           
    }
    
    /*Start Related to fix - US3128044 by Hrishikesh 25-04-2024 */ 
    //Wrapper to get marketing attributes details for an account.
    public class MarketingAttrWrapper{
        public String zoomClassification{get;set;}
        public String sonicareRecomLadder{get;set;}
        public String zoomRecomLadder{get;set;}
        public String speciality{get;set;}
        public String customerType{get;set;}
        public Integer totalOps{get;set;}
        public Boolean prophylaxisDept{get;set;}
        public Integer totalProphylRoom{get;set;}
        public Integer hygienists{get;set;}
        public Integer avgPatientPerDay{get;set;}
        public String toothbrushTech{get;set;}
        public String recommenderStatus{get;set;}
        public Boolean toothbrushSales{get;set;}
        public String teethWhiteningPract{get;set;}
        public String toothWhiteningSession{get;set;}
        public String bleechingMaterial{get;set;}
        public String inChairWhitening{get;set;}
        public String takeHomeWhitening{get;set;}
        public Boolean zoomLetterAggrement{get;set;}
        public Boolean zoomfinder{get;set;}
        public Boolean etpTrialOffered{get;set;}
        public Integer airflossdemo{get;set;}
		public Integer totalSonicareDemo{get;set;}
        public Integer totalSonicareKidsDemo{get;set;}
        public Integer powerFlosseDemo{get;set;}
		public Integer numberSoniModel{get;set;}
        public Integer takeHomeMaterials{get;set;}
        public Integer zoomMaterialDemo{get;set;}
        public String flyers{get;set;}
        public Boolean posters{get;set;}
        public String zoomCustomerLoyalty{get;set;}
        public String salesGroup{get;set;}
        public String recommStatusInterDental{get;set;}    
    }
    /*End Related to fix - US3128044 by Hrishikesh 25-04-2024 */ 
    
}