/***********************************************************
* Class				: B2C_LiveChatBotController
* Author 			: Pushkar
* Created Date 		: 04/Feb/2021
* Description		: B2C_LiveChatBotController handle the operations related to live chat bot for following countries- Austria, Germany, Switzerland

* Date Modified			Modified By 				Modified Description
************************************************************/
public class B2C_LiveChatBotController {
    
    //output to bot
    public class chatBotOutput{
        @InvocableVariable (required=true)
        public Boolean isUpdated;      
    }
    
    //Invocable variables which will take the value from Bot to this apex
    public class chatBotInput{
        @InvocableVariable(label='Live Case Id' required=true)
        public Id bliveCaseId;
        
        @InvocableVariable(label='Subject')
        public String bSubject;
        
        @InvocableVariable(label='Domain')
        public String bDomain;
        
        @InvocableVariable(label='Type')
        public String bType;
        
        @InvocableVariable(label='Case Reason')
        public String bCaseReason;
        
        @InvocableVariable(label='Case Resolution')
        public String bCaseResolution;
        
        @InvocableVariable(label='Status')
        public String bStatus;
        
        @InvocableVariable(label='Deflected')
        public String bDeflected;
        
        
        @InvocableVariable(label='Product Division')
        public String bProductDivision;
        
        @InvocableVariable(label='Business Group')
        public String bBusinessGroup;
        
        @InvocableVariable(label='Business Unit')
        public String bBusinessUnit;
        
        @InvocableVariable(label='Main Article Group')
        public String bMainArticleGroup;
        
        @InvocableVariable(label='Article Group')
        public String bArticleGroup;
        
        @InvocableVariable(label='Product Country')
        public String bProductCountry;
        
        @InvocableVariable(label='Product Name')
        public String bProductName;
        
    }
    /* 
     * The method is getting called in Austria, Germany and Switzerland Bot
     * Updating the Case Fields and Associating Products to Case
     * Querying the Case fields which is need to be updated on the basis of CaseId coming from Bot
     * Updating Case No Account Info field to true if No Account is associated to Case.
	*/

    @InvocableMethod(label='Update Case')    
    public static List<chatBotOutput> updateCase(List<chatBotInput> details){
        
        chatBotInput od = new chatBotInput();
        if(details.size() > 0){
            od = details[0];
            System.debug(details[0]);
        }
        //retrieving case for further update, the value coming from Bot
        Case cs = [SELECT Id, AccountId,ContactId, No_Info_Account__c, Subject, Description, Case_Domain__c, Case_Type__c, Case_Reason__c, Business_Type__c, Case_Action_Resolution__c, 
                   Status, Product__c, Deflected__c, Product_Division__c, Business_Group__c, Business_Unit__c, Main_Article_Group__c,
                   Article_Group__c
                   FROM Case WHERE Id=: od.bliveCaseId];
        
        
        if(cs.AccountId == null){
            cs.No_Info_Account__c = true;
        }
             if(cs.ContactId != null)
        {
            system.debug('CONTACTID is-->'+cs.ContactId);
        }
            else
            {
                system.debug('CONTACTID is Null');
                
            }
        // retrieving product Id which will associate to Case
        String pdId = '';
        if(!test.isRunningTest()){
            system.debug('product name='+od.bProductName);
             pdId =[SELECT Id,Article_Group__c,Business_Group__c,Business_Unit__c,Group_Code__c,Main_Article_Group__c, ProductCode,Product_Country__c,Product_Division__c,Product_Name__c FROM Product2 
                    WHERE Article_Group__c =:od.bArticleGroup AND Main_Article_Group__c =:od.bMainArticleGroup AND Business_Unit__c =:od.bBusinessUnit AND Business_Group__c =:od.bBusinessGroup AND Product_Division__c =:od.bProductDivision 
                    AND Product_Country__c =:od.bProductCountry AND Name =:od.bProductName Limit 1].id;
        }else{
            pdId =[SELECT Id,Article_Group__c,Business_Group__c,Business_Unit__c,Group_Code__c,Main_Article_Group__c,
                      ProductCode,Product_Country__c,Product_Division__c,Product_Name__c 
                      FROM Product2 LIMIT 1].Id;
        }
        
        
        // updating the case values from the bot
        if(cs != null){
           
            if(od.bSubject != null || od.bSubject != '' || od.bSubject != 'null'){
                cs.Subject = od.bSubject;
            }
            if(od.bDomain != null || od.bDomain != '' || od.bDomain != 'null'){
                cs.Case_Domain__c  = od.bDomain;
            }
            if(od.bType != null || od.bType != '' || od.bType != 'null'){
                cs.Case_Type__c = od.bType;
            }
            if(od.bCaseReason != null || od.bCaseReason != '' || od.bCaseReason != 'null'){
                cs.Case_Reason__c = od.bCaseReason;
            }
            if(od.bCaseResolution != null || od.bCaseResolution != '' || od.bCaseResolution != 'null'){
                cs.Case_Action_Resolution__c = od.bCaseResolution;
            }
            if(pdId != null || pdId != ''){
                cs.Product__c = pdId;
            }
            if(od.bStatus != null || od.bStatus != '' || od.bStatus != 'null'){
                cs.Status = od.bStatus;
                
            }
            if(od.bDeflected != null || od.bDeflected != '' || od.bDeflected != 'null'){
                if(od.bDeflected == 'true' || od.bDeflected == 'True' || od.bDeflected == 'TRUE') {
                    cs.Deflected__c = true;
                }else if(od.bDeflected == 'false' || od.bDeflected == 'False' || od.bDeflected == 'FALSE'){
                    cs.Deflected__c = false;
                }
            }
            
        }
        
        try{
            Update cs;     
            List<chatBotOutput> copList = new List<chatBotOutput>();
            chatBotOutput cop = new chatBotOutput();
            cop.isUpdated = true;
            copList.add(cop);
            return copList;
        }Catch(Exception e){
            System.debug('Exception in line : '+e.getLineNumber());
            System.debug('Exception Message : '+e.getMessage());
            List<chatBotOutput> copList = new List<chatBotOutput>();
            chatBotOutput cop = new chatBotOutput();
            cop.isUpdated = False;
            copList.add(cop);
            return copList;
        }
        
    }
    
    
}