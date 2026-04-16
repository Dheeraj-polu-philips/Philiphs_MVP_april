/**
@Classname :       B2C_QnRValidation
@Description :     This class is written to validate if QnR coding is required while closing the case.
@Author:           Anjali Shukla
@Last Modified:    30/06/2017

Modifiedby Vedha 
US 2962569 To skip Validation for Bot closing cases.
Bug-3037742 SOQL Row Limit 50001 error
**/
public inherited sharing class B2C_QnRValidation {
    /**
@Description: Shows error while closing the case if QnR coding is required for the case
@Param :      List of Product Cases being updated or inserted(Trigger.new).
@Return:      Void.
**/
    public static void showQnRError(List<Case> newTriggerList) {
        
        Set<ID> prodId = new Set<Id>();
        Set<String> countryList = new Set<String>();
        Set<String> reasonList = new Set<String>();
        Set<string> prodSubCategoryCodes = new Set<String>();
        Set<string> magCodes = new Set<String>();
        Set<string> caseReasonsList = new Set<String>(); 
        Set<string> caseCountriesList = new Set<String>(); 
        String caseOrigin;
        //Commenting due to Automated process user issue
        //User u = B2C_UserDAO.getcurrentuser();
        
        //Added by Anshuman for Warranty claim checkNOV 25
        for(case caseList : newTriggerList)
            {
                caseOrigin=caseList.Origin;
                
            }
        String profileName;
        if(UserInfo.getUserId() != null){
            
            Id currrentUserId = UserInfo.getUserId();
            system.debug('name'+UserInfo.getName());
            system.debug('id'+UserInfo.getUserId());
            if(UserInfo.getName() == 'Automated Process' || UserInfo.getName() == 'Platform Integration User'){
                profileName = 'System Administrator';
            }else{
                User currentUser = [SELECT id, Name, Profile.name From User WHERE Id =: currrentUserId];
                profileName = currentUser.Profile.name;
            }
        }
        if(profileName != 'Integration Agent' || caseOrigin=='Warranty Claim')
            
        {
            
            List<B2C_CountrySettings__c> countryDetails = B2C_CountrySettings__c.getAll().values();
            for(B2C_CountrySettings__c country : countryDetails)
            {
                if(country.QnR_enabled__c == true)
                    countryList.add(country.name);   
            }
            
            List<B2C_Case_Reason_QnR__c> reasonDetails = B2C_Case_Reason_QnR__c.getAll().values();
            if(reasonDetails != null && reasonDetails.size()>0 )
            {
                for(B2C_Case_Reason_QnR__c reason : reasonDetails)
                {
                    reasonList.add(reason.Case_Reason__c);
                }
            }
            
            //Add the product Ids in the set 
            for(case caseList : newTriggerList)
            {
                prodId.add(caseList.Product__c);
                caseReasonsList.add(caseList.Case_Reason__c);
                caseCountriesList.add(caseList.country__c);
            }
            
            Boolean countryFlag = false;
            Boolean prodSubCategoryFlag = false;
            Boolean caseReasonFlag = False;
            Boolean magCodeFlag = False;//added for MAG Code change : Anustup
            for(String countryVar : caseCountriesList)
            {
                if(countryList.contains(countryVar) )
                    countryFlag = True;
            }
            for(String reasonVar : caseReasonsList)
            {
                if(reasonList.contains(reasonVar) )
                    caseReasonFlag = True;
            }
            if(prodSubCategoryCodes.size()>0 )
                prodSubCategoryFlag = True;
            //Added for MAG Code change : Anustup
            if(magCodes.size()>0)
                magCodeFlag = True;
        
            // Validating for the QnR conditions
            for(case caseLoopVar:newTriggerList) {                
                if((countryList.contains(caseLoopVar.country__c)) && (reasonList.contains(caseLoopVar.Case_Reason__c)))
                {
                    //code modified for MAG implementation
                    caseLoopVar.Symptom_code_required__c = True; 
                    //2962569 Modifiedby Vedha ---> To skip Validation for Bot closing cases.
                    if((caseLoopVar.Status == 'Closed') && (caseLoopVar.Symptom_Code_3__c == null) && (UserInfo.getName() != 'Automated Process' && UserInfo.getName() != 'Platform Integration User' ) ){    
                        
                        caseLoopVar.addError(Label.B2C_Symptom_code_error);
                    }
                    //do not delete
                    /*  if(productMap.size()>0) {
                    Product2 p = productMap.get(caseLoopVar.Product__c);
                    
                    if(p.Product_Type__c != p.Category__c && p.Product_Type__c != p.SubCategory__c && p.Product_Type__c != p.Group__c && prodCategory.contains(p.SubCategory_Code__c))
                    {
                    System.debug('In correct condition');
                    
                    caseLoopVar.Symptom_code_required__c = True;
                    
                    if((caseLoopVar.Status == 'Closed') && (caseLoopVar.Symptom_Code_3__c == null)){ 
                    
                    caseLoopVar.addError(Label.B2C_Symptom_code_error);
                    }
                    } 
                    else{
                    System.debug('In false1 condition'); 
                    caseLoopVar.Symptom_code_required__c = false;
                    
                    }
                    }
                    else
                    caseLoopVar.Symptom_code_required__c = false;*/
                }                
                else{                    
                    caseLoopVar.Symptom_code_required__c = false;
                }                
            }
        }
    }
}