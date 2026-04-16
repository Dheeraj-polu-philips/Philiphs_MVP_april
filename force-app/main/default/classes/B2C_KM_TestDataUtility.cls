public class B2C_KM_TestDataUtility{  
    /**
    @Description : This method creates Knowledge Article record.
    @param       : 
    @return      : Knowledge Article records.
    **/
    public static User createUser(String fName, String lName, String alias, String email,String profileName){
        User u = new User();
        u.ProfileId = [select id from Profile where Name =: profileName].Id;
        u.FirstName = fName;
        u.LastName = lName;
        u.Email = email;
        u.Username = email + '.dev';
        u.CompanyName = 'TEST';
        u.Alias = alias;
        u.TimeZoneSidKey = 'America/Los_Angeles';
        u.EmailEncodingKey = 'UTF-8';
        u.LanguageLocaleKey = 'en_US';
        u.LocaleSidKey = 'en_US';
        return u;
    }
    /**
    @Description : This method creates Knowledge Article record.
    @param       : 
    @return      : Knowledge Article record.
    **/
    public static List<Knowledge_Article__kav> createKARecord(){
      list <Knowledge_Article__kav> kaRecordList1 = new list<Knowledge_Article__kav>();
        For(integer i =0;i<5;i++){
          Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();
            kaRecord.Title = 'Test'+i;
            kaRecord.body1__c = 'test/r/n test'+i;
            kaRecord.UrlName = 'Test'+i+i+i;
            kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
            kaRecord.Article_category__c = 'Instructions';        
            kaRecord.Issue_Type__c = 'Repair';     
            kaRecord.Article_Ranking__c = '50'; 
            kaRecord.Language = 'en_US';
            kaRecord.Grant_Group__c = 'Woox';
            kaRecord.Owner__c= Userinfo.getUserid();
            kaRecord.Video1__c = 'https://example.com/video.mp4';          
            kaRecord.Image1__c = 'https://example.com/Image.jpeg';  
            kaRecordList1.add(kaRecord);
        }
        return kaRecordList1;
    }
    /**
    @Description : This method creates Knowledge Article record.
    @param       : 
    @return      : Knowledge Article records.
    **/
       
    public static List<Knowledge_Article__kav> KARecordList(){
         list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
     
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        list <User > UserList = new list<User >();
        User runAsUser = new user();
        runAsUser.LastName = 'User';
        runAsUser.Username = 'test.user1.philips@philips.com';
        runAsUser.Email = 'test.user@philips.com';
        runAsUser.Alias = 'tu1';
        runAsUser.CommunityNickname= 'tu11234561';
        runAsUser.TimeZoneSidKey = 'America/Los_Angeles'; 
        runAsUser.LocaleSidKey='en_US';
        runAsUser.EmailEncodingKey= 'ISO-8859-1';
        runAsUser.ProfileId = profileRec.id;
        runAsUser.LanguageLocaleKey = 'en_US';
        runAsUser.UserPermissionsKnowledgeUser = true;
        UserList.add(runAsUser);
        try{
        insert UserList;
        }
        catch(Exception e){
                    system.debug('Exception:'+e.getMessage());
        }
        
       
        for (integer i=0; i<=5; i++)
        {
             Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();            	
             kaRecord.Title = 'Test'+i;
             kaRecord.body1__c = 'test/r/n test'+i;
             kaRecord.UrlName = 'Test'+i+i+i+i+i+i;
             kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
             kaRecord.Article_category__c = 'Instructions';        
             kaRecord.Issue_Type__c = 'Repair';     
          //   kaRecord.SDL_Status__c = 'SDL in Translation';        
             kaRecord.Article_Ranking__c = '50'; 
             kaRecord.Language = 'en_US';
             kaRecord.Owner__c= UserList[0].id;
             kaRecord.Video1__c = 'https://example.com/video.mp4';          
             kaRecord.Image1__c = 'https://example.com/Image.jpeg';           
             kaRecord.Attachment1__c = 'https://example.com/Attachment.pdf';          
             kaRecord.Main_Image__c ='https://www.youtube.com';
             kaRecord.Main_Video__c ='https://www.youtube.com';
             kaRecord.Main_Atachment__c ='https://www.youtube.com';
             kaRecord.IsVisibleInPkb = True;   
             kaRecord.Alt_Tag_Attachment__c = 'test Attchment'+i;
             kaRecord.Alt_Tag_Image1__c = 'Test Image1'+i;
             kaRecord.Alt_Tag_Attachment1__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image2__c = 'Test 123'+i;
             kaRecord.Image2__c = 'Test 123'+i;
             kaRecord.Video2__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment2__c = 'Test 123'+i;
             kaRecord.Attachment3__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image3__c = 'Test 123'+i;
             kaRecord.Image3__c = 'Test 123'+i;
             kaRecord.Video3__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment3__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image4__c = 'Test 123'+i;
             kaRecord.Image4__c = 'Test 123'+i;
             kaRecord.Video4__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment4__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image5__c = 'Test 123'+i;
             kaRecord.Image5__c = 'Test 123'+i;
             kaRecord.Video5__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment5__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image6__c = 'Test 123'+i;
             kaRecord.Image6__c = 'Test 123'+i;
             kaRecord.Video6__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment6__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image7__c = 'Test 123'+i;
             kaRecord.Image7__c = 'Test 123'+i;
             kaRecord.Video7__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment7__c = 'Test 123'+i;
             kaRecord.Attachment4__c = 'Test 123'+i;
             kaRecord.Attachment5__c = 'Test 123'+i;
             kaRecord.Attachment6__c = 'Test 123'+i;
             kaRecord.Attachment7__c = 'Test 123'+i;
             kaRecord.Attachment8__c = 'Test 123'+i;
             kaRecord.Attachment9__c = 'Test 123'+i;
             kaRecord.Attachment10__c = 'Test 123'+i;
             kaRecord.Attachment11__c = 'Test 123'+i;
             kaRecord.Attachment12__c = 'Test 123'+i;
             kaRecord.Attachment13__c = 'Test 123'+i;
             kaRecord.Attachment14__c = 'Test 123'+i;
             kaRecord.Attachment15__c = 'Test 123+i';
             kaRecord.Attachment16__c = 'Test 123'+i;
             kaRecord.Attachment17__c = 'Test 123'+i;
             kaRecord.Attachment18__c = 'Test 123'+i;
             kaRecord.Attachment19__c = 'Test 123'+i;
             kaRecord.Attachment20__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image8__c = 'Test 123'+i;
             kaRecord.Image8__c = 'Test 123'+i;
             kaRecord.Video8__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment8__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image9__c = 'Test 123'+i;
             kaRecord.Image9__c = 'Test 123'+i;
             kaRecord.Video9__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment10__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image10__c = 'Test 123'+i;
             kaRecord.Image10__c = 'Test 123'+i;
             kaRecord.Video10__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment11__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image11__c = 'Test 123'+i;
             kaRecord.Image11__c = 'Test 123'+i;
             kaRecord.Video11__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Attachment12__c = 'Test 123'+i;
             kaRecord.Alt_Tag_Image12__c = 'Test 123'+i;
             kaRecord.Image12__c = 'Test 123'+i;
             kaRecord.Video12__c = 'Test 123'+i;
            kaRecord.Body0__c = 'test body'+i;
            kaRecord.Title1__c = 'testTitle'+i;
            kaRecord.Body2__c = 'test body'+i;
            kaRecord.Title2__c = 'testTitle'+i;
            kaRecord.Body3__c = 'test body'+i;
            kaRecord.Title3__c = 'testTitle'+i;
            kaRecord.Body4__c = 'test body'+i;
            kaRecord.Title4__c = 'testTitle'+i;
            kaRecord.Body5__c = 'test body'+i;
            kaRecord.Title5__c = 'testTitle'+i;
            kaRecord.Body6__c = 'test body'+i;
            kaRecord.Title6__c = 'testTitle'+i;
            kaRecord.Body7__c = 'test body'+i;
            kaRecord.Title7__c = 'testTitle'+i;
            kaRecord.Body8__c = 'test body'+i;
            kaRecord.Title8__c = 'testTitle'+i;
            kaRecord.Body9__c = 'test body'+i;
            kaRecord.Title9__c = 'testTitle'+i;
            kaRecord.Body10__c = 'test body'+i;
            kaRecord.Title10__c = 'testTitle'+i;
            kaRecord.Body11__c = 'test body'+i;
            kaRecord.Title11__c = 'testTitle'+i;
            kaRecord.Body12__c = 'test body'+i;
            kaRecord.Title12__c = 'testTitle'+i;
            kaRecord.Body13__c = 'test body'+i;
            kaRecord.Title13__c = 'testTitle'+i;
            kaRecord.Body14__c = 'test body'+i;
            kaRecord.Title14__c = 'testTitle'+i;
            kaRecord.Body15__c = 'test body'+i;
            kaRecord.Title15__c = 'testTitle'+i;
            kaRecord.Body16__c = 'test body'+i;
            kaRecord.Title16__c = 'testTitle'+i;
            kaRecord.Body17__c = 'test body'+i;
            kaRecord.Title17__c = 'testTitle'+i;
            kaRecord.Body18__c = 'test body'+i;
            kaRecord.Title18__c = 'testTitle'+i;
            kaRecord.Body19__c = 'test body'+i;
            kaRecord.Title19__c = 'testTitle'+i;
            kaRecord.Body20__c = 'test body'+i;
            kaRecord.Title20__c = 'testTitle'+i;
   
             kaRecordList.add(kaRecord);


            
        }
        return kaRecordList;        
    }
    
    
    public static List<Knowledge_Article__kav> KARecordBatchList(){
         list <Knowledge_Article__kav> kaRecordList = new list<Knowledge_Article__kav>();
     
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        list <User > UserList = new list<User >();
        User runAsUser = new user();
        runAsUser.LastName = 'User';
        runAsUser.Username = 'test.user1.abcphilips@philips.com';
        runAsUser.Email = 'test.user@philips.com';
        runAsUser.Alias = 'tu12';
        runAsUser.CommunityNickname= 'tu11234561';
        runAsUser.TimeZoneSidKey = 'America/Los_Angeles'; 
        runAsUser.LocaleSidKey='en_US';
        runAsUser.EmailEncodingKey= 'ISO-8859-1';
        runAsUser.ProfileId = profileRec.id;
        runAsUser.LanguageLocaleKey = 'en_US';
        runAsUser.UserPermissionsKnowledgeUser = true;
        UserList.add(runAsUser);
        try {
        insert UserList;
        }
        catch(Exception e){
                 system.debug('Exception:'+e.getMessage());
        }
       
        for (integer i=0; i<=5; i++)
        {
             Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();
             kaRecord.Title = 'Test Batch'+i;
             kaRecord.body1__c = 'test/r/n test'+i;
             kaRecord.UrlName = 'TestBatch'+i+i+i+i+i+i+i;
             kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
             kaRecord.Article_category__c = 'Instructions';        
             kaRecord.Issue_Type__c = 'Repair';     
             kaRecord.SDL_Status__c = 'SDL Translation Completed';        
             kaRecord.Article_Ranking__c = '50'; 
             kaRecord.Language = 'en_US';
             kaRecord.Owner__c= UserList[0].id;
             kaRecord.Video1__c = 'https://example.com/video.mp4';          
             kaRecord.Image1__c = 'https://example.com/Image.jpeg';           
             kaRecord.Attachment1__c = 'https://example.com/Attachment.pdf';          
             kaRecord.Main_Image__c ='https://www.youtube.com';
             kaRecord.Main_Video__c ='https://www.youtube.com';
             kaRecord.Main_Atachment__c ='https://www.youtube.com';
             kaRecord.IsVisibleInPkb = True;   
             kaRecord.Alt_Tag_Attachment__c = 'test Attchment'+i;
             kaRecord.Alt_Tag_Image1__c = 'Test Image1'+i;
             kaRecord.Alt_Tag_Attachment1__c = 'Test 123'+i;
            // kaRecord.IsMasterLanguage = false;
             kaRecordList.add(kaRecord);
        }
        return kaRecordList; 
    }
    
    
     /**
    @Description : This method creates Controlled Knowledge Article record.
    @param       : 
    @return      : Knowledge Article records.
    @Author      : Anjali - US221327
    **/
       
    public static List<Knowledge_Article__kav> KAControlledRecordList(){
         list <Knowledge_Article__kav> KAControlledRecordList = new list<Knowledge_Article__kav>();
    
        for (integer i=0; i<=101; i++)
        {
             Knowledge_Article__kav kaRecord = new Knowledge_Article__kav();
             kaRecord.Title = 'Test'+i;
             kaRecord.body1__c = 'test/r/n test'+i;
             kaRecord.UrlName = 'Test'+i+i+i+DateTime.now().getTime();
             kaRecord.All_CTN_Information__c = 'SC1981/0, HD7810/12';
             kaRecord.Article_category__c = 'Instructions';        
             kaRecord.Issue_Type__c = 'Repair';     
             kaRecord.Article_Ranking__c = '50'; 
             kaRecord.Language = 'en_US';
             kaRecord.Owner__c= Userinfo.getUserid();
             kaRecord.Video1__c = 'https://example.com/video.mp4';          
             kaRecord.Image1__c = 'https://example.com/Image.jpeg';           
             kaRecord.Attachment1__c = 'https://example.com/Attachment.pdf';          
             kaRecord.Main_Image__c ='https://www.youtube.com';
             kaRecord.Main_Video__c ='https://www.youtube.com';
             kaRecord.Main_Atachment__c ='https://www.youtube.com';
             kaRecord.IsVisibleInPkb = True;  
             //kaRecord.Controlled_Content__c = true;
             kaRecord.Controlled_Content_Ref_No__c = '012345';
             KAControlledRecordList.add(kaRecord);             
        }
        return KAControlledRecordList;        
    }
    
    
       public Static B2C_KM_Count__c getKMCount(){
        B2C_KM_Count__c KMCount = new B2C_KM_Count__c();
        KMCount.Name = 'test123';
        KMCount.Batch_DateTime__c = system.now();
        KMCount.count__c = 1;
        return KMCount;
    }
    
    
    /**
    @Description: Creates a User.
    @Param :      Void.
    @Return:      User.
    **/
    public static User getUser() {
        Profile profileRec = [Select id, Name from Profile where Name='System Administrator'];
        User testUserRecord = new User(LastName = 'User',Username = 'test.user1.philips@philips.com', Email = 'test.user@philips.com',
                            Alias = 'tu1', CommunityNickname= 'tu11234561', TimeZoneSidKey = 'America/Los_Angeles', 
                            LocaleSidKey='nl_NL',Locale__c='Europe',EmailEncodingKey= 'ISO-8859-1', ProfileId = profileRec.id, LanguageLocaleKey = 'en_US', UserPermissionsKnowledgeUser = true );
        return testUserRecord ;
    }
    
      public Static B2C_KM_DateTime__c getKMDateTime(){
    B2C_KM_DateTime__c KMDateTime = new B2C_KM_DateTime__c();
    KMDateTime.Name = 'testing';
    return KMDateTime;
    }

    /**
    @Description : This method creates Knowledge Draft Article record.
    @param       : 
    @return      : Knowledge Draft Article records.
    **/
    
    public static List<Knowledge_Article__kav> KADraftList(){
        list <Knowledge_Article__kav> kaDraftList = new list<Knowledge_Article__kav>();
        User runAsUser = B2C_KM_TestDataUtility.getUser();
        for (integer i=0; i<=5; i++)
        {
             Knowledge_Article__kav kaDraft = new Knowledge_Article__kav();
             kaDraft.Title = 'TestTitle'+i;
             kaDraft.body1__c = 'test/r/n test'+i;
             kaDraft.UrlName = 'TestName'+i; 
             kaDraft.All_CTN_Information__c = 'YS511/50';
             kaDraft.Article_category__c = 'Call Center Tip';        
             kaDraft.Issue_Type__c = 'Repair';              
             kaDraft.Article_Ranking__c = '50'; 
             kaDraft.Language = 'nl_NL'; 
             kaDraft.Owner__c=Userinfo.getUserid(); 
             kaDraft.Title1__c='test';
            kaDraft.Title2__c='test';
            kaDraft.Title3__c='test';
            kaDraft.Title4__c='test';
            kaDraft.Title5__c='test';
            kaDraft.Title6__c='test';
            kaDraft.Title7__c='test';
            kaDraft.Title8__c='test';
            kaDraft.Title9__c='test';
            kaDraft.Title10__c='test';
            kaDraft.Title11__c='test';
            kaDraft.Title12__c='test';
            kaDraft.Title13__c='test';
            kaDraft.Title14__c='test';
            kaDraft.Title15__c='test';
            kaDraft.Title16__c='test';
            kaDraft.Title17__c='test';
            kaDraft.Title18__c='test';
            kaDraft.Title19__c='test';
            kaDraft.Title20__c='test';
            kaDraft.Body0__c='test';
            kaDraft.Body1__c='test';
            kaDraft.Body2__c='test';
            kaDraft.Body3__c='test';
            kaDraft.Body4__c='test';
            kaDraft.Body5__c='test';
            kaDraft.Body6__c='test';
            kaDraft.Body7__c='test';
            kaDraft.Body8__c='test';
            kaDraft.Body9__c='test';
            kaDraft.Body10__c='test';
            kaDraft.Body11__c='test';
            kaDraft.Body12__c='test';
            kaDraft.Body13__c='test';
            kaDraft.Body14__c='test';
            kaDraft.Body15__c='test';
            kaDraft.Body16__c='test';
            kaDraft.Body17__c='test';
            kaDraft.Body18__c='test';
            kaDraft.Body19__c='test';
            kaDraft.Body20__c='test';
            kaDraftList.add(kaDraft);       
    
        }
        return kaDraftList ;        
    }
        
    /**
    @Description : This method creates Data Category for Knowledge Article record.
    @param       : 
    @return      : Data Category records.
    **/    
    
    public static list<Knowledge_Article__dataCategorySelection> dcsRecordList(List<Knowledge_Article__kav> KARecordList){
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
            
          for (integer j=0; j<=5; j++)
            {
                 Knowledge_Article__dataCategorySelection dcs = new Knowledge_Article__dataCategorySelection();
                 dcs.DataCategoryGroupName = 'Grant_Group';
                 dcs.DataCategoryName = 'Philips_PH';
                 dcs.parentID = kaRecordList[j].id;
                 dcsList.add(dcs);
            }
            for (integer j=0; j<=5; j++)
            {
                 Knowledge_Article__dataCategorySelection dcs = new Knowledge_Article__dataCategorySelection();
                 dcs.DataCategoryGroupName = 'Countries';
                 dcs.DataCategoryName = 'ALL';
                 dcs.DataCategoryName = 'AMEC';
                 dcs.parentID = kaRecordList[j].id;
                 dcsList.add(dcs);
            }
            
            return dcsList;
            }
            
            
              public static list<Knowledge_Article__dataCategorySelection> dcsRecordList1(List<Knowledge_Article__kav> KARecordList){
        list <Knowledge_Article__dataCategorySelection> dcsList = new list<Knowledge_Article__dataCategorySelection>();
            
          for (integer j=0; j<=5; j++)
            {
                 Knowledge_Article__dataCategorySelection dcs = new Knowledge_Article__dataCategorySelection();
                 dcs.DataCategoryGroupName = 'Grant_Group';
                 dcs.DataCategoryName = 'Philips_PH';
                 dcs.parentID = kaRecordList[0].id;
                 dcsList.add(dcs);
            }
            for (integer j=0; j<=5; j++)
            {
                 Knowledge_Article__dataCategorySelection dcs = new Knowledge_Article__dataCategorySelection();
                 dcs.DataCategoryGroupName = 'Countries';
                 dcs.DataCategoryName = 'ALL';
                 dcs.DataCategoryName = 'AMEC';
                 dcs.parentID = kaRecordList[0].id;
                 dcsList.add(dcs);
            }
            
            return dcsList;
            }

    /**
    @Description : This method creates Locale for Master Knowledge Article record.
    @param       : 
    @return      : Locale records.
    **/ 

    public static List<Locale__c> LocaleList(){
        list <Locale__c> locList = new list<Locale__c>(); 
        //for (integer k=0; k<=5; k++)
        {   
             Locale__c loc=new Locale__c();         
             loc.CCR_Language_Code__c = 'AEN';
             loc.Country_Code__c = 'US';
             loc.Currency_Name__c = 'dollar';
             loc.Currency_Symbol__c = '$';            
             loc.DC_Level_1__c = 'ALL';
             loc.DC_Level_2__c = 'Americas';
             loc.DC_Level_3__c = 'North_America';
             loc.DC_Level_4__c = 'US'; 
             loc.DC_Level_5__c = '';
             loc.Language__c = 'en';
             loc.Language_Family__c = 'en_US';
             loc.Language_Name__c = 'English'; 
             loc.Loacle_ID__c = 'en_US';
             loc.SFDC_Language_ID__c = 'en_US';              
             locList.add(loc);            
        }
        return locList;      
    }

        /**
    @Description : This method creates Locale for Master Knowledge Article record.
    @param       : 
    @return      : Locale records.
    **/ 

    public static List<Locale__c> LocaleList1(){
        list <Locale__c> locList = new list<Locale__c>(); 
        //for (integer k=0; k<=5; k++)
        {   
             Locale__c loc=new Locale__c();         
             loc.CCR_Language_Code__c = 'AEN';
             loc.Country_Code__c = 'US';
             loc.Currency_Name__c = 'dollar';
             loc.Currency_Symbol__c = '$';            
             loc.DC_Level_1__c = 'ALL';
             loc.DC_Level_2__c = 'Americas';
             loc.DC_Level_3__c = 'AMEC';
             loc.DC_Level_4__c = 'US'; 
             loc.DC_Level_5__c = '';
             loc.Language__c = 'en';
             loc.Language_Family__c = 'en_US';
             loc.Language_Name__c = 'English'; 
             loc.Loacle_ID__c = 'en_US';
             loc.SFDC_Language_ID__c = 'en_US';              
             locList.add(loc);            
        }
        return locList;      
    }
    
    /**
    @Description : This method creates Locale for Translated Knowledge Article record.
    @param       : 
    @return      : Locale records.
    **/  
    
    public static List<Locale__c> LocTranslationList(){
        list <Locale__c> locTransList = new list<Locale__c>();
             Locale__c locTrans = new Locale__c();
             locTrans.CCR_Language_Code__c = 'ESP';
             locTrans.Name = 'nl_NL';
             locTrans.Country_Code__c = 'ES';
             locTrans.Currency_Name__c = 'euro';
             locTrans.Currency_Symbol__c = '€';            
             locTrans.DC_Level_1__c = 'ALL';
             locTrans.DC_Level_2__c = 'EUR';
             locTrans.DC_Level_3__c = 'SEU';
             locTrans.DC_Level_4__c = 'ES'; 
             locTrans.DC_Level_5__c = '';
             locTrans.Language__c = 'es';
             locTrans.Language_Family__c = 'es_ES';
             locTrans.Language_Name__c = 'Spanish'; 
             locTrans.Loacle_ID__c = 'nl_NL';
             locTrans.SFDC_Language_ID__c = 'nl_NL';              
             locTransList.add(locTrans );            
        
        return locTransList ;
    }

    /**
    @Description : This method creates Master Product for Knowledge Article record.
    @param       : 
    @return      : Master Product records.
    **/ 
        
    public static List<Master_Product__c> masterProdList(){
    list <Master_Product__c> masterProdList = new list<Master_Product__c>();
        for (integer i=0; i<=5; i++){
            Master_Product__c masterProdRecord = new Master_Product__c();
            masterProdRecord.Name = 'S9011/27';
            masterProdRecord.Article_Group_Name__c= 'AG'+i;
            masterProdRecord.Main_Article_Group_Name__c = 'MAG'+i;
            masterProdRecord.Business_Group_Name__c = 'BG'+i;
            masterProdList.add(masterProdRecord);
        }
        return masterProdList;
        }
        
            /**
    @Description : This method creates Master Product for Knowledge Article record where Name is blank.
    @param       : 
    @return      : Master Product records.
    **/
     
    public static List<Master_Product__c> masterProdList1(){
    list <Master_Product__c> masterProdList1 = new list<Master_Product__c>();
        for (integer i=0; i<=5; i++){
            Master_Product__c masterProdRecord1 = new Master_Product__c();
            masterProdRecord1.Name = '';
            masterProdRecord1.Article_Group_Name__c= 'AG'+i;
            masterProdRecord1.Main_Article_Group_Name__c = 'MAG'+i;
            masterProdRecord1.Business_Group_Name__c = 'BG'+i;
            masterProdList1.add(masterProdRecord1);
        }
        return masterProdList1;
        }      
}