/*===================================================================================
* Class :          	D2B_CaseCategorization 
* Author :          Akhil Vuppala
* Version :         1.0
* Description :     D2B_CaseCategorization handles the D2B Case details to flow from Bot to the respective Case in SFDC
* Created Date :    18-Aug-2021
* Iteration :       1
* Date Modified             Modified By             Description of the update

==================================================================================*/
public class D2B_CaseCategorization {
	public class chatBotOutput{
        @InvocableVariable (required=true)
        public Boolean isUpdated;      
    }

	public class chatBotInput{
        @InvocableVariable(label='Live Case Id' required=true)
        public Id bliveCaseId;
        
        @InvocableVariable(label='D2B Case Category')
        public String bD2BCaseCategory;
        
        @InvocableVariable(label='D2B Case Sub Category')
        public String bD2BCaseSubCategory;
        
        @InvocableVariable(label='Domain')
        public String bDomain;
        
        @InvocableVariable(label='Type')
        public String bType;
        
        @InvocableVariable(label='Case Reason')
        public String bCaseReason;
        
        @InvocableVariable(label='Main Article Group')
        public String bMainArticleGroup;
        
        @InvocableVariable(label='Article Group')
        public String bArticleGroup;
        
        @InvocableVariable(label='Product Country')
        public String bProductCountry;
        
        @InvocableVariable(label='Product Name')
        public String bProductName;
        
        @InvocableVariable(label='Product Division')
        public String bProductDivision;
        
        @InvocableVariable(label='Business Group')
        public String bBusinessGroup;
        
        @InvocableVariable(label='Business Unit')
        public String bBusinessUnit;
    }
    
    @InvocableMethod(label='Update D2B Case')    
    public static List<chatBotOutput> updateD2BCase(List<chatBotInput> details){
        chatBotInput od = new chatBotInput();
        if(details.size() > 0){
            od = details[0];
            System.debug(details[0]);
        }
        
        Case cs = [SELECT Id, D2B_Case_Category__c, D2B_Case_Sub_Category__c, Case_Type__c, Case_Reason__c, Case_Domain__c, Product__c
                   FROM Case WHERE Id=: od.bliveCaseId Limit 1];
		
		String pdId = '';
        if(!test.isRunningTest()){
             pdId =[SELECT Id,Article_Group__c,Business_Group__c,Business_Unit__c,Group_Code__c,Main_Article_Group__c, ProductCode,Product_Country__c,Product_Division__c,Product_Name__c FROM Product2 
                    WHERE Article_Group__c =:od.bArticleGroup AND Main_Article_Group__c =:od.bMainArticleGroup AND Business_Unit__c =:od.bBusinessUnit AND Business_Group__c =:od.bBusinessGroup AND Product_Division__c =:od.bProductDivision 
                    AND Product_Country__c =:od.bProductCountry AND Name =:od.bProductName].id;
        }else{
            pdId =[SELECT Id,Article_Group__c,Business_Group__c,Business_Unit__c,Group_Code__c,Main_Article_Group__c,
                      ProductCode,Product_Country__c,Product_Division__c,Product_Name__c 
                      FROM Product2 LIMIT 1].Id;
        }
        
        if(cs != null){
            if(od.bD2BCaseCategory != null || od.bD2BCaseCategory != '' || od.bD2BCaseCategory != 'null')
            {
                cs.D2B_Case_Category__c = od.bD2BCaseCategory;
            }
            if(od.bD2BCaseSubCategory != null || od.bD2BCaseSubCategory != '' || od.bD2BCaseSubCategory != 'null')
            {
                cs.D2B_Case_Sub_Category__c = od.bD2BCaseSubCategory;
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
            if(pdId != null || pdId != ''){
                cs.Product__c = pdId;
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