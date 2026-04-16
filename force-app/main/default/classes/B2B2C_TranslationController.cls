public class B2B2C_TranslationController {

    public  List<Locale__c> LocaleList { get
    {
            return LocaleList = [Select   Language__c,PTP_VFLanguage_code__c, Language_Name__c,Translated_Country__c From Locale__c where PTP_Enabled__c =True order by Language_Name__c,Translated_Country__c ];
    
    } set; }
    


    public String loc { get; set; }

    public static  String perLabel{get;set;}
    public static B2B2C_PTP_LabelPermission__mdt plbl{get;set;}
    
    public static  String Category{get;set;}
    public static Boolean adminSync{get;set;}
    public static Boolean permission{get;set;}
    public  static List<Locale__c> locList= new List<Locale__c>();
     
   
    
    public static Msg message{get;set;}
    
    public static List<List<String>> tList{get;set;}
    public static List<String> tsWrap{get;set;}
    
    public static Boolean getpermission() {
        return permission;
    }

    public static void setpermission(Boolean b) {
        permission=b;
    }       

     public static Boolean getAdminSync() {
        return adminSync;
    }

    public static void setAdminSync(Boolean b) {
        adminSync=b;
    }       
    
    public static String getCategory() {
        return Category;
    }

    public static void setCategory() {
       //Declaring a Set as we don't want Duplicate Group Ids
        Set<Id> results = new Set<Id>();
        ///Declaring a Map for Group with Role
        Map<Id,Id> grRoleMap = new Map<Id,Id>();
        //Populating the Map with RelatedID(i.e.UserRoledId) as Key
        for(Group gr : [select id,relatedid,name from Group])
        {
            grRoleMap.put(gr.relatedId,gr.id);
        }
        //Groups directly associated to user
        Set<Id> groupwithUser = new Set<Id>();
        //Populating the Group with User with GroupId we are filtering only  for Group of Type Regular,Role and RoleAndSubordinatesInternal
        for(GroupMember  u :[select groupId from GroupMember where UserOrGroupId=:userinfo.getuserid() and (Group.Type = 'Regular' OR Group.Type='Role' OR Group.Type='roleAndSubordinatesInternal')])
        {
            groupwithUser.add(u.groupId);
        }
        //Groups with Role
        for(User  u :[select UserRoleId from User where id=:userinfo.getuserid()])
        {
            //Checking if the current User Role is part of Map or not
            if(grRoleMap.containsKey(u.UserRoleId))
            {
                results.add(grRoleMap.get(u.UserRoleId));
            }
        }
        //Combining both the Set
        results.addAll(groupwithUser);
        //Traversing the whole list of Groups to check any other nested Group
        Map<Id,Id> grMap = new Map<Id,Id>();
        for(GroupMember gr : [select id,UserOrGroupId,Groupid from GroupMember where
                (Group.Type = 'Regular' OR Group.Type='Role' OR Group.Type='roleAndSubordinatesInternal')])
        {
            grMap.put(gr.UserOrGroupId,gr.Groupid);
        }
        for(Id i :results)
        {
            if(grMap.containsKey(i))
            {
                results.add(grMap.get(i));
            }
        }

        List<String> perm= new List<String>();
        for(Group g : [select id,DeveloperName from Group where id in:results])
        {
            //system.debug('******' + g);
            perm.add(g.DeveloperName);
        }
        List<B2B2C_PTP_LabelPermission__mdt>  lpList= new List<B2B2C_PTP_LabelPermission__mdt>([select id,B2B2C_Admin_Sync__c,Categories__c,Label from B2B2C_PTP_LabelPermission__mdt where DeveloperName in:perm]);
        Set<Boolean> adSet = new Set<Boolean>();
        if(lpList.size()>0)
        {
        Category='(';
         for(B2B2C_PTP_LabelPermission__mdt p:lpList)
         {
            Category=Category+p.Categories__c.trim().removeEnd(')').removeStart('(')+',';
            adSet.add(p.B2B2C_Admin_Sync__c);         
         }
        Category=Category.removeEnd(',')+')';
        if(adSet.contains(True))
            {
              setAdminSync(True);
            }
        else
            setAdminSync(False);       
        }
        else
        {
            Category='';
            setAdminSync(False);
        }
    }
    

     
        
    
    public B2B2C_TranslationController()
    {
        setCategory();
        if(getCategory()=='' || getCategory()==null)
            setpermission(false);
        else
            setpermission(true);
    }
  

    
   @RemoteAction  
   public static Msg getUpdateLabels()
   {   try{
        message= new Msg();
        setCategory();
        if(getCategory()=='' || getCategory()==null)
            setpermission(false);
         else{   
         setpermission(true); 
         System.Debug(getCategory());
      
         B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
         String username,  password;
         if(janrainSetting != null)
         {
          username = janrainSetting.B2C_PTP_PatchIntegrationUserName__c;
          password = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c;
         }

        String endpointURL='/services/data/v60.0/tooling/query/?q=Select+id,Name,Value,MasterLabel,category+from+CustomLabel+where+category+in'+EncodingUtil.urlEncode(Category,'UTF-8');
      
        HttpRequest req = new HttpRequest();
        req.setHeader('Authorization', 'Bearer ' + LightningLoginFormController.loginIntegrationUser(username ,password));
        req.setHeader('Content-Type', 'application/json');
        String domainUrl=URL.getOrgDomainUrl().toExternalForm();
        system.debug('********domainUrl:'+domainUrl);
        req.setEndpoint(domainUrl+endpointURL);
        req.setMethod('GET');
        string responseBody;
        if(Test.isRunningTest())
             responseBody =B2C_UtilityClass.getupdateLabels();
        else
        {   
         Http h = new Http();
         HttpResponse res = h.send(req);
         responseBody = res.getBody();       
        }     
        CustomLabelWrap LblWrapper = (CustomLabelWrap)System.JSON.deserialize(responseBody,CustomLabelWrap.class);

        Map<String,Object> m = (Map<String,Object>)JSON.deserializeUntyped(responseBody);
        List<Object> a = (List<Object>)m.get('records');
        
        Map<Id,records> actualLabel= new Map<Id,records>();
        Map<String,B2C_PTP_CustomLabel__c> recordLabel= new Map<String,B2C_PTP_CustomLabel__c>();
        
        List<B2C_PTP_CustomLabel__c> insLabel = new List<B2C_PTP_CustomLabel__c>();
        List<B2C_PTP_CustomLabel__c> upLabel = new List<B2C_PTP_CustomLabel__c>();
        List<B2C_PTP_CustomLabel__c> delLabel = new List<B2C_PTP_CustomLabel__c>();

        //Please do not touch this line also make sure to Categories in String Format on Metadata ex: ('example1,'example2')
        List<String> result =Category.trim().removeEnd(')').removeStart('(').remove('\'').split(',');
       if(!result.isEmpty())
       {
       for(B2C_PTP_CustomLabel__c rL:[select Id,Name,shortDescription__c,value__c,categories__c,Label_ID__c from B2C_PTP_CustomLabel__c where categories__c IN :result])
        {
        recordLabel.put(rL.Label_ID__c,rL);
        }
        
       if(Test.isRunningTest())
           LblWrapper.records=B2C_UtilityClass.getrecords();
           
           
        if(LblWrapper.records.size()>0)
        {
        for(records bl:LblWrapper.records)
         { 
        
            //Insert Custom Label in Custom Label Object
            if(recordLabel.get(bl.Id)==null)
             {
                   B2C_PTP_CustomLabel__c ilbl= new B2C_PTP_CustomLabel__c(Name=
                         bl.Name,shortDescription__c=bl.MasterLabel,value__c=bl.Value,categories__c=bl.Category,Label_ID__c=bl.Id);
                         
                   insLabel.add(ilbl);
             }
             
            //Update Custom Label in Custom Label Object    
             if(recordLabel.get(bl.Id)!=null) 
             {  
                  B2C_PTP_CustomLabel__c lbl= new B2C_PTP_CustomLabel__c(Id=recordLabel.get(bl.Id).Id,Name=
                     bl.Name,shortDescription__c=bl.MasterLabel,value__c=bl.Value,categories__c=bl.Category,Label_ID__c=bl.Id);
                           
                  if(recordLabel.get(bl.Id).value__c!=bl.Value)
                   upLabel.add(lbl);
                  if(recordLabel.get(bl.Id).categories__c!=bl.Category && bl.Category.trim()!='' && bl.Category.trim()!=null)
                   upLabel.add(lbl);
                  if(recordLabel.get(bl.Id).Name!=bl.Name)
                   upLabel.add(lbl);
                  if(recordLabel.get(bl.Id).shortDescription__c!=bl.MasterLabel)
                   upLabel.add(lbl);
                  
             }             
          actualLabel.put(bl.Id,bl); 
          
         }
                
         //Delete Custom Label in Custom Label Object
         for(Id ptpLbl:recordLabel.keySet())
         {
         
           records r = new records();
           r=actualLabel.get(recordLabel.get(ptpLbl).Label_ID__c);
           B2C_PTP_CustomLabel__c dlbl= new B2C_PTP_CustomLabel__c(Id=recordLabel.get(ptpLbl).Id);
           if(r==null || r.Category==null || r.Category.trim()=='')
                 delLabel.add(dlbl);
         }
         
         System.Debug('To Delete###:'+delLabel);
         System.Debug('To Insert###:'+insLabel);
         System.Debug('To Update###:'+upLabel);
         
         try{
             if(!insLabel.isEmpty())
             insert insLabel;
             
             if(!upLabel.isEmpty())
             update upLabel;
             
             if(!delLabel.isEmpty())
              delete delLabel;
              
              message.text='Success : Completed !';
              message.succerr=true;
         }
         catch(Exception e)
         {
             System.Debug('Exception '+e+' '+e.getLineNumber());
             message.text='Error : '+e+' '+e.getLineNumber();
             message.succerr=false;
         }
         
         }
        }
         
         }
         }
          catch(Exception e)
         {
             System.Debug('Exception '+e+' '+e.getLineNumber());
             message.text='ERROR : '+e+' '+e.getLineNumber();
             message.succerr=false;
         }
         
  return message;       
   }
    
 
 @RemoteAction
 public static String MasterExportURL()
 {
   return System.Label.B2C_PTP_MasterExport;
 } 
   
 //public void getTranslations(String locale)
 @RemoteAction
 public static List<List<String>> getTranslations1(String locale)
 {   
        setCategory();
        if(getCategory()=='' || getCategory()==null)
            setpermission(false);
        else
        {   
        setpermission(true);
       
       try{
       Map<String,B2C_PTP_CustomLabel__c> recordLabel= new Map<String,B2C_PTP_CustomLabel__c>();
      
      //Please do not touch this line also make sure to Categories in String Format on Metadata ex: ('example1,'example2')
        List<String> result =Category.trim().removeEnd(')').removeStart('(').remove('\'').split(',');
       //System.debug(result);
         
       if(!result.isEmpty())
       {
        tList = new List<List<String>>();
       for(B2C_PTP_CustomLabel__c rL:[select Id,Name,shortDescription__c,value__c,categories__c,Label_ID__c,Filter__c,WhereUsed__c from B2C_PTP_CustomLabel__c where categories__c IN :result])
        {
       if(locale!='en')        
        recordLabel.put(rL.Name,rL);
                 else{
              tsWrap = new String[9];
            for(Integer i=0;i!=9;i++)
             {
            switch on i {
             when 0
             {
             // System.Debug('Label ID '+ptplbl.Id);
              tsWrap.add(i,rL.Id);
             //tsWrap.add(i,String.valueOf(ptplbl.Id));   
             }
             when 1
             {
             tsWrap.add(i,rL.shortDescription__c);
             }
             when 2
             {
             tsWrap.add(i,rL.Name);
             }
             when 3 
             {
                 if(rL.value__c!=''&& rL.value__c!=null)
                  tsWrap.add(i,rL.value__c); 
                 else
                  tsWrap.add(i,'[VALUE MISSING]');
             } 
             when 4
             {
                 if(rL.value__c!=''&& rL.value__c!=null)
                 {
                  tsWrap.add(i,rL.value__c);                              
                 }
                 else
                  tsWrap.add(i,'[TRANSLATION MISSING]');
             }   
             when 5 
             { 
                 if(rL.Filter__c!=''&& rL.Filter__c!=null)       
                  tsWrap.add(i,rL.Filter__c);
                 else
                  tsWrap.add(i,'[BUSINESS CATEGORY1 MISSING]');
             }
             when 6 
             {
                 if(rL.WhereUsed__c!=''&& rL.WhereUsed__c!=null)    
                 tsWrap.add(i,rL.WhereUsed__c);
                 else
                 tsWrap.add(i,'[BUSINESS CATEGORY2 MISSING]');
             }        
             when 7
             {
                if(rL.categories__c!=''&& rL.categories__c!=null)
                  tsWrap.add(i,rL.categories__c); 
                else
                 tsWrap.add(i,'[CATEGORY MISSING]');
             }
              when 8
             {
               
                  tsWrap.add(i,rL.Label_ID__c); 
              
             }
             
            }
            
           
              
             }
            System.Debug('Object: '+tsWrap);
              tList.add(tsWrap);
             
         }
        }
        
        If(locale!='en' || locale!='en_US')
        {
         B2C_JanRainSetting__c janrainSetting = B2C_PTP_UserProfileController.fetchJanrainSetting();
         String username,  password;
         if(janrainSetting != null)
         {
          username = janrainSetting.B2C_PTP_PatchIntegrationUserName__c;
          password = janrainSetting.B2C_PTP_PatchIntegrationUserPwd__c;
          }

        MetadataService.MetadataPort service = new MetadataService.MetadataPort();
        service.SessionHeader = new MetadataService.SessionHeader_element();
      

        service.SessionHeader.sessionId =  LightningLoginFormController.loginIntegrationUser(username ,password);
        MetadataService.Translations translations;
        
        if(Test.isRunningTest())
        {
            
         translations= B2C_UtilityClass.getTranslationMeta()[0];
        }
        else
        { translations =
           (MetadataService.Translations) service.readMetadata('Translations',new String[] { locale }).getRecords()[0];
          }
        //System.Debug(translations);
      
        for(MetadataService.CustomLabelTranslation cTL:translations.customLabels)
       {
            if(recordLabel.get(cTL.name)!=null)
            { 
            B2C_PTP_CustomLabel__c ptplbl = new  B2C_PTP_CustomLabel__c();
             ptplbl=recordLabel.get(cTL.name);
             tsWrap = new String[9];
             System.Debug('Label '+ptplbl);
             
             for(Integer i=0;i!=9;i++)
             {
            switch on i {
             when 0
             {
              System.Debug('Label ID '+ptplbl.Id);
              tsWrap[i]=String.valueOf(ptplbl.Id);
             //tsWrap.add(i,String.valueOf(ptplbl.Id));   
             }
             when 1
             {
             tsWrap.add(i,ptplbl.shortDescription__c);
             }
             when 2
             {
             tsWrap.add(i,ptplbl.Name);
             }
             when 3 
             {
                 if(ptplbl.value__c!=''&& ptplbl.value__c!=null)
                  tsWrap.add(i,ptplbl.value__c); 
                 else
                  tsWrap.add(i,'[VALUE MISSING]');
             } 
             when 4
             {
                 if(cTL.label!=''&& cTL.label!=null)
                 tsWrap.add(i,cTL.label); 
                 else
                  tsWrap.add(i,'[TRANSLATION MISSING]');
             }   
             when 5 
             { 
                 if(ptplbl.Filter__c!=''&& ptplbl.Filter__c!=null)       
                  tsWrap.add(i,ptplbl.Filter__c);
                 else
                  tsWrap.add(i,'[BUSINESS CATEGORY1 MISSING]');
             }
             when 6 
             {
                 if(ptplbl.WhereUsed__c!=''&& ptplbl.WhereUsed__c!=null)    
                 tsWrap.add(i,ptplbl.WhereUsed__c);
                 else
                 tsWrap.add(i,'[BUSINESS CATEGORY2 MISSING]');
             }        
             when 7
             {
                if(ptplbl.categories__c!=''&& ptplbl.categories__c!=null)
                  tsWrap.add(i,ptplbl.categories__c); 
                else
                 tsWrap.add(i,'[CATEGORY MISSING]');
             }
              when 8
             {
               
                  tsWrap.add(i,ptplbl.Label_ID__c); 
              
             }
             
            }
            
           
              
             }
            System.Debug('Object: '+tsWrap);
              tList.add(tsWrap);
            }
            
       }   
       translations=null;
       }
       recordLabel=null;
      
       
            
      }
      }catch(Exception e)
      {
        System.debug(e+' '+e.getLineNumber());
 
      
      }
     }
           System.Debug('LIST '+ tList);
     return tList;
 }
 
 
        
public class CustomLabelWrap {
    //variables to parse customlabel json response
    public Integer size;
    public Integer totalSize;
    public boolean done;
    public String nextRecordsUrl;   
    public String queryLocator; 
    public String entityTypeName;   
    public List<records> records;
}

public class Msg {
        public String text{get; set;} 
        public boolean succerr{get; set;} 
}
        

public class records {
        public String Id;   
        public String Name; 
        public String Value;    
        public String Category;
        public String MasterLabel;
    }
}