/*User Stories: US252095
* Author: Shwetha
* Description: Used to fetch data from News & announcemnt object and pass it to the lightning component
* Last Modified: 06/12/2019 -  Rahul Gupta - US191703 - Embed YouTube videos in articles
* Last Modified: 30/06/2025 - Nithin Vemula -> Added logic to show custom data category country values in preview
*/
public without sharing class B2B2C_ServiceClass {       
    /*Author: shwetha
Userstory Number: US252095, US261093
Description: Method to fetch Records from B2B2C_News_Announcement__c object and display it on Community home page using a lightning component
*/
    @AuraEnabled
    Public static List<B2B2C_News_Announcement__c> fetchNews(){
        integer maxRecords = integer.valueOf(System.Label.B2B2C_MaxNumberOfRecords); 
        List<B2B2C_News_Announcement__c> NewsList = [select id, name, Body__c,Video_Link__c,Youtube_Link__c from B2B2C_News_Announcement__c where active__c=:true Order BY LastModifiedDate DESC LIMIT: maxRecords];       
        return NewsList;
    }
    @AuraEnabled
    Public static Locale__c getlocalerecord(){
        Locale__c locRecord = new Locale__c();
        
        locRecord=[SELECT About_Philips_Link__c,Contact_Link__c,Cookie_policy_Link__c,
                   Investor_Relations_Link__c,Terms_of_use_Link__c,Linkedin_Link__c,Facebook_Link__c,Pinterest_Link__c,
                   Twitter_Link__c,Youtube_Link__c,Instagram_Link__c,Google_Link__c,Cookie_Enabled__c,Privacy_Notice_Link__c 
                   FROM Locale__c WHERE Name= 'en_US'  LIMIT 1];
        return locRecord;
        
    }
    @AuraEnabled
    public static getArticleWrapper getArticles(id artId) {     
        List<Knowledge_Article__DataCategorySelection> dataCategoryList = new List<Knowledge_Article__DataCategorySelection>();
        List<getArticleWrapper> articleWrapper = new List<getArticleWrapper>();
        string countries;
        String grantGrp;
    String profname;
        
        User userprof = [Select Id,Country,profile.name,Name from User where Id=:Userinfo.getUserId()];
        profname = userprof.profile.name;
        //Added new image fields to SOQL - Sujit Nirkhe - 15/09/2020
        List<Knowledge_Article__kav> articles =[select B2C_Data_Categories__c,Image1_1__c,Image1_2__c,Image1_3__c,Image1_4__c,Image1_5__c,Image2_1__c,Image2_2__c,Image2_3__c,Image2_4__c,
                                Image2_5__c,Image3_1__c,Image3_2__c,Image3_3__c,Image3_4__c,Image3_5__c,Main_Image1__c,Main_Image2__c,Main_Image3__c,Main_Image4__c,Main_Image5__c,
                                Internal_Comments__c,Internal_Comments_Rich__c,IsVisibleInPkb,Main_Article_Group_Code__c,Grant_Group__c,Article_category__c,Issue_Type__c,Business_Group_Code__c,
                                Business_Unit_Code__c,VersionNumber,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage, MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,
                                ownerid,YouTube_Video_Main__c,title1__c,body1__c,BodyRich1__c,Scene7_Image1__c,Attachment1__c,Image1__c,Video1__c,YouTube_Video1__c,title2__c,body2__c,BodyRich2__c,
                                Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,YouTube_Video2__c,title3__c,body3__c,BodyRich3__c,Scene7_Image3__c,Attachment3__c,Image3__c,Video3__c,
                                YouTube_Video3__c,title4__c,body4__c,BodyRich4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,YouTube_Video4__c,title5__c,body5__c,BodyRich5__c,
                                Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,YouTube_Video5__c,title6__c,body6__c,BodyRich6__c,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,
                                body7__c,BodyRich7__c,Scene7_Image7__c,Attachment7__c,Image7__c,Video7__c,title8__c,body8__c,BodyRich8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,
                                title9__c,body9__c,BodyRich9__c,Scene7_Image9__c,Attachment9__c,Image9__c,Video9__c,title10__c,body10__c,BodyRich10__c,Scene7_Image10__c,Attachment10__c,Image10__c,
                                Video10__c,title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,
                                Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,Attachment14__c,Image14__c,
                                Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,
                                title17__c,body17__c,Scene7_Image17__c,Attachment17__c,Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,
                                body19__c,Scene7_Image19__c, Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,Main_Atachment__c, 
                                Body0__c,Main_Body__c,Main_Image__c, Main_Image_Scene__c, Main_Video__c, Owner__c, Owner_Name__c
                                from Knowledge_Article__kav where Id=: artId];
        dataCategoryList = [SELECT DataCategoryGroupName,DataCategoryName,ParentId,Id from Knowledge_Article__DataCategorySelection WHERE ParentId = :artId];
		
        Knowledge_Article__kav article = new Knowledge_Article__kav();
        if(articles.size()>0){
            article = articles[0];
            //Added for loop to fix an issue : 'Aggregate query has too many rows for direct assignment, use FOR loop' error US:1185963
           /* for (Knowledge_Article__DataCategorySelection dc : article.DataCategorySelections) {
                dataCategoryList.add(dc);
            }*/
             //dataCategoryList = article.DataCategorySelections;
            if(article.MasterVersionId!=null &&(dataCategoryList == null || dataCategoryList.isEmpty())){
                List<Knowledge_Article__kav> kbMasterArticle = [Select Id from Knowledge_Article__kav where Id=: article.MasterVersionId];
                dataCategoryList = [SELECT DataCategoryGroupName,DataCategoryName,ParentId,Id from Knowledge_Article__DataCategorySelection WHERE ParentId = :article.MasterVersionId];
				if(kbMasterArticle!=null && kbMasterArticle.size()>0){
				
                    //Added for loop to fix an issue : 'Aggregate query has too many rows for direct assignment, use FOR loop' error US:1185963
                    /*for (Knowledge_Article__DataCategorySelection dc : kbMasterArticle[0].DataCategorySelections) {
                        dataCategoryList.add(dc);
                    }*/
                }
                    //dataCategoryList = kbMasterArticle[0].DataCategorySelections;
            }
            for(Knowledge_Article__DataCategorySelection dcs:dataCategoryList)
            {
                if(dcs.DataCategoryGroupName == 'Grant_Group')
                {
                    string ggStr = dcs.DataCategoryName;
                    if(ggStr.contains('_'))
                    {
                        ggStr = ggStr.replace('_', ' ');
                    }
                    if(grantGrp != null)
                    {
                        grantGrp = grantGrp + ', ' + ggStr;
                    }
                    else
                    {
                        grantGrp = ggStr;
                    }
                }
                else if(dcs.DataCategoryGroupName == 'Countries')
                {
                    string countryStr = dcs.DataCategoryName;
                    if(countryStr.contains('_'))
                    {
                        countryStr = countryStr.replace('_', ' ');
                    }
                    if(countries != null)
                    {
                        countries = countries + ', ' + countryStr;
                    }
                    else
                    {
                        countries = countryStr;
                    }
                }
            }
            //Added By Nithin to show countries on preview tab
            Set<String> countryCatList = new Set<String>();
            List<String> existingCat = new List<String>();
            if(article.B2C_Data_Categories__c!=null){
                if(countries!=null){
                    existingCat = countries.split(',');
                }
                
                Set<Id> idList = new Set<Id>();
                
                List<String> catList = (article.B2C_Data_Categories__c!=null)?article.B2C_Data_Categories__c.split(';'):null;
                if(!catList.isEmpty()){
                    for(String st: catList){
                        idList.add(st.trim());
                    }  
                }
                List<B2C_Data_Category__c> dcList = [SELECT Id, Name,B2C_API_Name__c FROM B2C_Data_Category__c WHERE Id IN:idList AND
                                                     B2C_Top_Level_Category__c = 'Countries'];
                if(!dcList.isEmpty()){
                    for(B2C_Data_Category__c dc : dcList){
                        if(dc.B2C_API_Name__c == 'Countries'){
                            countryCatList.add('All');
                        }else{
                            countryCatList.add(dc.B2C_API_Name__c);
                        }
                    }
                    
                }
                if(!existingCat.isEmpty())
                countryCatList.addAll(existingCat);
            }
            countries = String.join(countryCatList,',');
            //End of changes done by Nithin
        }
        
        return new getArticleWrapper(article,countries,grantGrp,profname);
        
    }  
    @AuraEnabled
    Public static String casehistory(String Accountid)
    {
        system.debug('acc id-->'+AccountId);
        String serviceEndpointUrl = Label.B2B2C_Case_History+AccountId;
        System.debug('Variable account id-->'+serviceEndpointUrl);
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(serviceEndpointUrl);
        req.setTimeout(60000);
        req.setMethod('GET');
        if(!Test.isRunningTest()){
            HttpResponse res = http.send(req);
           system.debug('req====>' +req); 
            System.debug('res.getBody()==>' +res.getBody());            
            return res.getBody();
           // system.debug('check1====>');
        }else{
            system.debug('else====>');
            return null;
        }
    }
    
    @AuraEnabled
    Public static String casefeedback(String Feedback,Id Articleid,Integer Rating, String Type, String MNumber)
    {

        try
        {
            String returnstring;
            if(FeedBack == Null || FeedBack=='')
            {
                
                returnstring = 'Please enter the feedback';
                return returnstring;
            }
            
            else
            {
                User useralis = [Select Id,Country,profile.name,Name,Locale__c from User where Id=:Userinfo.getUserId()];
                //US255194 : Setting dmlOptions to run assignment rules
                Database.DMLOptions dmlOpts = new Database.DMLOptions();
                List<Locale__c> locList = [Select Id,Name From Locale__c Where Name =: useralis.Locale__c LIMIT 1];
                Locale__c loc;
                if(locList.size()>0)
                    loc = locList[0];
                if(! (Label.B2B2C_HC_Portal_Proofiles.contains(useralis.profile.name))){
                    AssignmentRule AR = new AssignmentRule();
                    AR = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
                    
                    dmlOpts.assignmentRuleHeader.assignmentRuleId= AR.id;
                }
                //Group queuealias = [select Id from Group where Name = 'KM Feedback Queue' and Type = 'Queue'];
                List<Knowledge_Article__KAV> MasterArticle = new List<Knowledge_Article__KAV>();
                Knowledge_Article__kav kbArticle = [Select Lightning_Record_URL__c,Internal_Comments__c,IsVisibleInPkb,Main_Article_Group_Code__c,Grant_Group__c,Article_category__c,Issue_Type__c,Business_Group_Code__c,
                                                    Business_Unit_Code__c,VersionNumber,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,
                                                    MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,
                                                    Image1__c,Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,
                                                    Attachment3__c,Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,title5__c,body5__c,
                                                    Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,
                                                    title6__c,body6__c,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Image7__c,
                                                    Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,
                                                    Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Image10__c,Video10__c,
                                                    title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,
                                                    Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,
                                                    Attachment14__c,Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,
                                                    title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,
                                                    Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,
                                                    Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,
                                                    Main_Atachment__c, Body0__c, Main_Image__c, Main_Image_Scene__c, Main_Video__c, Owner__c, Owner_Name__c,
                                                    (SELECT DataCategoryName,DataCategoryGroupName FROM DataCategorySelections)
                                                    from Knowledge_Article__kav where Id=:Articleid];
                Case casealias = new Case();
                casealias.Feedback_for_Knowledge_Article__c = kbArticle.Id;
                if(! (Label.B2B2C_HC_Portal_Proofiles.contains(useralis.profile.name))){
                    casealias.setOptions(dmlOpts);
                }
                casealias.RecordTypeId=Label.B2C_KMFeedback_RecordTypeId;
                casealias.Description=Feedback;
                casealias.Origin='Internal Department';
                if(loc!=null)
                    casealias.Product_CTN__c = loc.Id;
                //casealias.OwnerId=queuealias.Id;
                casealias.Article_Number__c=kbArticle.ArticleNumber;
                if(kbArticle.MasterVersionId == Null && kbArticle.IsMasterLanguage == True)
                {
                    casealias.Subject ='Feedback for:'+kbArticle.Title;
                }
                else
                {
                    
                    MasterArticle = [Select Lightning_Record_URL__c,Id,Title,ArticleNumber,Language,KnowledgeArticleId,Article_Category__c,Owner_Name__c from Knowledge_Article__KAV where Id =:kbArticle.MasterVersionId];
                    if(MasterArticle.size()>0)
                    {
                        casealias.Subject ='Feedback for: '+MasterArticle[0].Title;
                    }
                } 
                String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
                if( kbArticle.IsMasterLanguage == True)
                {
                    casealias.Article__c = '<a href="'+kbArticle.Lightning_Record_URL__c+'">'+kbArticle.Title+'</a>';
                }
                if(kbArticle.IsMasterLanguage == False)
                {
                    casealias.Article__c = '<a href="'+kbArticle.Lightning_Record_URL__c+'">'+kbArticle.Title+'</a>';
                    
                    if(MasterArticle.size()>0)
                    {
                        casealias.Source_Article__c='<a href="'+MasterArticle[0].Lightning_Record_URL__c+'">'+MasterArticle[0].Title+'</a>';
                    }  
                }
                if(MasterArticle.size()>0)
                {
                    casealias.Article_Owner__c=MasterArticle[0].Owner_Name__c;
                }
                else
                { 
                    casealias.Article_Owner__c=kbArticle.Owner_Name__c;
                }
                if(kbArticle.IsMasterLanguage == True)
                {
                    casealias.Type_Of_Article__c = kbArticle.Article_Category__c;
                }
                else
                {
                    if(MasterArticle.size()>0)
                    {
                        casealias.Type_Of_Article__c = MasterArticle[0].Article_Category__c;
                    }  
                }
                //New Feeddback fields
                casealias.KM_Article_Rating__c = Rating;
                casealias.KM_Feedback_Type__c = Type;
                casealias.KM_Model_Number__c = MNumber;
                Insert casealias ;
                returnstring = 'Thank You for submitting the feedback.';
                return returnstring;
            }
        }
        Catch(Exception e)
        {
            String returnstring = e.getMessage();
            return returnstring;
        }
        //return null; //commented due to Unreachable statement as a part of Apexclass Version Update 
    } 
    
    @AuraEnabled
    Public static String casefeedbackMethod(String Feedback,Id Articleid)
    {
        //Updated the method name as part of Apexclass Version Update to fix Overload of AuraEnabled method where overload is not permitted

        try
        {
            String returnstring;
            if(FeedBack == Null || FeedBack=='')
            {
                
                returnstring = 'Please enter the feedback';
                return returnstring;
            }
            
            else
            {
                User useralis = [Select Id,Country,profile.name,Name,Locale__c from User where Id=:Userinfo.getUserId()];
                //US255194 : Setting dmlOptions to run assignment rules
                Database.DMLOptions dmlOpts = new Database.DMLOptions();
                Locale__c loc = [Select Id,Name From Locale__c Where Name =: useralis.Locale__c];
                if(! (Label.B2B2C_HC_Portal_Proofiles.contains(useralis.profile.name))){
                    AssignmentRule AR = new AssignmentRule();
                    AR = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
                    
                    dmlOpts.assignmentRuleHeader.assignmentRuleId= AR.id;
                }
                //Group queuealias = [select Id from Group where Name = 'KM Feedback Queue' and Type = 'Queue'];
                List<Knowledge_Article__KAV> MasterArticle = new List<Knowledge_Article__KAV>();
                Knowledge_Article__kav kbArticle = [Select Internal_Comments__c,IsVisibleInPkb,Main_Article_Group_Code__c,Grant_Group__c,Article_category__c,Issue_Type__c,Business_Group_Code__c,
                                                    Business_Unit_Code__c,VersionNumber,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,
                                                    MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c,
                                                    Image1__c,Video1__c,title2__c,body2__c,Scene7_Image2__c,Attachment2__c,Image2__c,Video2__c,title3__c,body3__c,Scene7_Image3__c,
                                                    Attachment3__c,Image3__c,Video3__c,title4__c,body4__c,Scene7_Image4__c,Attachment4__c,Image4__c,Video4__c,title5__c,body5__c,
                                                    Scene7_Image5__c,Attachment5__c,Image5__c,Video5__c,
                                                    title6__c,body6__c,Scene7_Image6__c,Attachment6__c,Image6__c,Video6__c,title7__c,body7__c,Scene7_Image7__c,Attachment7__c,Image7__c,
                                                    Video7__c,title8__c,body8__c,Scene7_Image8__c,Attachment8__c,Image8__c,Video8__c,title9__c,body9__c,Scene7_Image9__c,Attachment9__c,
                                                    Image9__c,Video9__c,title10__c,body10__c,Scene7_Image10__c,Attachment10__c,Image10__c,Video10__c,
                                                    title11__c,body11__c,Scene7_Image11__c,Attachment11__c,Image11__c,Video11__c,title12__c,body12__c,Scene7_Image12__c,Attachment12__c,
                                                    Image12__c,Video12__c,title13__c,body13__c,Scene7_Image13__c,Attachment13__c,Image13__c,Video13__c,title14__c,body14__c,Scene7_Image14__c,
                                                    Attachment14__c,Image14__c,Video14__c,title15__c,body15__c,Scene7_Image15__c,Attachment15__c,Image15__c,Video15__c,
                                                    title16__c,body16__c,Scene7_Image16__c,Attachment16__c,Image16__c,Video16__c,title17__c,body17__c,Scene7_Image17__c,Attachment17__c,
                                                    Image17__c,Video17__c,title18__c,body18__c,Scene7_Image18__c,Attachment18__c,Image18__c,Video18__c,title19__c,body19__c,Scene7_Image19__c,
                                                    Attachment19__c,Image19__c,Video19__c,title20__c,body20__c,Scene7_Image20__c,Attachment20__c,Image20__c,Video20__c,
                                                    Main_Atachment__c, Body0__c, Main_Image__c, Main_Image_Scene__c, Main_Video__c, Owner__c, Owner_Name__c,
                                                    (SELECT DataCategoryName,DataCategoryGroupName FROM DataCategorySelections)
                                                    from Knowledge_Article__kav where Id=:Articleid];
                Case casealias = new Case();
                if(! (Label.B2B2C_HC_Portal_Proofiles.contains(useralis.profile.name))){
                    casealias.setOptions(dmlOpts);
                }
                casealias.RecordTypeId=Label.B2C_KMFeedback_RecordTypeId;
                casealias.Description=Feedback;
                casealias.Origin='Internal Department';
                if(loc!=null)
                    casealias.Product_CTN__c = loc.Id;
                //casealias.OwnerId=queuealias.Id;
                casealias.Article_Number__c=kbArticle.ArticleNumber;
                if(kbArticle.MasterVersionId == Null && kbArticle.IsMasterLanguage == True)
                {
                    casealias.Subject ='Feedback for:'+kbArticle.Title;
                }
                else
                {
                    
                    MasterArticle = [Select Id,Title,ArticleNumber,Language,KnowledgeArticleId,Article_Category__c,Owner_Name__c from Knowledge_Article__KAV where Id =:kbArticle.MasterVersionId];
                    if(MasterArticle.size()>0)
                    {
                        casealias.Subject ='Feedback for: '+MasterArticle[0].Title;
                    }
                } 
                String fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
                if( kbArticle.IsMasterLanguage == True)
                {
                    
                    fullRecordURL= fullRecordURL +'/knowledge/publishing/articleOnlineDetail.apexp?id='+ kbArticle.KnowledgeArticleId+'&lang='+kbArticle.Language ;
                    
                    casealias.Article__c='<a href="'+fullRecordURL +'">'+kbArticle.Title+'</a>';
                }
                if(kbArticle.IsMasterLanguage == False)
                {
                    fullRecordURL= fullRecordURL +'/knowledge/publishing/articleTranslationPublishedDetail.apexp?id='+ kbArticle.KnowledgeArticleId+'&lang='+kbArticle.Language ;
                    
                    casealias.Article__c='<a href="'+fullRecordURL +'">'+kbArticle.Title+'</a>';
                    
                    if(MasterArticle.size()>0)
                    {
                        fullRecordURL = URL.getSalesforceBaseUrl().toExternalForm();
                        fullRecordURL= fullRecordURL +'/knowledge/publishing/articleOnlineDetail.apexp?id='+ MasterArticle[0].KnowledgeArticleId+'&lang='+MasterArticle[0].Language ;
                        
                        casealias.Source_Article__c='<a href="'+fullRecordURL +'">'+MasterArticle[0].Title+'</a>';
                    }  
                }
                if(MasterArticle.size()>0)
                {
                    casealias.Article_Owner__c=MasterArticle[0].Owner_Name__c;
                }
                else
                { 
                    casealias.Article_Owner__c=kbArticle.Owner_Name__c;
                }
                if(kbArticle.IsMasterLanguage == True)
                {
                    casealias.Type_Of_Article__c = kbArticle.Article_Category__c;
                }
                else
                {
                    if(MasterArticle.size()>0)
                    {
                        casealias.Type_Of_Article__c = MasterArticle[0].Article_Category__c;
                    }  
                }
                Insert casealias ;
                returnstring = 'Thank You for submitting the feedback.';
                return returnstring;
            }
        }
        Catch(Exception e)
        {
            String returnstring = e.getMessage();
            return returnstring;
        }
        //return null; //commented due to Unreachable statement as a part of Apexclass Version Update 
    }
    
    /*Author: Anjali
Userstory Number: US265294
Description: Method to fetch case Number from case id and send to lightning component
*/
    @AuraEnabled
    public Static String checkCase(Id caseID){
        String caseNo;
        if(caseID!=null){
            case c = [Select CaseNumber from case where Id =:caseID];
            if(c != null)
                caseNo = c.CaseNumber;
        }
        return caseNo;
    }
    
     /*Author: Anjali
       Description: Method to insert article view data
   */
        @AuraEnabled
    public static Boolean getArticleViews(id articleId, id caseId) { 
 
     String usrID = Userinfo.getUserId();
     User usr = [Select Id, Username, Country, Profile.Name, UserRoleId,  Name, Vendor_Location__c, Locale__c from User where Id=:usrID];
    
     Knowledge_Article__kav kArt = [Select Id, KnowledgeArticleId, Article_category__c, Title, ArticleNumber, Main_Article_Group_Code__c, Issue_Type__c, Business_Unit_Code__c, Business_Group_Code__c, VersionNumber, Language from Knowledge_Article__kav where Id= :articleId];
      
     Article_View__c arview = new Article_View__c();     
     arview.User_Locale_Name__c = usr.Locale__c;
     arview.User_Vendor_Location__c = usr.Vendor_Location__c;
     arview.User__c = usr.Id;
     arview.User_Country__c= usr.Country; 
     arview.User_Profile_Name__c = usr.Profile.Name ;
     
    if(usr.UserRoleId != null){
       UserRole usrrole = [Select Name from UserRole where Id=:usr.UserRoleId];
       arview.User_Role_Name__c = usrrole.Name;  
    } 
  
     arview.Case__c = caseID;
     arview.Article_BU_Code__c = kArt.Business_Unit_Code__c;
     arview.Article_BG_Code__c = kArt.Business_Group_Code__c;
     arview.Article_Language__c = kArt.Language;
     arview.Article_MAG_Code__c = kArt.Main_Article_Group_Code__c;
     arview.Article_Issue_Type__c = kArt.Issue_Type__c;
     arview.Article_Category__c = kArt.Article_category__c;
     arview.Article_Number__c = kArt.ArticleNumber;
     arview.Article_Title__c = kArt.Title;
     arview.Article_Version_Id__c = kArt.Id;  
     arview.Created_Date_Time__c = system.now();
     arview.Article_Id__c = kArt.KnowledgeArticleId;
                   
                   try{
                        insert arview;
                      } 
                   Catch(DmlException e){
                        System.debug('A DML error occurs at arview'+ e.getMessage());
                      }   
     return true;
    }
    
    /*Author: Anjali
Userstory Number: US265294
Description: Method to check the type of user and send to lightning component
*/
    @AuraEnabled
    public Static Boolean checkUser(){
        Boolean internalUser = false;
        
        String userDetail = UserInfo.getUserType();
        
        if(userDetail != 'PowerCustomerSuccess' && userDetail != 'CspLitePortal'){
            internalUser = true;
        }
        else 
            internalUser = false;
        
        return internalUser;
    }
    
    /*Author: Sujit
Userstory Number: 1116576
Description: Method to check the type of user and send to lightning component
*/
    @AuraEnabled
    public Static Boolean showAttachToCase(){
        Boolean internalUser = false;
        
        String userDetail = UserInfo.getUserType();
        
        if(userDetail != 'PowerCustomerSuccess' && userDetail != 'CspLitePortal'){
            internalUser = true;
            //Added below logic to hide Case Number attach from Knowledge users
            Profile p = [Select Name from Profile where Id =: userinfo.getProfileid()];
            String pname = p.name;
            
            if(pname.contains('Content') || pname.contains('Knowledge'))
                internalUser = false;
        }
        else 
            internalUser = false;
        
        return internalUser;
    }
    
      /*Author: Anjali
Userstory Number: US276243
Description: Method to check the type of user and send to lightning component
*/
    @AuraEnabled
    public Static Boolean checkUserProf(){
    
        Boolean internalUser = false;
        String allProfiles = System.Label.B2C_HM_Portal_Profiles;
        List<String> profs = allProfiles.split(',');
        
        String userDetail = userinfo.getProfileId();
        Profile p = [Select Name from Profile where Id =: userinfo.getProfileid()];
        String pname = p.name;
        
        for(String profName : profs){
            if(!pname.contains(profName))
                  internalUser = true;
              else {
                  internalUser = false;
                  break;
                  }
                  
           }
   
        return internalUser;
    }
    
    
    /*Author: Anjali
Userstory Number: US265294
Description: Method to attach article to case
*/
    @AuraEnabled
    public Static String attachToCase(String caseNumber, Id kwaID){
        try{
            CaseArticle ca = new CaseArticle(); 
            
            if(caseNumber!=null  && kwaID!=null){
                
                list <case> c = [Select Id from case where CaseNumber =:caseNumber limit 1];
                if(c != null && c.size() >0){
               
                ca.CaseID = c[0].Id;
                }
                else
                {
                    return 'Please Enter valid Case Number';
                }
                Knowledge_Article__kav kbArticle = [Select Internal_Comments__c,IsVisibleInPkb,Main_Article_Group_Code__c,Grant_Group__c,Article_category__c,Issue_Type__c,Business_Group_Code__c,
                                                    Business_Unit_Code__c,VersionNumber,Language,ArticleNumber,KnowledgeArticleId ,IsMasterLanguage,
                                                    MasterVersionId ,LastModifiedDate, LastModifiedBy.Name, id,Title,ownerid,title1__c,body1__c,Scene7_Image1__c,Attachment1__c
                                                    from Knowledge_Article__kav where Id=:kwaID];
                
                ca.KnowledgeArticleId = kbArticle.KnowledgeArticleId;
                ca.ArticleLanguage = kbArticle.Language;
                
                insert ca;
                
            }
            else{
                return 'Please Enter valid Case Number';
            }
        }
        Catch(Exception e)
        {
            String returnstring = e.getMessage();
            return returnstring;
        }
        return 'Article attached to case successfully!';        
    }
     /*Author: Riddhi
Userstory Number:US266241
Description: Method to get LoggedIn User Info
*/
    @AuraEnabled
    public static user loggedInUser(){
        User usrId = [SELECT Id, UserType, ProfileId, Profile.Name FROM User WHERE Id = : UserInfo.getUserId()];
        return usrId;
    }
    /*Author:Shwetha
* User story:US266244,US276241
* Description: Fetch Case feed notification from feed items.*/
    
    @AuraEnabled
    public static getNotificationWrapper getNotificationList(){
        List<LoginHistory> loggedInUserHistory = new List<LoginHistory>();
        DateTime lastDateLoggedIn;
        integer Counter=0;      
        string contactRole = Label.B2B2C_ContactRole;
        list<user> usrList = [select id,ContactId,contact.AccountId,profileId,Profile.Name from user where id=:UserInfo.getUserId() and contact.Role__c =: contactRole limit 1];
        if(usrList.size()>0){
            loggedInUserHistory = [SELECT LoginTime FROM LoginHistory WHERE UserId =: usrList[0].id ORDER BY LoginTime DESC limit 5];        
            if(loggedInUserHistory.size() > 1){
                lastDateLoggedIn = loggedInUserHistory[1].loginTime;
            }
                    
            map<id,case> CaseMap = new map<id,case>([select id,Accountid,CaseNumber,Program__c from case where Program__c=:usrList[0].contact.accountid]);
            
            List<case> FinalList = new List<case>();
            Set<Case> CaseSetFinal = new Set<Case>();
            List<Case> result = new List<Case>();
            if(!Test.isRunningTest()){
            List<feeditem> feedItemList = new List<feeditem>([select id,Parent.Id,ParentId,type,Body,RelatedRecordID,LastModifiedDate from feeditem where parentId in: CaseMap.keySet() and type=:'TextPost' Order By LastModifiedDate DESC limit 40000]);        
            if(feedItemList.size()>0){
                for(feedItem fi: feedItemList){
                    if(fi.LastModifiedDate>lastDateLoggedIn){                      
                        Counter++;
                    }                 
                    FinalList.add(CaseMap.get(fi.parentId));                              
                }
                if(lastDateLoggedIn == null){
                    Counter = feedItemList.size();
                }
              }  
            }
                        CaseSetFinal.addAll(FinalList);
                        result.addAll(CaseSetFinal);
            getNotificationWrapper notifyWrapper = new getNotificationWrapper(result,counter,usrList[0].Profile.Name);
            
            return notifyWrapper;
        }
        else{
            return null;
        }
    }
    
    /*
    Author - Sujit Nirkhe
    Purpose - This method returns where user role is eligible to submit feedback on Knowledge Articles
    */
    @AuraEnabled
    public Static Boolean checkUserRoleforFeedback(){
        String usrID = Userinfo.getUserId();
        User currUser = [SELECT UserRole.Name FROM User WHERE id =: usrID];
        Boolean roleCheck = False;
        List<KM_Feedback_Visibility_Roles__mdt> validRoles=[SELECT Label,Language,MasterLabel,NamespacePrefix,QualifiedApiName FROM KM_Feedback_Visibility_Roles__mdt];
        for(KM_Feedback_Visibility_Roles__mdt rec : validRoles){
            if(currUser.UserRole.Name.contains(rec.MasterLabel) == TRUE){
                roleCheck = True;
            }
        }
        return roleCheck;
    }
    
    Public class getNotificationWrapper{
        @AuraEnabled
        Public String UserType;
        @AuraEnabled
        Public Integer newNotificationCount;
        @AuraEnabled
        public List<case> NotificationList = new List<case>();
        Public getNotificationWrapper(List<case> fiList,Integer counter, String uType){
            this.NotificationList = fiList;
            this.newNotificationCount = counter;
            this.UserType = uType;
        }
    }
    
    Public class getArticleWrapper{
        @AuraEnabled
        Public String Countries;
        @AuraEnabled
        Public String GrantGroup;
        @AuraEnabled
        Public String profname;
        @AuraEnabled
        Public Knowledge_Article__kav knowledgeArticle;
        
        Public getArticleWrapper(Knowledge_Article__kav ka, string Country, string grntGrp, string prof){
            this.countries = Country;
            this.GrantGroup = grntGrp;
            this.knowledgeArticle = ka;
            this.profname = prof;
            system.debug('my profile'+this.profname);
        }
        
    }
}