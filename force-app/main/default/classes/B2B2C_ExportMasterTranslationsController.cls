public class B2B2C_ExportMasterTranslationsController{
    
    public static  String Category{get;set;}
    public static  String locale{get;set;}
    

    
    public void setlocale(String loc) {
        locale=loc;
    } 
    
    public static List<CustomTransaltionWrap> trWrapList{get;set;}
          
    public String getCategory() {
        return Category;
    }
    
    @testVisible
    public void setCategory() {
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
        
        @testVisible List<B2B2C_PTP_LabelPermission__mdt>  lpList= new List<B2B2C_PTP_LabelPermission__mdt>([select id,B2B2C_Admin_Sync__c,Categories__c,Label from B2B2C_PTP_LabelPermission__mdt where DeveloperName in:perm]);
        if(lpList.size()>0)
        {
        Category='(';
         for(B2B2C_PTP_LabelPermission__mdt p:lpList)
         {
            Category=Category+p.Categories__c.trim().removeEnd(')').removeStart('(')+',';
         }
        Category=Category.removeEnd(',')+')';
        }
        else
        {
            Category='';
        }
    }
   
    public B2B2C_ExportMasterTranslationsController(){
        // Here I added limit 10, you can add filter criteria which you want
        System.debug(System.currentPagereference().getParameters().get('lang'));
        if(System.currentPagereference().getParameters().get('lang')!=null)
        {
        getTranslations(System.currentPagereference().getParameters().get('lang'));
        setlocale(System.currentPagereference().getParameters().get('lang')); 
        
        }
      
    }
    
     public void getTranslations(String locale)
 {   
        setCategory();
        if(getCategory()!='' || getCategory()!=null)
        {   
       
       try{
       Map<String,B2C_PTP_CustomLabel__c> recordLabel= new Map<String,B2C_PTP_CustomLabel__c>();
      
      //Please do not touch this line also make sure to Categories in String Format on Metadata ex: ('example1,'example2')
        List<String> result =Category.trim().removeEnd(')').removeStart('(').remove('\'').split(',');
                    
       if(!result.isEmpty())
       {
       for(B2C_PTP_CustomLabel__c rL:[select Id,Name,shortDescription__c,value__c,categories__c,Label_ID__c,Filter__c,WhereUsed__c from B2C_PTP_CustomLabel__c where categories__c IN :result])
        {
        recordLabel.put(rL.Name,rL);
        }
        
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
        {
           translations =
           (MetadataService.Translations) service.readMetadata('Translations',new String[] { locale }).getRecords()[0];
        }
        trWrapList = new List<CustomTransaltionWrap>();
        for(MetadataService.CustomLabelTranslation cTL:translations.customLabels)
       {
            if(recordLabel.get(cTL.name)!=null)
            { 
            B2C_PTP_CustomLabel__c ptplbl = new  B2C_PTP_CustomLabel__c();
             ptplbl=recordLabel.get(cTL.name);
             CustomTransaltionWrap tWrap = new CustomTransaltionWrap();
             tWrap.Id=ptplbl.Id;   
             tWrap.Name=ptplbl.Name;
             tWrap.Value=ptplbl.value__c; 
             if(ptplbl.Filter__c!=null && ptplbl.Filter__c!='')
              tWrap.BusinessCategory1=ptplbl.Filter__c;
             else
                tWrap.BusinessCategory1='[BUSINESS CATEGORY MISSING]' ; 
             if(ptplbl.WhereUsed__c!=null && ptplbl.WhereUsed__c!='') 
             tWrap.BusinessCategory2=ptplbl.WhereUsed__c;
             else
               tWrap.BusinessCategory2= '[BUSINESS CATEGORY MISSING]'; 
             tWrap.MasterLabel=ptplbl.shortDescription__c;
             if(locale=='en'|| locale=='en_US')
             {
              tWrap.Translation=ptplbl.value__c;
             }
             else
             {
             if(cTL.label!=''&& cTL.label!=null)
              tWrap.Translation=cTL.label; 
             else
              tWrap.Translation='[TRANSLATION MISSING]';
             }            
              trWrapList.add(tWrap);
          
            }           
       }   
       translations=null;
       recordLabel=null;            
      }
      }catch(Exception e)
      {
        System.debug(e+' '+e.getLineNumber());
 
      
      }
     }
   
 }
 

    
public  class CustomTransaltionWrap {
    //variables to parse customlabel json response
       public String Id{get; set;}   
       public String Name{get; set;} 
       public String Value{get; set;}    
       public String BusinessCategory1{get; set;}
       public String BusinessCategory2{get; set;}
       public String MasterLabel{get; set;}
       public String Translation{get; set;}
         
} 

}