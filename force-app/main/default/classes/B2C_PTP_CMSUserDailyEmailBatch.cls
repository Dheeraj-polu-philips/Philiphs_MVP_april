/**
@Classname :       B2C_KM_ArticleExportBatch
@Description :     This class is written to generate the XML of Articles.
@Author:           Chiranjeeb
@Last Modified:    2/12/2015
**/
global class B2C_PTP_CMSUserDailyEmailBatch implements Schedulable,Database.Batchable<sObject> 
{
    global List<User> start(Database.BatchableContext BC) 
    {
        Set<String> PublicGroupNameSet = new Set<String>();
        Set<Id> UserId = new Set<Id>();
        Set<Id> PTestId = new Set<Id>();
        Set<String> PTCountryCode = new Set<String>();
        
        List<Product_Test__c> lstProductTest = [Select Id,Name,Product_Country__c from Product_Test__c where Status__c !='Closed'];
        for(Product_Test__c pro : lstProductTest)
        {
          PTestId.add(pro.Id);
          PTCountryCode.add(pro.Product_Country__c);
        }
        List<Locale__c> listLocale =[SELECT Loacle_Id__c,Country_Code__c,PTP_Public_Group_Name__c FROM Locale__c WHERE PTP_Enabled__c=:True and Country_Code__c In: PTCountryCode];
        for(Locale__c loc: listLocale )
        {
          PublicGroupNameSet.add(loc.PTP_Public_Group_Name__c);
            
        }
        list<GroupMember> listGroupIdAndNames = [SELECT GroupId,Group.Name,UserOrGroupId  FROM GroupMember WHERE Group.Name IN: PublicGroupNameSet];
        for(GroupMember groupalias : listGroupIdAndNames)
        {
          UserId.add(groupalias.UserOrGroupId);
            
        }
        
        List<User> LstUser = [Select Id,name,Email,FirstName from User where Id in: UserId];
        system.debug('USer is-->'+LstUser);
        return LstUser ;
        // Map of CountryCode and List of User
    }  
    
    //Batch Scheduler Execute Method
      global void execute(SchedulableContext SC)
    {
     
    }
    
    //Execute method 
    global void execute(Database.BatchableContext BC, List<User> scope) 
    {
     //List<String> toaddress= new list<String>();
     if(scope.size()>0 && !scope.IsEmpty())
     {
      List<Messaging.SingleEmailMessage> Lstmails = new List<Messaging.SingleEmailMessage>();
        Map<Id,Integer> MapofPTandCount = new Map<Id,Integer>();
        Map<Id,Double> MapofReviewCount = new Map<Id,Double>();
        List<Product_Test_Registration__c> LstProductTestRegistration = [Select Id,Product_Test__c,Name,Number_of_Reviews_Given__c from Product_Test_Registration__c where CreatedDate= today];
        List<Product_Test_Registration__c> LstUpdatedProductTestRegistration = [Select Id,Product_Test__c,Name,Number_of_Reviews_Given__c from Product_Test_Registration__c where LastModifiedDate= today];
        for(Product_Test_Registration__c pro: LstProductTestRegistration )
        {
            
            Integer count=0;
            if(MapofPTandCount.containskey(pro.Product_Test__c))
            {
                
                count = MapofPTandCount.get(pro.Product_Test__c);
                MapofPTandCount.remove(pro.Product_Test__c);
                count=count+1;
                MapofPTandCount.put(pro.Product_Test__c,count);
            }
            else
            {
                count=count+1;
                MapofPTandCount.put(pro.Product_Test__c,count);
            }    
            
        }
        for(Product_Test_Registration__c pro: LstUpdatedProductTestRegistration )
        {
          Double reviewcount=0;
            if(MapofReviewCount.containskey(pro.Product_Test__c))
            {
                
                reviewcount = MapofReviewCount.get(pro.Product_Test__c);
                MapofReviewCount.remove(pro.Product_Test__c);
                reviewcount=reviewcount+pro.Number_of_Reviews_Given__c;
                MapofReviewCount.put(pro.Product_Test__c,reviewcount);
            }
            else
            {
                reviewcount=reviewcount+pro.Number_of_Reviews_Given__c;
                MapofReviewCount.put(pro.Product_Test__c,reviewcount);
            }    
          
        }
       String baseUrl = System.URL.getSalesforceBaseUrl().toExternalForm();
       for(User objalias : scope)
       {
        List<Product_Test__c> LstProdTest = new List<Product_Test__c>();
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage() ;
        B2C_ProductTestEnlistmentandReview classalias = new B2C_ProductTestEnlistmentandReview();
        LstProdTest = classalias.Getdata(objalias);
        String html='';
        html=Label.B2C_PTP_Email_Header+Label.B2C_PTP_Email_Header1;
        html=html+ objalias.FirstName +Label.B2C_PTP_LandingPage3;
        system.debug('User-->'+objalias);
        system.debug('TESTS-->'+LstProdTest );
        for(Product_Test__c pro: LstProdTest )
        {
          Integer regcount = MapofPTandCount.get(pro.Id);
          
          if(regcount!=Null)
          {
          html=html+'<ul style="margin-top:14pt;margin-bottom:14pt;"><li style="padding-bottom:6px;"><b>'+pro.Name+'&nbsp;'+pro.Product_Country__c+'&nbsp;('+regcount+')</b><br /><a href="'+baseUrl+'/'+pro.Id+'" target="_blank">view new enlistments</a></li> </ul>';
          }
        }
          html='</td></tr>'+html+Label.B2C_PTP_Email_Header3_1;
        for(Product_Test__c pro: LstProdTest)
        {
         Double revcount = MapofReviewCount.get(pro.Id);
         if(revcount!=Null)
         {
         html=html+'<ul style="margin-top:14pt;margin-bottom:14pt;"><li style="padding-bottom:6px;"><b>'+pro.Name+'&nbsp;'+pro.Product_Country__c+'&nbsp;('+Integer.ValueOf(revcount)+')</b><br /><a href="'+baseUrl+'/'+pro.Id+'"target="_blank">view new reviews</a></li> </ul>';
         }
        }
        html=html+Label.B2C_PTP_Email_Header4+Label.B2C_PTP_Email_Header5+Label.B2C_PTP_Email_Header6+Label.B2C_PTP_Email_Header7+Label.B2C_PTP_Email_Header8+Label.B2C_PTP_Email_Header9+Label.B2C_PTP_Email_Header10+Label.B2C_PTP_Email_Header11+Label.B2C_PTP_Email_Header12+Label.B2C_PTP_Email_Header13;
        mail.setHTMLBody(html);
        mail.SetSubject('Product Test Update');
        
        //mail.setTemplateId('00Xm0000000Dv4f');
        mail.setTargetObjectId(objalias.Id);
        mail.saveAsActivity =False;      
        Lstmails.add(mail);           
       }
        Messaging.sendEmail(Lstmails);
       system.debug('MAIL*****'+Lstmails);
          
                  
       }
       //mail.setOrgWideEmailAddressId('0D290000000GnPg');
    
    }   
    //Finish method  
    global void finish(Database.BatchableContext BC) 
    {
     
    }
}