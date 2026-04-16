/**************************************************************************
    Author : Sameer Rath
    Project: Oral Health care
    Sprint: SP_2040, 7:30:1 OHC
    Description: Account Segmentation based on the revenue filteration set up by business owners. 
********************************************************************************************/
public with sharing class BP_SegmentationAnalysis {
   
    SET<Id> accIdList; //input Account ids
    MAP<string,LIST<sObject>> filterLogics; // get all the filter logics based on market 
    MAP<id,MAP<string,decimal>> accountData; // related Account information  
    LIST<string> fieldSet;
    MAP<string,string> queryForAC = new MAP<string,string>();
    LIST<string> classifiedACC;
    LIST<Account> updateAcc;
    Boolean isSuccess;
    
    /*Constructor initialisation*/
    public BP_SegmentationAnalysis(string market){
        filterLogics = new MAP<string,LIST<sObject>>();
        fieldSet = new LIST<string>();
        getAllFileterValues(market); 
    } 
    
    /*First method to get the accounts and related market for segementation*/
    public boolean calculateAccountSegemenation(LIST<Account> accList, string market){
        try{
            accIdList = new SET<id>();
            isSuccess = true;
            accountData = new MAP<id,MAP<string,decimal>>();
            updateAcc = new LIST<Account>();
            classifiedACC = new LIST<string>();
            for(Account acc :accList){
                accIdList.add(acc.id);
            }
            dataSetup(market);
            evaluateSegmentation();
            if(updateAcc.size() > 0){
               database.update(updateAcc);
            }
        }
        catch(exception ex){
            string message = 'Error on SegmentationAnalysis, Line no :'+ex.getLineNumber()+' Error Message:'+ex.getMessage()+' Input Account IDs: '+ JSON.serialize(accIdList);
            isSuccess = false;
            BP_OrderitemTriggerHelper.captureErrorLog('BP_SegmentationAnalysis',message,'Segmentation');
        }
        return isSuccess;
    }
    
    // get all segmentation filter of specific Market
    public void getAllFileterValues(string market){
        MAP<String, Schema.SObjectField> schemaFieldMap = BP_Segmentation__c.sObjectType.getDescribe().fields.getMap();
        for(String field : schemaFieldMap.keySet()){
            if(field.startswith('bp_')){
                fieldSet.add(field);
            }
        }
        LIST<BP_Segmentation__c> filterList = database.query('SELECT id,'+string.join(fieldSet,',') +' FROM BP_Segmentation__c where bp_market__c = :market order by bp_execution_order__c ASC');
        for(BP_Segmentation__c bps :filterList){
            if(filterLogics.keyset().contains(bps.bp_type__c)){
                filterLogics.get(bps.bp_type__c).add(bps);
            }
            else{
                filterLogics.put(bps.bp_type__c,new LIST<sObject>{bps});
            }
        }
    }
    
    // Prepare data set for the input accounts 
    public void dataSetup(string market){
        LIST<BP_Segmentation_Query_Setup__mdt> setupQuerys = [SELECT BP_Query__c, BP_IsColumn__c, BP_Order__c, DeveloperName 
                                                              FROM BP_Segmentation_Query_Setup__mdt 
                                                              WHERE bp_market__c = :market ORDER BY BP_Order__c ASC];
        MAP<string,string> queryForOL = new MAP<string,string>();
        for(BP_Segmentation_Query_Setup__mdt temp :setupQuerys){
            if(temp.BP_IsColumn__c){ /*If required specify columns that are required for specific market to increase performance*/
                queryForOL.put(temp.DeveloperName,temp.BP_Query__c);
            }   
            else if(filterLogics.containsKey(temp.DeveloperName)){
                classifiedACC.add(temp.DeveloperName);
                queryForAC.put(temp.DeveloperName,temp.BP_Query__c);
            }
        }       
        for(string key: queryForOL.keySet()){
            string query = 'SELECT sum(BP_Net_Ext__c) sumAmount,order.accountID accId FROM orderitem WHERE order.accountId in :accIdList AND ';
                query+=queryForOL.get(key)+' group by order.accountId limit 200'; // sonar fix 
            LIST<AggregateResult> aggregateResultList = database.query(query);
            setupDataSet(aggregateResultList,key);  
        }
        findoutGrowth();
    }
    
    // Calculate growth 
    public void findoutGrowth(){
        for(id temp :accountData.keyset()){
            if(accountData.get(temp).get('bp_py') == 0){
                accountData.get(temp).put('bp_growth',100); // need to discuss
            }
            else{
                accountData.get(temp).put('bp_growth',(accountData.get(temp).get('bp_cy')/accountData.get(temp).get('bp_py'))*100);
            }   
        }
    }
    
    // Put data in MAP<id,MAP<string,decimal>> structure
    public void setupDataSet(LIST<AggregateResult> aggregateResultList, string flag){
        SET<id> tempIDs = new SET<id>();
        tempIDs = accIdList.clone();
        for(aggregateResult aggr:aggregateResultList){
            id keyAcc = (id)aggr.get('accId');
            tempIDs.remove(keyAcc);
            if(accountData.containsKey(keyAcc)){
                accountData.get(keyAcc).put(flag,(decimal)aggr.get('sumAmount'));
            }
            else{
                MAP<string,decimal> row = new MAP<string,decimal>();
                row.put(flag,(decimal)aggr.get('sumAmount'));
                accountData.put(keyAcc,row);
            }
        }
        if(tempIDs.size() > 0){
            for(id temp : tempIDs){
                if(accountData.containsKey(temp)){
                    accountData.get(temp).put(flag,0);
                }
                else{
                    MAP<string,decimal> row = new MAP<string,decimal>();
                    row.put(flag,0);
                    accountData.put(temp,row);
                }   
            }
        }
    }
    
    // Calculate the remain ID set
    public  SET<id> remainingAccIds(SET<id> primary, SET<id> secondary){
        for(id temp : secondary){
            primary.remove(temp);
        }
        return primary;
    }
    
    // Calculate the segmentation
    public void evaluateSegmentation(){
        SET<id> clonedAccID = accIdList.clone();
        for(string tempType :classifiedACC){
            SET<id> selectedIDs = classifyAccounts(tempType, clonedAccID);
            clonedAccID = remainingAccIds(clonedAccID,selectedIDs);
        }
        if(clonedAccID.size() > 0){
            AccountSegementaion(clonedAccID,'Others');
        }
    }
    
    // Classify accounts based on their types 
    public SET<id> classifyAccounts(string type, SET<id> tempAccs){
        SET<id> accIds = new SET<id>();
        if(tempAccs.size() > 0){
            string query = 'SELECT Id From Account WHERE BP_is_OHC_Account__c = true AND id in :tempAccs AND ';
            query = query + queryForAC.get(type) +' LIMIT 200';
            system.debug('query== '+query);
            MAP<id,sObject> queryList = new MAP<id,sObject>(database.query(query));
            if(queryList.keyset().size() > 0){
                accIds.addAll(queryList.keyset());
                AccountSegementaion(accIds,type);
            }
        }
        return accIds;
    }
   
    // Segmentation of Accounts with specific type
    public void accountSegementaion(SET<id> accIdList, string type){
        SET<string> fList = analyseKeys(filterLogics.get(type));
        for(id acc: accIdList){
            try{
                updateAcc.add(new Account(id=acc, BP_Segmentation__c =  
                checkForSegmentation(accountData.get(acc), filterLogics.get(type), fList)
                ));     
            }
            catch(exception ex){
                string message = 'Method: accountSegementaion, Line no :'+ex.getLineNumber()+' Error Message:';
                message+=ex.getMessage()+' Input Account Info: '+ JSON.serialize(accountData.get(acc)) + ' ::Segementation Type: '+type; //sonar fix
                isSuccess = false;
                BP_OrderitemTriggerHelper.captureErrorLog('BP_SegmentationAnalysis',message,'Segmentation');
            }
        }
    }
    
    // Utility to find the filter columns
    public SET<string> analyseKeys(LIST<sObject> filterRows){
        SET<string> tempAPIList = new SET<string>();
        SET<string> tempFields = new SET<string>();
        tempFields.addAll(fieldSet);
        for(sObject so : filterRows){
            for(string ss : tempFields){
                if((ss.indexOf('low') != -1 || ss.indexOf('high') != -1) && string.valueOf(so.get(ss)) != null){
                    tempFields.remove(ss);
                    tempAPIList.add(ss);
                }
            }
        }
        return tempAPIList;
    }
   
    // Return back the segmentation 
    public static string checkForSegmentation(MAP<string,decimal> accCombo, LIST<sObject> filterList, SET<string> fList){
        for(sObject filter :filterList){
            if(verifyAccout(accCombo, filter, fList)){
                return (string)filter.get('BP_Tier__c') ;
            }
        }
        return '';      
    }
    
    // Verify the account with the filters criteria
    public static boolean verifyAccout(MAP<string,decimal> accCombo, sObject criteria, SET<string> fList){
        boolean flag = true;
        for(string tempF :fList){
            try{
                if(criteria.get(tempF) != null){
                    string key = tempF.replace('_low__c', '').replace('_high__c', '');
                    if((tempF.tolowerCase().indexOf('low__c') != -1 && (decimal)criteria.get(tempF) > (decimal)accCombo.get(key)) || 
                    (tempF.tolowerCase().indexOf('high__c') != -1 && (decimal)criteria.get(tempF) < (decimal)accCombo.get(key))){
                    flag = false;
                    break;
                }
                /*else if(tempF.tolowerCase().indexOf('high__c') != -1 && (decimal)criteria.get(tempF) < (decimal)accCombo.get(key)){
                  // for high index
                    flag = false;
                    break;
                }*/ //As apart of sonar fix ,commented this else if part and added above
                }   
            }
            catch(exception ex){
                //continue      
            }
        }
        return flag;
    }
}