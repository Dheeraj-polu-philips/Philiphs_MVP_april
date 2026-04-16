/*
Last Modified Date: 14/07/22 - Piyush/Shivam -US2081202/2099637 : Added logic to update MAG code for the 1st Product and removed the deafult commercial release Date.
Last Modified Date: 14/10/22 - Piyush - US2267348 : Used the same logic on Request intake form to assign Products.
**@Last Modified By : Anshuman Pratap Singh ((US3361046) ST Issues Implementation)
Last Modified Date: 20/02/2025 - Shrivatsa (US3533061) SonarQube Issues.
*/

public without sharing class B2C_KM_SelectMasterProductController { 
    
    public Knowledge_Article__kav chosenArticle{get;set;}
    public final Knowledge_Article__kav chosenArticleDuplicate{get;set;}
    public B2C_KM_Request_Intake__c chosenIntake{get;set;}
    public final B2C_KM_Request_Intake__c chosenIntakeDuplicate{get;set;}
    Public string CTN{get;set;}
    Public string magName{get;set;}
    Public string magCode{get;set;}
    Public string agCode{get;set;}
    Public string ProdName{get;set;}
    public Date datename{get; set;}
    Public boolean isSearchResult{get;set;}
    Public string isFailure{get;set;}
    Public integer searchResultSize{get;set;}
    Public List<Knowledge_Article__kav >KnowlegeArticleList {get;set;}
    Public List<B2C_KM_Request_Intake__c> intakeForms{get;set;}
    Public List<string> existingCtnList = new List<String>();
    public List<B2C_KM_MasterProductWrapper> masterProductWrapperList{get;set;}
    public List<B2C_KM_MasterProductWrapper> manageProductWrapperList{get;set;}
    Public boolean isManaeProducts{get;set;}
    Public integer manageProductSize{get;set;}
    public Enum ConditionCheck{one,two,three,four}
    public String CTNSearch{get;set;}
    Public String knowledgekavQuerystring;
    Public String reqIntakeQuerystring;
    public  String KnowledgeId {get;set;}
    Public String getUItheme{get;set;}
    Public String kfid{get;set;}
    Public string firstCTN{get;set;}
    Public Boolean isIntake {get;set;}
    Public string showTitle{get;set;}
    public boolean batchStatusBool  {get; set;}
    public Boolean pollerBool {get;set;}
    public String batchStatus {get;set;}
    Id batchId;
    public string dateForm = 'yyyy-MM-dd';
    public string updateFailed = 'Update Failed "';
    public string updateFailedMessage = '" Please contact your System Administrator if the problem persists';
    public string articleGrpCode = ' AND Article_Group_Code__c=\'';
    public string mainArticleGrpCode = ' AND Main_Article_Group_Code__c=\'';
    public string crDate = 'AND CRDate__c >=';
    
/* Method Return Type: (Constructor) 
Method Description: Constructor of the VisualForcePage Controller which queries out id of the Knowledge Article */

    public B2C_KM_SelectMasterProductController() {
        batchStatusBool = false;
        pollerBool = false;
        //added by vishal to check theme
        getUItheme = UserInfo.getUiThemeDisplayed();
        System.debug('$$$$$'+getUItheme);
        KnowledgeId = apexpages.currentpage().getparameters().get('id');
        isIntake = boolean.valueOf(apexpages.currentpage().getparameters().get('intake'));
        System.debug('>>>> isIntake >> ' +isIntake);
        manageProductWrapperList = new List<B2C_KM_MasterProductWrapper>();
        if(!isIntake) {
            If(apexpages.currentpage().getparameters().get(Label.B2C_KM_ProdSearch_Id)!=null) {
                knowledgearticleversion  knowledeArticleVersionArticle=[select Id,Language,title,knowledgearticleID,Publishstatus  from knowledgearticleversion 
                                                                        where Id =:apexpages.currentpage().getparameters().get(Label.B2C_KM_ProdSearch_Id)];
                knowledgekavQuerystring =Label.B2C_KM_ProdSearch_KavQueryString;
                if(knowledeArticleVersionArticle.publishstatus=='Draft') {
                    knowledgekavQuerystring+=' PublishStatus='+'\''+'Draft'+'\''; 
                }
                if(knowledeArticleVersionArticle.knowledgearticleID !=null) {
                    knowledgekavQuerystring+=' AND  knowledgearticleID='+'\''+knowledeArticleVersionArticle.knowledgearticleID+'\''; 
                }
                
                System.debug('>>> knowledgekavQuerystring >> ' + knowledgekavQuerystring);
                KnowlegeArticleList= Database.query(knowledgekavQuerystring);
                System.debug('>>> KnowlegeArticleList >> ' + KnowlegeArticleList);
                if(KnowlegeArticleList!=null && !KnowlegeArticleList.Isempty() ) {
                    this.chosenArticle=KnowlegeArticleList[0];
                    chosenArticleDuplicate=chosenArticle;
                    showTitle = chosenArticle.Title;
                } 
                If(chosenArticle.All_CTN_Information__c!=null && chosenArticle.All_CTN_Information__c!='' && 
                   chosenArticle.All_CTN_Information__c.contains(',')){
                   existingCtnList=chosenArticle.All_CTN_Information__c.split(',');
                        for(integer loopVar=0;loopVar<existingCtnList.size();loopVar++) {
                            existingCtnList[loopVar]=existingCtnList[loopVar].trim();
                        }
                } else {
                        existingCtnList.add(chosenArticle.All_CTN_Information__c);  
                    }
                }
                system.debug('the values loaded innto the environment are'+chosenArticle.Assigned_Products_Count__c);
            }
         else {
            // Query for Intake record
            // reqIntakeQuerystring = 'SELECT Id, Assigned_Products_Count__c, Assigned_Products__c FROM B2C_KM_Request_Intake__c WHERE Id ='+'\''+KnowledgeId+'\''+'  LIMIT 1';
            // intakeForms = Database.query(reqIntakeQuerystring);
            intakeForms = [SELECT Id, Name, Assigned_Products_Count__c, B2C_KM_Controlled_Content_Ref_No__c, B2C_KM_Main_Article_Group_Name__c , Business_Unit_Code__c,
                           Business_Group_Code__c,Main_Article_Group_Code__c, Assigned_Products__c FROM B2C_KM_Request_Intake__c WHERE Id =: KnowledgeId LIMIT 1];
            if(intakeForms!=null && !intakeForms.Isempty() ) {
                this.chosenIntake=intakeForms[0];
                chosenIntakeDuplicate=chosenIntake;
                showTitle = chosenIntake.Name;
            } 
            If(chosenIntake.Assigned_Products__c!=null && chosenIntake.Assigned_Products__c!='') {
                if(chosenIntake.Assigned_Products__c.contains(',')) {
                    existingCtnList=chosenIntake.Assigned_Products__c.split(',');
                    for(integer loopVar=0;loopVar<existingCtnList.size();loopVar++) {
                        existingCtnList[loopVar]=existingCtnList[loopVar].trim();
                    }
                } else {
                    existingCtnList.add(chosenIntake.Assigned_Products__c);  
                }
            }
        }
    } 
    /*
Method Return Type: Void
Method Description: Creates a dynamic search Query String based on the values entered by the end user and queries for a list of Master Products
*/
    public Void searchMasterProducts() {
        System.debug('CTN'+CTN);
        System.debug('magName'+magName);
        System.debug('magCode'+magCode);
        System.debug('agCode'+agCode);
        System.debug('ProdName'+ProdName);
        System.debug('datename'+datename);
       
        If(((CTN!=null && CTN!='') || (magName!=null && magName!='') || (magCode!=null && magCode!='') ||
            ( agCode!=null && agCode!='') || ( ProdName!=null && ProdName!='') || 
            ( datename!=null ) )&&(!CTN.contains('\'') &&  !agCode.contains('\'') && 
             !magCode.contains('\'')&&!magName.contains('\'') && !ProdName.contains('\''))) {
            System.debug('@@@@');
            String masterProductQueryString=Label.B2C_KM_masterProductQueryString+' ';
            String masterProductQueryCountString=Label.B2C_KM_masterProductQueryCountString+' ';
            masterProductQueryString=getDynamicQueryString(masterProductQueryString,false); 
            System.debug('masterProductQueryString'+masterProductQueryString);
            masterProductQueryCountString=getDynamicQueryString(masterProductQueryCountString,true);
            System.debug('masterProductQueryCountString'+masterProductQueryCountString);
            searchResultSize= Database.countQuery(masterProductQueryCountString);
            List<Master_Product__c> masterProductList= Database.query(masterProductQueryString);
            List<UserRecordAccess> userAccessList = new List<UserRecordAccess>();
            if(masterProductList!=null && !masterProductList.IsEmpty()) {
                set<id> masterProductIDSet = new set<id>();
                for(Master_Product__c masterProdVar:masterProductList) {
                    masterProductIDSet.add(masterProdVar.id);                
                }
                System.debug('>>> masterProductIDSet Size >> ' + masterProductIDSet.Size());
                if(masterProductIDSet.size()>=200) {
                    set<id> masterProductID200Set = new set<id>();
                    for(id idLoopVar:masterProductIDSet) {  
                        if(masterProductID200Set.size()<200) {
                            masterProductID200Set.add(idLoopVar);
                            masterProductIDSet.remove(idLoopVar);
                        }                       
                    }
                    if(masterProductIDSet!=null) {
                        userAccessList=[SELECT RecordId,hasReadAccess FROM UserRecordAccess 
                                        WHERE UserId = :userinfo.getUserId() AND RecordId IN: masterProductIDSet Limit 200];
                    }
                    if(masterProductID200Set!=null) {  
                        List<UserRecordAccess> userAccess200List=[SELECT RecordId,hasReadAccess FROM UserRecordAccess 
                                                                  WHERE UserId = :userinfo.getUserId() AND RecordId IN: masterProductID200Set limit 200];
                        userAccessList.addAll(userAccess200List);
                    }
                }else {
                    userAccessList= [SELECT RecordId,hasReadAccess FROM UserRecordAccess WHERE UserId = :userinfo.getUserId() AND RecordId IN: masterProductIDSet limit 200];
                }
                Map<Id,Boolean> userAccessMap = new Map<Id,Boolean>();
                for(UserRecordAccess userAccessLoopVar: userAccessList) {
                    userAccessMap.put(userAccessLoopVar.RecordId,userAccessLoopVar.hasReadAccess);
                }
                masterProductWrapperList = new List<B2C_KM_MasterProductWrapper>();
                for(Master_Product__c masterProdVar:masterProductList) {
                    if(userAccessMap!=null && userAccessMap.get(masterProdVar.Id)!=null && userAccessMap.get(masterProdVar.Id)) {
                        isSearchResult=true;
                        masterProductWrapperList.add(new B2C_KM_MasterProductWrapper(masterProdVar)); 
                    }               
                }
                If(searchResultSize>300) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,Label.B2C_KM_largeSearchResultWarning));
                }
                if(masterProductWrapperList.IsEmpty()) {
                    isSearchResult=false;  
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, Label.B2C_KM_noSearchResult));                   
                }
                
            }Else {
                isSearchResult=false;  
                If(masterProductWrapperList!=null && !masterProductWrapperList.IsEmpty()) {
                    masterProductWrapperList.clear();
                } 
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, Label.B2C_KM_noSearchResult));
            }
        }else {
            if(CTN.contains('\'') || magName.contains('\'') ||  magCode.contains('\'') || agCode.contains('\'') || ProdName.contains('\'') ) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, Label.B2C_KM_apostropheWarning));
                If(masterProductWrapperList!=null && !masterProductWrapperList.IsEmpty()) {
                    masterProductWrapperList.clear();
                }
                isSearchResult=false;                 
            }else{
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, Label.B2C_KM_blankValidation));
                If(masterProductWrapperList!=null && !masterProductWrapperList.IsEmpty()) {
                    masterProductWrapperList.clear();
                }
                isSearchResult=false; 
            }       
        }  
        if(!isIntake){
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Searched');  
        }
        
    }
    /*
Method Return Type: String  
Method Description: Logic for constructing the Dynamic Query  
*/ 
    public string getDynamicQueryString (String masterProductQueryString,boolean countCheck) {
        
        ConditionCheck conditionChecks;
        IF(CTN!=null && CTN!='') {
            masterProductQueryString+='Name Like \''+String.escapeSingleQuotes(CTN)+'%\'';
            system.debug('CTN1');
            conditionChecks = ConditionCheck.three;
        }else if(ProdName!=null && ProdName!='') {
            masterProductQueryString+='Product_Name__c Like\'%'+String.escapeSingleQuotes(ProdName)+'%\'';
            conditionChecks = ConditionCheck.four;
        }else if(magName!=null && magName!='') {
            masterProductQueryString+='Main_Article_Group_Name__c Like \'%'+String.escapeSingleQuotes(magName)+'%\'';
            system.debug('magname');
            conditionChecks = ConditionCheck.two;
        }else if(magCode!=null && magCode!='') {
            masterProductQueryString+='Main_Article_Group_Code__c=\''+String.escapeSingleQuotes(magCode)+'\'';
            system.debug('magcode');
            conditionChecks = ConditionCheck.one;
        }else if(agCode!=null && agCode!='') {
            masterProductQueryString+='Article_Group_Code__c=\''+String.escapeSingleQuotes(agCode)+'\'';
            system.debug('agecode');
        }
        else if(datename!=null) {
            
            masterProductQueryString+='CRDate__c >='+DateTime.newInstance(datename.year(),datename.month(),datename.day()).format(dateForm);
        }
        
        If(conditionChecks==ConditionCheck.one) {
            if(agCode!=null && agCode!='') {
                masterProductQueryString+=+articleGrpCode+String.escapeSingleQuotes(agCode)+'\'';
            }
            if(datename!=null) {
                
                masterProductQueryString+=+crDate+DateTime.newInstance(datename.year(),datename.month(),datename.day()).format(dateForm);
            }
        }else If(conditionChecks==ConditionCheck.two) {
            if(agCode!=null && agCode!='') {
                masterProductQueryString+=+articleGrpCode+String.escapeSingleQuotes(agCode)+'\'';
            }
            if(magCode!=null && magCode!='') {
                masterProductQueryString+=+mainArticleGrpCode+String.escapeSingleQuotes(magCode)+'\'';
            }
            if(datename!=null) {
                
                masterProductQueryString+=+crDate+DateTime.newInstance(datename.year(),datename.month(),datename.day()).format(dateForm);
            }   
        }else if(conditionChecks==ConditionCheck.three) {
            if(agCode!=null && agCode!='') {
                masterProductQueryString+=+articleGrpCode+String.escapeSingleQuotes(agCode)+'\'';
            }
            if(magCode!=null && magCode!='') {
                masterProductQueryString+=+mainArticleGrpCode+String.escapeSingleQuotes(magCode)+'\'';
            }
            IF(magName!=null && magName!='') {
                masterProductQueryString+=' AND Main_Article_Group_Name__c Like \'%'+String.escapeSingleQuotes(magName)+'%\'';
            }
            if(ProdName!=null && ProdName!='') {
                masterProductQueryString+='AND Product_Name__c Like\'%'+String.escapeSingleQuotes(ProdName)+'%\'';
                
            }
            if(datename!=null) {
                
                masterProductQueryString+=+crDate+DateTime.newInstance(datename.year(),datename.month(),datename.day()).format(dateForm);
            }
            
            
        }
        
        else if(conditionChecks==ConditionCheck.four) {
            if(agCode!=null && agCode!='') {
                masterProductQueryString+=+articleGrpCode+String.escapeSingleQuotes(agCode)+'\'';
            }
            if(magCode!=null && magCode!='') {
                masterProductQueryString+=+mainArticleGrpCode+String.escapeSingleQuotes(magCode)+'\'';
            }
            IF(magName!=null && magName!='') {
                masterProductQueryString+=' AND Main_Article_Group_Name__c Like \'%'+String.escapeSingleQuotes(magName)+'%\'';
            }
            if(datename!=null) {
                
                masterProductQueryString+=+crDate+DateTime.newInstance(datename.year(),datename.month(),datename.day()).format(dateForm);
                
            }
        }    
        If(!countCheck) { 
            masterProductQueryString+=' and Name Not IN:existingCtnList  ORDER BY Name ASC Limit 300 ';
        }else {
            masterProductQueryString+=' and Name Not IN:existingCtnList';
        }
        System.Debug('****Why*****'+existingCtnList);
        System.debug('the query is '+masterProductQueryString);
        return masterProductQueryString;
    }
    /*
Method Return Type: Void    
Method Description: Logic for removing all CTN's associated with the article and updating counter's  
*/  
    public Void removeAllCtns() {
        if(!isIntake) {
            if(chosenArticle.All_CTN_Information__c!=null && chosenArticle.All_CTN_Information__c!='') {
                updateProductcounter(true,null);
                chosenArticle.All_CTN_Information__c='';
                chosenArticle.Assigned_Products_Count__c=0;
                chosenArticle.Business_Unit_Code__c = ''; 
                chosenArticle.Business_Group_Code__c = '';
                chosenArticle.Product_Descriptor_Code__c = '';
                chosenArticle.Main_Article_Group_Code__c = '';
                isFailure='false'; 
                try{
                    update chosenArticle;
                } catch(DmlException updatedFailedException) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,+updateFailed
                                                               +updatedFailedException.getDmlMessage(0)+
                                                               +updateFailedMessage));
                    isFailure='true';
                }
            }else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,
                                                           'There are no CTNs already assigned to this Article to be removed'));
                isFailure='true';               
            }
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Remove All');
        } else {
            if(chosenIntake.Assigned_Products__c != null && chosenIntake.Assigned_Products__c !='') {
                updateProductcounter(true,null);
                chosenIntake.Assigned_Products__c='';
                chosenIntake.Assigned_Products_Count__c=0;
                chosenIntake.Business_Unit_Code__c = ''; 
                chosenIntake.Business_Group_Code__c = '';
                chosenIntake.Main_Article_Group_Code__c = '';
                chosenIntake.B2C_KM_Main_Article_Group_Name__c = '';
                isFailure='false'; 
                try{
                    update chosenIntake;
                } catch(DmlException updatedFailedException) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,+updateFailed+updatedFailedException.getDmlMessage(0)+updateFailedMessage));
                    isFailure='true';
                }
            } else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'There are no CTNs already assigned to this Request to be removed'));
                isFailure='true';               
            }
        }
        
        
        
    }
    /*
Method Return Type: Void    
Method Description: Logic for  updating counter's  on Master Product
*/
    Public void updateProductcounter(boolean isRemove,map<id,Decimal>masterProductIdCounterMap) {
        list<master_product__c> masterProductList;
        if(isRemove) {            
            if(existingCtnList!=null && !existingCtnList.IsEmpty()) { 
                masterProductList=[select id,Assigned_Article_Count__c from master_product__c where Name=:existingCtnList]; 
            }
            if(masterProductList!=null && !masterProductList.isEmpty()) {
                for(master_product__c masterDecrementLoopvar:masterProductList) {
                    if(masterDecrementLoopvar.Assigned_Article_Count__c!=null) {
                        masterDecrementLoopvar.Assigned_Article_Count__c=masterDecrementLoopvar.Assigned_Article_Count__c-1; 
                    } else {                       
                        masterDecrementLoopvar.Assigned_Article_Count__c=0;
                    }
                }   
            }
            Database.update(masterProductList,false);
        }else {
            masterProductList= new list<master_product__c>(); 
            for(id mapLoopVarID:masterProductIdCounterMap.KeySet()) {
                master_product__c masterProductInstance= new master_product__c();
                masterProductInstance.id=mapLoopVarID;
                masterProductInstance.Assigned_Article_Count__c=masterProductIdCounterMap.get(mapLoopVarID);
                masterProductList.add(masterProductInstance);                
            }
             Database.update(masterProductList,false);
            
        }
    }  
    /*
Method Return Type: Void    
Method Description: Logic for  updating counter and CTNs on Master Article
*/
    public Void addSelectedProducts() {
        if(!isIntake) {
            List<Knowledge_Article__kav >actualCTNInfoList=Database.query(knowledgekavQuerystring);
            System.debug('I am back'+chosenArticle.All_CTN_Information__c+'asas'+actualCTNInfoList[0].All_CTN_Information__c);
            chosenArticle.All_CTN_Information__c=actualCTNInfoList[0].All_CTN_Information__c;
            System.debug('not again'+chosenArticle.All_CTN_Information__c);
            Savepoint savePoint = Database.setSavepoint();
            boolean isUpdateArticle=false;
            boolean isnotControlled=true;
            boolean isSelected=false;
            Map<id,decimal> masterProductIdCounterMap= new Map<id,decimal>();
            isFailure='false'; 
            //Logic to avoid grant group overwritting - Sujit Nirkhe  - 21/09/2020
            B2C_KM_AvoidGrantGroupOverwriting__mdt[] ggavoid= [SELECT MasterLabel, DeveloperName FROM B2C_KM_AvoidGrantGroupOverwriting__mdt];
            Set<String> grantgroupstoavoid = new Set<String>();
            for(B2C_KM_AvoidGrantGroupOverwriting__mdt rec: ggavoid){
                grantgroupstoavoid.add(rec.MasterLabel);
            }
            if(masterProductWrapperList!=null && !masterProductWrapperList.IsEmpty()) {
                for(B2C_KM_MasterProductWrapper loopVar:masterProductWrapperList) {
                    if(loopVar.isSelected && loopVar.masterProduct.name!=null && loopVar.masterProduct.name!='') {
                        System.debug('the value is'+loopVar.isSelected+loopVar.masterProduct.Name);
                        if(chosenArticle.All_CTN_Information__c=='' ||  chosenArticle.All_CTN_Information__c==Null) {
                            chosenArticle.All_CTN_Information__c=loopVar.masterProduct.name;
                            if(loopVar.masterProduct.Business_Unit_Code__c!=null && loopVar.masterProduct.Business_Unit_Code__c!='') {
                                chosenArticle.Business_Unit_Code__c = loopVar.masterProduct.Business_Unit_Code__c; 
                            }
                            if(loopVar.masterProduct.Business_Group_Code__c!=null && loopVar.masterProduct.Business_Group_Code__c!='') {
                                chosenArticle.Business_Group_Code__c = loopVar.masterProduct.Business_Group_Code__c;
                            }
                            if(loopVar.masterProduct.GrantGroup__c!=null && loopVar.masterProduct.GrantGroup__c!='' && 
                               !grantgroupstoavoid.contains(loopVar.masterProduct.GrantGroup__c.toUpperCase())){
                               chosenArticle.Grant_Group__c = loopVar.masterProduct.GrantGroup__c;
                            }
                            if(loopVar.masterProduct.Product_Division_Code__c!=null && loopVar.masterProduct.Product_Division_Code__c!='') {
                                chosenArticle.Product_Descriptor_Code__c = loopVar.masterProduct.Product_Division_Code__c ;
                                //@Anurag Singh--02/16/2016:commented out as wrong field was copied over should be product Divison instead of descriptor changes need to be made in the next sprint
                                //@Ashish Gajbhiye--03/24/2016: Copying Product Division Code field instead of Product Descriptor Code.
                            }
                            if(loopVar.masterProduct.Main_Article_Group_Code__c!=null && loopVar.masterProduct.Main_Article_Group_Code__c!='') {
                                chosenArticle.Main_Article_Group_Code__c = loopVar.masterProduct.Main_Article_Group_Code__c;
                            }
                            if(loopVar.masterProduct.Assigned_Article_Count__c!=null) {
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,loopVar.masterProduct.Assigned_Article_Count__c+1); 
                            } else {                       
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,1);
                            }
                            isUpdateArticle=true;
                        } else {
                            chosenArticle.All_CTN_Information__c+=', '+loopVar.masterProduct.name;
                            if(loopVar.masterProduct.Assigned_Article_Count__c!=null) {
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,loopVar.masterProduct.Assigned_Article_Count__c+1); 
                            } else {                       
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,1);
                            }
                            isUpdateArticle=true; 
                        }
                        system.debug('the values are'+chosenArticle.FirstPublishedDate);
                       
                        if(loopVar.masterProduct.IsMedicalDevice__c && chosenArticle.Controlled_Content_Ref_No__c!=null 
                           && chosenArticle.Controlled_Content_Ref_No__c!='') {
                            isUpdateArticle=true; 
                        }else if(loopVar.masterProduct.IsMedicalDevice__c && (chosenArticle.Controlled_Content_Ref_No__c==null ||
                                                                              chosenArticle.Controlled_Content_Ref_No__c=='')){
                            // 1608973 - Piyush Sharma - December 15, 2021 - Error message change
                            String error = 'You need to first add a Controlled Content Reference Number to the article ';
                            error += chosenArticle.ArticleNumber + ' as the Product ' + loopVar.masterProduct.Name + ' is medical.';
                            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,error));
                           
                            isUpdateArticle=false;
                            isnotControlled=false;
                            isFailure='true';
                            System.debug('the listvalues are'+isFailure);                          
                        }
                        isSelected=true;  
                    }
                }
                if(!isUpdateArticle){
                    Database.rollback(savePoint);
                }
            }
            System.debug(isUpdateArticle+'***'+isnotControlled);
            if(isUpdateArticle && isnotControlled) {
                if(masterProductIdCounterMap!=null) {
                    updateProductcounter(false,masterProductIdCounterMap);
                }
                if(chosenArticle.All_CTN_Information__c!='' &&  chosenArticle.All_CTN_Information__c!=Null) {             
                    If(chosenArticle.All_CTN_Information__c.contains(',')) {
                        List<string> ctnCountList=chosenArticle.All_CTN_Information__c.split(',');
                        chosenArticle.Assigned_Products_Count__c= ctnCountList.size();  
                        if(chosenArticle.All_CTN_Information__c.contains('N/A') && chosenArticle.Assigned_Products_Count__c!=0){
                            chosenArticle.Assigned_Products_Count__c= ctnCountList.size()-1;
                        }
                    }else { 
                        chosenArticle.Assigned_Products_Count__c=1;
                    }
                }   
                if(chosenArticle.All_CTN_Information__c.contains('N/A') && chosenArticle.Assigned_Products_Count__c!=0){ 
                    string cTNs = chosenArticle.All_CTN_Information__c;
                    String cTN = cTNs.replace('N/A,','');
                    chosenArticle.All_CTN_Information__c = cTN;
                }
                System.debug('Gettingcalled');
                 try {   
                    update chosenArticle;
                    updateTranslations();
                    
                } catch(DmlException updatedFailedException) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,+updateFailed+
                                                               updatedFailedException.getDmlMessage(0)+updateFailedMessage));
                    Database.rollback(savePoint);
                    isFailure='true';
                }
            } else {
                if(!isSelected) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,
                                            				   'No Values Selected Please select a value before you click the "Add Selection" button'));
                    isFailure='true';
                } 
            }
            
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Add Selected'); 
        } else {
            // intakeForms chosenIntake chosenIntakeDuplicate Assigned_Products__c
            chosenIntake.Assigned_Products__c=intakeForms[0].Assigned_Products__c;
            Savepoint savePoint = Database.setSavepoint();
            boolean isUpdateArticle=false;
            boolean isnotControlled=true;
            boolean isSelected=false;
            Map<id,decimal> masterProductIdCounterMap= new Map<id,decimal>();
            isFailure='false'; 
            
            Set<String> grantgroupstoavoid = new Set<String>();
            for(B2C_KM_AvoidGrantGroupOverwriting__mdt rec: B2C_KM_AvoidGrantGroupOverwriting__mdt.getAll().values()){
                grantgroupstoavoid.add(rec.MasterLabel);
            }
            if(masterProductWrapperList!=null && !masterProductWrapperList.IsEmpty()) {
                for(B2C_KM_MasterProductWrapper loopVar:masterProductWrapperList) {
                    if(loopVar.isSelected && loopVar.masterProduct.name!=null && loopVar.masterProduct.name!='') {
                        // System.debug('the value is'+loopVar.IsSelected+loopVar.masterProduct.Name);
                        if(chosenIntake.Assigned_Products__c=='' ||  chosenIntake.Assigned_Products__c==Null) {
                            chosenIntake.Assigned_Products__c=loopVar.masterProduct.name;
                            if(loopVar.masterProduct.Business_Unit_Code__c!=null && loopVar.masterProduct.Business_Unit_Code__c!='') {
                                chosenIntake.Business_Unit_Code__c = loopVar.masterProduct.Business_Unit_Code__c; 
                            }
                            if(loopVar.masterProduct.Business_Group_Code__c!=null && loopVar.masterProduct.Business_Group_Code__c!='') {
                                chosenIntake.Business_Group_Code__c = loopVar.masterProduct.Business_Group_Code__c;
                            }
                            if(loopVar.masterProduct.Main_Article_Group_Code__c!=null && loopVar.masterProduct.Main_Article_Group_Code__c!='') {
                                chosenIntake.Main_Article_Group_Code__c = loopVar.masterProduct.Main_Article_Group_Code__c;
                            }
                            if(loopVar.masterProduct.Assigned_Article_Count__c!=null) {
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,loopVar.masterProduct.Assigned_Article_Count__c+1); 
                            } else {                       
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,1);
                            }
                            isUpdateArticle=true;
                        } else {
                            chosenIntake.Assigned_Products__c+=', '+loopVar.masterProduct.name;
                            if(loopVar.masterProduct.Assigned_Article_Count__c!=null) {
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,loopVar.masterProduct.Assigned_Article_Count__c+1); 
                            } else {                       
                                masterProductIdCounterMap.put(loopVar.masterProduct.id,1);
                            }
                            isUpdateArticle=true; 
                        }
                        
                        if(loopVar.masterProduct.IsMedicalDevice__c && chosenIntake.B2C_KM_Controlled_Content_Ref_No__c !=null 
                           && chosenIntake.B2C_KM_Controlled_Content_Ref_No__c !='') {
                            isUpdateArticle=true; 
                        }else if(loopVar.masterProduct.IsMedicalDevice__c && (chosenIntake.B2C_KM_Controlled_Content_Ref_No__c ==null || 
                                                                              chosenIntake.B2C_KM_Controlled_Content_Ref_No__c =='')){
                            String error = 'You need to first add a Controlled Content Reference Number to the request ';
                            error +=  'as the Product ' + loopVar.masterProduct.Name + ' is medical.';
                            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,error));
                            isUpdateArticle=false;
                            isnotControlled=false;
                            isFailure='true';
                            System.debug('the listvalues are'+isFailure);                          
                        }
                        isSelected=true;  
                    }
                }
                if(!isUpdateArticle){
                    Database.rollback(savePoint);
                }
            }
            System.debug(isUpdateArticle+'***'+isnotControlled);
            if(isUpdateArticle && isnotControlled) {
                if(masterProductIdCounterMap!=null) {
                    updateProductcounter(false,masterProductIdCounterMap);
                }
                if(chosenIntake.Assigned_Products__c!='' &&  chosenIntake.Assigned_Products__c!=Null) {             
                    If(chosenIntake.Assigned_Products__c.contains(',')) {
                        List<string> ctnCountList=chosenIntake.Assigned_Products__c.split(',');
                        chosenIntake.Assigned_Products_Count__c = ctnCountList.size();  
                        if(chosenIntake.Assigned_Products__c.contains('N/A') && chosenIntake.Assigned_Products_Count__c!=0){
                            chosenIntake.Assigned_Products_Count__c = ctnCountList.size()-1;
                        }
                    }else { 
                        chosenIntake.Assigned_Products_Count__c=1;
                    }
                }   
                if(chosenIntake.Assigned_Products__c.contains('N/A') && chosenIntake.Assigned_Products_Count__c!=0){ 
                    string cTNs = chosenIntake.Assigned_Products__c;
                    String cTN = cTNs.replace('N/A,','');
                    chosenIntake.Assigned_Products__c = cTN;
                }
                try {   
                    // Logic to add MAG, BUC, BGC
                    if(chosenIntake.Assigned_Products__c != null && chosenIntake.Assigned_Products__c != '') {
                        firstCTN = (chosenIntake.Assigned_Products__c.split(',')[0]).trim();
                        List<Master_Product__c> masterProductCodeName = [SELECT Id, Business_Group_Code__c,Business_Group_Name__c,Business_Unit_Code__c,Business_Unit_Name__c,
                                                                         Main_Article_Group_Code__c,Main_Article_Group_Name__c,Name FROM Master_Product__c where Name =: firstCTN LIMIT 1]; 
                        if(!masterProductCodeName.isEmpty()) {
                            chosenIntake.Business_Unit_Code__c = masterProductCodeName[0].Business_Unit_Code__c; 
                            chosenIntake.Business_Group_Code__c = masterProductCodeName[0].Business_Group_Code__c;
                            chosenIntake.Business_Group_Name__c = masterProductCodeName[0].Business_Group_Name__c = '';
                            chosenIntake.Main_Article_Group_Code__c = masterProductCodeName[0].Main_Article_Group_Code__c;
                            chosenIntake.B2C_KM_Main_Article_Group_Name__c = masterProductCodeName[0].Main_Article_Group_Name__c;
                        }
                    } else {
                        chosenIntake.Business_Unit_Code__c = ''; 
                        chosenIntake.Business_Group_Code__c = '';
                        chosenIntake.Business_Group_Name__c = '';
                        chosenIntake.Main_Article_Group_Code__c = '';
                        chosenIntake.B2C_KM_Main_Article_Group_Name__c = '';
                    }
                    update chosenIntake;
                } catch(DmlException updatedFailedException) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,+updateFailed+updatedFailedException.getDmlMessage(0)+updateFailedMessage));
                    Database.rollback(savePoint);
                    isFailure='true';
                }
            } else {
                if(!isSelected) {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,
                                                               'No Values Selected Please select a value before you click the "Add Selection" button'));
                    isFailure='true';
                } 
            }
        }           
    }
    /*
Method Return Type: Void    
Method Description: Logic for  updating  translations both draft and Online
*/
    public Void updateTranslations() {
        System.debug('Here');
        List<Knowledge_Article__kav> translationOnlineList= new List<Knowledge_Article__kav>();
        translationOnlineList= [select id,article_Category__c,PublishStatus,language,knowledgearticleID,title,All_CTN_Information__c,FirstPublishedDate
                                from Knowledge_Article__kav where PublishStatus=:'Online' and knowledgearticleID=:chosenArticle.knowledgearticleID and ismasterlanguage=false];
        List<Knowledge_Article__kav> translationDraftList=  new List<Knowledge_Article__kav>();
        translationDraftList= [select id,article_Category__c,PublishStatus,language,knowledgearticleID,title,All_CTN_Information__c,FirstPublishedDate 
                               from Knowledge_Article__kav where PublishStatus=:'Draft' and knowledgearticleID=:chosenArticle.knowledgearticleID and ismasterlanguage=false];
        List< Knowledge_Article__kav> ctnUpdatedOnlineTranslationList = new List< Knowledge_Article__kav>();
        Set<string> languageset= new set<string>();
        System.debug('>>> translationOnlineList >> ' + translationOnlineList.Size());
        System.debug('>>> translationDraftList >> ' + translationDraftList.Size());
        for(Knowledge_Article__kav translationLoopvar:translationDraftList) {
            translationLoopvar.All_CTN_Information__c=chosenArticle.All_CTN_Information__c;
            translationLoopvar.Assigned_Products_Count__c = chosenArticle.Assigned_Products_Count__c;
            languageset.add(translationLoopvar.language);
        }
        //BUG 2563209:PROD: INC3487268 - Can not add CTNs to article:START
       
        Map<Id,String>  mapofIdAndLanguage = new Map<Id,String>();
        //BUG 2563209:PROD: INC3487268 - Can not add CTNs to article:END
        for(Knowledge_Article__kav translationLoopvar:translationOnlineList) {
            if(!languageset.contains(translationLoopvar.language)) {
                mapofIdAndLanguage.put(translationLoopvar.id,translationLoopvar.language);
            }
        }       
        if(translationDraftList!=null && !translationDraftList.isEmpty()) {
            try {
               Database.update(translationDraftList,false);  
            }catch(DmlException updatedFailedException) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please check your translations'));
            }                   
        }
        
        //BUG 2563209:PROD: INC3487268 - Can not add CTNs to article:START
        if(mapofIdAndLanguage.keySet().size()>15){
            isSearchResult = false;
            batchStatusBool = true;
            batchId = Database.executeBatch(new B2C_KM_TranslationsBatchClass(mapofIdAndLanguage,chosenArticle.All_CTN_Information__c,chosenArticle.Assigned_Products_Count__c),10);
            pollerBool = true;
            checkBatchStatus();
        }
		else{
            updateCTNInfoOnTransArticle(mapofIdAndLanguage,chosenArticle.All_CTN_Information__c,chosenArticle.Assigned_Products_Count__c);
			pollerBool = false;
		}//BUG 2563209:PROD: INC3487268 - Can not add CTNs to article:END
        
    }
    
    /*
Method Return Type: Void    
Method Description: Logic for  updating  Counters on Products for newly migrated articles
*/
    public Void updateProdCounterMigratedArticles() {
        if(!isIntake) {
            if(chosenArticle.Assigned_Products_Count__c==0 && existingCtnList!=null && !existingCtnList.isEmpty()) {
                Map<id,Decimal>masterProductIdCounterMap = new Map <id,Decimal>();
                List<Master_Product__C>masterProductList=[Select id,Name,Assigned_Article_Count__c from Master_Product__c where Name=:existingCtnList];
                if(masterProductList!=null && !masterProductList.IsEmpty()) {
                    for(master_product__c masterLoopVar:masterProductList) {
                        if(masterLoopVar.Assigned_Article_Count__c!=null) {
                            masterProductIdCounterMap.put(masterLoopVar.id,masterLoopVar.Assigned_Article_Count__c+1); 
                        } else {                       
                            masterProductIdCounterMap.put(masterLoopVar.id,1);
                        } 
                    }
                }
                if(masterProductIdCounterMap!=null && !masterProductIdCounterMap.IsEmpty()) {
                    updateProductcounter(false,masterProductIdCounterMap);
                    chosenArticle.Assigned_Products_Count__c=existingCtnList.size();
                    try {                   
                        update chosenArticle;
                    } catch(DmlException updatedFailedException) {
                        
                    }
                    PageReference pageRef = new PageReference(ApexPages.currentPage().getURL());
                    pageRef.setRedirect(true);
                    
                }
            }
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            //feature.CreateFeature(); 
            
            kfid=feature.CreateFeature('CTN Wizard','Started',KnowledgeId);
        }
        
    }
    /*
Method Description: Added functionality to remove selected CTNs from product and update the counter on article
*/
    public void manageMasterProducts(){
        isManaeProducts = true;
        isSearchResult = false;
        manageProductSize = 0;
        List<Master_Product__c> masterProductList= getAssignedProducts(false);
        manageProductWrapperList.clear();
        if(masterProductList == null){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'No related product found'));
            isManaeProducts = false;
            return;
        }
        for(Master_Product__c masterProdVar : masterProductList) {
            manageProductWrapperList.add(new B2C_KM_MasterProductWrapper(masterProdVar)); 
        }
        manageProductSize = manageProductWrapperList.size();
        If(manageProductSize >=300) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,Label.B2C_KM_largerelatedProdsWarning));
        }
    }
    public void searchAssignedMasterProducts(){
        List<Master_Product__c> masterProductList= getAssignedProducts(true);
        manageProductWrapperList.clear();
        if(masterProductList == null){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'No related product found'));
            isManaeProducts = false;
            return;
        }
        for(Master_Product__c masterProdVar : masterProductList) {
            manageProductWrapperList.add(new B2C_KM_MasterProductWrapper(masterProdVar)); 
        }
        manageProductSize = manageProductWrapperList.size();
        If(manageProductSize >=300) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,Label.B2C_KM_largerelatedProdsWarning));
        }
        if(!isIntake){
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Search Assigned'); 
        }
    }
    public List<Master_Product__c> getAssignedProducts(boolean isSearched){
        List<String> relatedProducts = new List<String>();
        if(!isIntake){
            if(chosenArticle.All_CTN_Information__c!=null && chosenArticle.All_CTN_Information__c !=''){
                relatedProducts = chosenArticle.All_CTN_Information__c.split(',');
            } else {
                return null;
            }
        } else {
            if(chosenIntake.Assigned_Products__c !=null && chosenIntake.Assigned_Products__c !=''){
                relatedProducts = chosenIntake.Assigned_Products__c.split(',');
            } else {
                return null;
            } 
        }
        
        if(relatedProducts.size()<=0)
            manageProductSize = 0;
        List<String> trimmedRelatedProducts = new List<String>();
        for(String s : relatedProducts  )
        {
            if(isSearched == false)
                trimmedRelatedProducts.add(s.trim());
            // Modified for addition of multiple filters
            else
            {
                if(s.trim().startsWith(CTN))
                    trimmedRelatedProducts.add(s.trim());
                
            }
            
        }
        String filterCriteria = '';
        if(isSearched == true)
        {
            if(CTN!=null && CTN!='') { 
                filterCriteria+='Name IN : trimmedRelatedProducts';
            }
            else{
                for(String s : relatedProducts  )
                {
                    trimmedRelatedProducts.add(s.trim());
                }
                filterCriteria+='Name IN : trimmedRelatedProducts';
            }
            if(agCode!=null && agCode!='') {
                if(filterCriteria.length()>0)
                    filterCriteria+=' AND ';
                filterCriteria+=' Article_Group_Code__c=\''+String.escapeSingleQuotes(agCode)+'\'';
            }
            if(magCode!=null && magCode!='') {
                if(filterCriteria.length()>0)
                    filterCriteria+=' AND ';
                filterCriteria+=' Main_Article_Group_Code__c=\''+String.escapeSingleQuotes(magCode)+'\'';
            }
            if(magName!=null && magName!='') {
                if(filterCriteria.length()>0)
                    filterCriteria+=' AND ';
                filterCriteria+=' Main_Article_Group_Name__c Like \'%'+String.escapeSingleQuotes(magName)+'%\'';
            }
            if(ProdName!=null && ProdName!='') {
                if(filterCriteria.length()>0)
                    filterCriteria+=' AND ';
                filterCriteria+=' Product_Name__c Like\'%'+String.escapeSingleQuotes(ProdName)+'%\'';
            }
            if(datename!=null) {
                if(filterCriteria.length()>0)
                    filterCriteria+=' AND ';
                filterCriteria+=' CRDate__c >='+DateTime.newInstance(datename.year(),datename.month(),datename.day()).format(dateForm);
            }
        }
        String selectedMasterProductQueryString=Label.B2C_KM_masterProductQueryString+' ';
        if(isSearched == false){
            selectedMasterProductQueryString += 'Name IN : trimmedRelatedProducts ORDER BY Name LIMIT 300';
        }
        else{
            if(filterCriteria.length()>0){
                selectedMasterProductQueryString += filterCriteria;
                selectedMasterProductQueryString +=' ORDER BY Name LIMIT 300';
            }
            else{
                selectedMasterProductQueryString += 'Name IN : trimmedRelatedProducts ORDER BY Name LIMIT 300';
            }
        }
        System.debug('the query is '+selectedMasterProductQueryString);
        List<Master_Product__c> masterProductList= Database.query(selectedMasterProductQueryString);
        return masterProductList;
        
    }
    
    public void removeSelectedCtns() {
        Set<String> prodList = new Set<String>();
        List<String> currentProds = new List<String>();
        System.debug('>>> manageProductWrapperList >> ' + manageProductWrapperList);
        for (B2C_KM_MasterProductWrapper mastWrap : manageProductWrapperList){
            if(mastWrap.isSelected == true)
                prodList.add(mastWrap.masterProduct.Name);
        }
        if(prodList.size()==0)
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Select atleast one product'));
        else{
            if(!isIntake) {
                //Knowledge_Article__kav  currentArticle = [SELECT Assigned_Products_Count__c,All_CTN_Information__c,Title FROM Knowledge_Article__kav WHERE Id =:apexpages.currentpage().getparameters().get(Label.B2C_KM_ProdSearch_Id)];
                String[] relatedProducts = chosenArticle.All_CTN_Information__c.split(',');
                List<String> trimmedRelatedProducts = new List<String>();
                for(String s : relatedProducts  )
                {
                    trimmedRelatedProducts.add(s.trim());
                }
                chosenArticle.All_CTN_Information__c = '';
                chosenArticle.Assigned_Products_Count__c =0;
                existingCtnList.clear();
                for(String actProd : trimmedRelatedProducts)
                {
                    if(!prodList.contains(actProd)){
                        chosenArticle.Assigned_Products_Count__c++;
                        if(chosenArticle.All_CTN_Information__c != null && chosenArticle.All_CTN_Information__c != '')
                            chosenArticle.All_CTN_Information__c += ', ' + actProd;
                        else
                            chosenArticle.All_CTN_Information__c = actProd;
                        currentProds.add(actProd);
                    }
                    else{
                        existingCtnList.add(actProd);
                    }
                }
                
                if(chosenArticle.All_CTN_Information__c != null && chosenArticle.All_CTN_Information__c != '' ) {
                    firstCTN = chosenArticle.All_CTN_Information__c.split(',')[0];
                    List<Master_Product__c> masterProductCodeName = [SELECT Id, Business_Group_Code__c,Business_Group_Name__c,Business_Unit_Code__c,
                                                                     Business_Unit_Name__c,Main_Article_Group_Code__c,Main_Article_Group_Name__c,Name
                                                                     FROM Master_Product__c where Name =: firstCTN LIMIT 1]; 
                    if(!masterProductCodeName.isEmpty()) {
                        chosenArticle.Business_Unit_Code__c = masterProductCodeName[0].Business_Unit_Code__c; 
                        chosenArticle.Business_Group_Code__c = masterProductCodeName[0].Business_Group_Code__c;
                        chosenArticle.Main_Article_Group_Code__c = masterProductCodeName[0].Main_Article_Group_Code__c;
                    }
                } else {
                    chosenArticle.Business_Unit_Code__c = ''; 
                    chosenArticle.Business_Group_Code__c = '';
                    chosenArticle.Product_Descriptor_Code__c = '';
                    chosenArticle.Main_Article_Group_Code__c = '';
                }
                
                
                update chosenArticle;
                updateProductcounter(true,null);  
                existingCtnList.clear();
                existingCtnList.addAll(currentProds);
                updateTranslations();
                manageMasterProducts();
                
                B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
                feature.UpdateFeature(kfid,'Remove Selected');
            } else {
                // Remove selected CTN from Intake
                
                String[] relatedProducts = chosenIntake.Assigned_Products__c.split(',');
                List<String> trimmedRelatedProducts = new List<String>();
                for(String s : relatedProducts  )
                {
                    trimmedRelatedProducts.add(s.trim());
                }
                chosenIntake.Assigned_Products__c = '';
                chosenIntake.Assigned_Products_Count__c =0;
                existingCtnList.clear();
                for(String actProd : trimmedRelatedProducts)
                {
                    if(!prodList.contains(actProd)){
                        chosenIntake.Assigned_Products_Count__c++;
                        if(chosenIntake.Assigned_Products__c != null && chosenIntake.Assigned_Products__c != '')
                            chosenIntake.Assigned_Products__c += ', ' + actProd;
                        else
                            chosenIntake.Assigned_Products__c = actProd;
                        currentProds.add(actProd);
                    }
                    else{
                        existingCtnList.add(actProd);
                    }
                }
                
                if(chosenIntake.Assigned_Products__c != null && chosenIntake.Assigned_Products__c != '' ) {
                    firstCTN = chosenIntake.Assigned_Products__c.split(',')[0];
                    List<Master_Product__c> masterProductCodeName = [SELECT Id, Business_Group_Code__c,Business_Group_Name__c,Business_Unit_Code__c,
                                                                     Business_Unit_Name__c,Main_Article_Group_Code__c,Main_Article_Group_Name__c,Name
                                                                     FROM Master_Product__c where Name =: firstCTN LIMIT 1]; 
                    if(!masterProductCodeName.isEmpty()) {
                        chosenIntake.Business_Unit_Code__c = masterProductCodeName[0].Business_Unit_Code__c; 
                        chosenIntake.Business_Group_Code__c = masterProductCodeName[0].Business_Group_Code__c;
                        chosenIntake.Main_Article_Group_Code__c = masterProductCodeName[0].Main_Article_Group_Code__c;
                        chosenIntake.B2C_KM_Main_Article_Group_Name__c = masterProductCodeName[0].Main_Article_Group_Name__c;
                    }
                } else {
                    chosenIntake.Business_Unit_Code__c = ''; 
                    chosenIntake.Business_Group_Code__c = '';
                    chosenIntake.Main_Article_Group_Code__c = '';
                    chosenIntake.B2C_KM_Main_Article_Group_Name__c = '';
                }
                
                
                update chosenIntake;
                updateProductcounter(true,null);  
                existingCtnList.clear();
                existingCtnList.addAll(currentProds);
                manageMasterProducts();
            }
            
            
        }
        
    }
    public void toggleMode() {
        isManaeProducts = false;
        CTN = '';
        manageProductWrapperList.clear();
        if(!isIntake){
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Add Products');
        }
    }
    
    /*
Method Return Type: Void    
Method Description: Logic for value to NA all CTN's associated with the article and updating counter's  
*/  
    public Void setValueNA() {
        if(!isIntake){
            chosenArticle.All_CTN_Information__c='N/A';
            chosenArticle.Assigned_Products_Count__c=0;
            isFailure='false'; 
            updateTranslations();
            try{
                update chosenArticle;
            } catch(DmlException updatedFailedException) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,
                                                           +updateFailed+updatedFailedException.getDmlMessage(0)+updateFailedMessage));
                isFailure='true';
            }
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'N/A');
        } else {
            chosenIntake.Assigned_Products__c='N/A';
            chosenIntake.Assigned_Products_Count__c=0;
            isFailure='false'; 
            try{
                update chosenIntake;
            } catch(DmlException updatedFailedException) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,
                                                           +updateFailed+updatedFailedException.getDmlMessage(0)+updateFailedMessage));
                isFailure='true';
            }
        }
    }
    
    public void close()
    {
        if(!isIntake){
            B2C_KM_FeatureTrackingHandler feature = new B2C_KM_FeatureTrackingHandler();
            feature.UpdateFeature(kfid,'Closed');
        }
    }
    public void checkBatchStatus() {
        batchStatusBool = true;
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id =: batchId];
        batchStatus = job.Status;
        if(batchStatus == 'Completed') {            
            pollerBool = false;
			isfailure = 'false';
			batchStatusBool = false;
            //isTriggerExecuted = true;
        } else {
            pollerBool = true;
			isfailure = 'true';
        }
    }
    
    //KM BUG-2563209 :START: Can not add CTN's to the article
    public void updateCTNInfoOnTransArticle(Map<Id,String> mapIdAndlang,String chosenArtCTNInfo, Decimal chosenassignPrdCnt){
        List<ID> kaList = new List<ID>();
        kaList.addAll(mapIdAndlang.keySet());
        
        List<Knowledge_Article__kav> knowList=[Select Id,knowledgearticleID,Owner__r.email,Title From Knowledge_Article__kav where ID IN : kaList];
        
        List< Knowledge_Article__kav> ctnUpdatedOnlineTranslationList = new List< Knowledge_Article__kav>();
        
        for(Knowledge_Article__kav knVal : knowList){
            Knowledge_Article__kav newversion = new Knowledge_Article__kav() ; 
            B2C_CheckRecursive.StopTrigger = FALSE;
            newversion.id = KbManagement.PublishingService.editPublishedTranslation(knVal.knowledgearticleID,mapIdAndlang.get(knVal.id),false);
            newversion.All_CTN_Information__c = chosenArtCTNInfo;
            newversion.Assigned_Products_Count__c = chosenassignPrdCnt;
            ctnUpdatedOnlineTranslationList.add(newversion);
        }
        //update newversion;
       if(ctnUpdatedOnlineTranslationList!=null && !ctnUpdatedOnlineTranslationList.isEmpty()) {
             try {
                 Database.update(ctnUpdatedOnlineTranslationList,false);  
            }catch(DmlException updatedFailedException) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'Please check your translations'));
            }                   
            for(Knowledge_Article__kav publishTranlatedArticleLoopVar: ctnUpdatedOnlineTranslationList) {
                KbManagement.PublishingService.completeTranslation(publishTranlatedArticleLoopVar.id); 
            }
        } 
        
        
    }//BUG-2563209 :END: Can not add CTN's to the article
    
}