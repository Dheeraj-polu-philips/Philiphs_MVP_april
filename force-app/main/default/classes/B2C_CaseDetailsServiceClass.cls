/***************************************************************************************************************************
Name: B2C_CaseDetailsServiceClass
Copyright © Philips
============================================================================================================================
Purpose: This class get the case field API names from field sets and return to LWC component. so that in LWC fields can
be displayed dynamically.
============================================================================================================================
Test Class:  B2C_CaseDetailsServiceClass_Test 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0 		Naresh Chenikkayala		15/Feb/2024      This class get the case field API names and retrun to LWC component.
@Modified by Shanvi Kayal           04 Aug 2025        US3874109 & US3776713: Tech Apexguru major issue fixes.

***************************************************************************************************************************/

public without sharing class B2C_CaseDetailsServiceClass {
    
    @AuraEnabled(cacheable=true)
    public static CaseSectionDetailsWrapper getCaseFieldApiNames(String sObjectName , String currentPath) {             
        
        List<FieldsMap> detailAPIFields = new List<FieldsMap>();
        List<FieldsMap> hybrisAPIFields = new List<FieldsMap>();
        List<FieldsMap> symptomAPIFields = new List<FieldsMap>();
        List<FieldsMap> ifuAPIFields = new List<FieldsMap>();
        
        List<FieldsMap> prodInfoAPIFields = new List<FieldsMap>();        
        List<FieldsMap> supportAPIFields = new List<FieldsMap>();
        List<FieldsMap> prodFinicialAPIFields = new List<FieldsMap>();

        List<FieldsMap> woInfoAPIFields = new List<FieldsMap>();
        List<FieldsMap> woSettlementAPIFields = new List<FieldsMap>();
        List<FieldsMap> replaceAPIFields = new List<FieldsMap>();
        
        List<FieldsMap> sysInfoAPIFields = new List<FieldsMap>();
        map<String , Boolean> editableFieldsMap = new map<String , Boolean>();

        //Below loop will store the all the case field have read access for the current user.
        //US3776713Replaced heavy Schema.getGlobalDescribe call with efficient direct sObjectType or dynamic Type.forName retrieval for better performance.-Shanvi 
        SObjectType sObjectType = Case.sObjectType;
        for (SObjectField field : sObjectType.getDescribe().fields.getMap().values()){
            if (field.getDescribe().isAccessible()){                                           
                editableFieldsMap.put(field.getDescribe().getName() ,field.getDescribe().isUpdateable() );
            }                            
        }

        map<String , String> lookupFieldLabel = new map<String , String>();

        // while using lookup field api names in Lighting record view form labels are not returning correctly ex. Account name showing as "Account ID", so we storing lookup labels.
        
        for (FieldDefinition p:[SELECT EntityDefinition.QualifiedApiName,FieldDefinition.DataType,FieldDefinition.Label,FieldDefinition.QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName IN ('Case') limit 200 ]){
            lookupFieldLabel.put( p.QualifiedApiName , p.Label);
        }

        for (FieldDefinition p:[SELECT EntityDefinition.QualifiedApiName,FieldDefinition.DataType,FieldDefinition.Label,FieldDefinition.QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName IN ('Case') and QualifiedApiName  not in :lookupFieldLabel.keyset()    limit 200 ]){
            lookupFieldLabel.put( p.QualifiedApiName , p.Label);
        }

        for (FieldDefinition p:[SELECT EntityDefinition.QualifiedApiName,FieldDefinition.DataType,FieldDefinition.Label,FieldDefinition.QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName IN ('Case') and QualifiedApiName  not in :lookupFieldLabel.keyset()    limit 200 ]){
            lookupFieldLabel.put( p.QualifiedApiName , p.Label);
        }
        


        /*
        for (FieldDefinition p:[SELECT EntityDefinition.QualifiedApiName,FieldDefinition.DataType,FieldDefinition.Label,FieldDefinition.QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName IN ('Case') and  FieldDefinition.DataType like '%Lookup%'  limit 200 ]){
            lookupFieldLabel.put( p.QualifiedApiName , p.Label);
        }

        for (FieldDefinition p:[SELECT EntityDefinition.QualifiedApiName,FieldDefinition.DataType,FieldDefinition.Label,FieldDefinition.QualifiedApiName FROM FieldDefinition WHERE EntityDefinition.QualifiedApiName IN ('Case') and  QualifiedApiName in ('SuppliedPhone' , 'SuppliedName' , 'SuppliedEmail' , 'SuppliedCompany')  limit 200 ]){
            lookupFieldLabel.put( p.QualifiedApiName , p.Label);
        }
        
        */

        
        if ( currentPath == 'Details') {
            detailAPIFields = readFieldSet(sObjectName, 'B2C_Details', editableFieldsMap,lookupFieldLabel);            
            symptomAPIFields = readFieldSet(sObjectName, 'B2C_Sympt', editableFieldsMap,lookupFieldLabel);
            ifuAPIFields = readFieldSet(sObjectName, 'B2C_IFU_Details', editableFieldsMap,lookupFieldLabel);
        }

        if ( currentPath == 'Hybris') {            
            hybrisAPIFields = readFieldSet(sObjectName, 'B2C_HybrisOrder',editableFieldsMap,lookupFieldLabel);            
        }

        if ( currentPath == 'Product') {
            prodInfoAPIFields = readFieldSet(sObjectName, 'B2C_ProdInfo',editableFieldsMap,lookupFieldLabel);
            supportAPIFields = readFieldSet(sObjectName, 'B2C_SuppDetails',editableFieldsMap,lookupFieldLabel);
            prodFinicialAPIFields = readFieldSet(sObjectName, 'B2C_Prod_Finicial',editableFieldsMap,lookupFieldLabel);
            
        }

        if ( currentPath == 'WO') {
            woInfoAPIFields = readFieldSet(sObjectName, 'B2C_WOInfo',editableFieldsMap,lookupFieldLabel);
            woSettlementAPIFields = readFieldSet(sObjectName, 'B2C_WOSettlement_Info',editableFieldsMap,lookupFieldLabel);
            replaceAPIFields = readFieldSet(sObjectName, 'B2C_RO_Info',editableFieldsMap,lookupFieldLabel);
        }
        
        if ( currentPath == 'WrapUp') {
            sysInfoAPIFields = readFieldSet(sObjectName, 'B2C_Wrap_Up',editableFieldsMap,lookupFieldLabel);
        }
  
        
        CaseSectionDetailsWrapper casewrapData = new CaseSectionDetailsWrapper();
        casewrapData.detailAPIFields = detailAPIFields;
        casewrapData.hybrisAPIFields = hybrisAPIFields;
        casewrapData.symptomAPIFields = symptomAPIFields;
        casewrapData.ifuAPIFields = ifuAPIFields;
        casewrapData.prodInfoAPIFields = prodInfoAPIFields;
        casewrapData.supportAPIFields = supportAPIFields;        
        casewrapData.prodFinicialAPIFields = prodFinicialAPIFields;
        
        casewrapData.woInfoAPIFields = woInfoAPIFields;
        casewrapData.woSettlementAPIFields = woSettlementAPIFields;
        casewrapData.replaceAPIFields = replaceAPIFields;

        casewrapData.sysInfoAPIFields = sysInfoAPIFields;
        return casewrapData;
              
    }
    

    //this method will return wrapper that have having field details like Api name , Label , Iseditable.
    public static List<FieldsMap> readFieldSet(String sObjectName , String fieldSetName , map<string,Boolean> mapFields , map<string , String> maplookupFields  ){        
        List<FieldsMap> fieldsMaping = new List<FieldsMap>();
        // US3874109 Replaced static globalDescribe lookup with dynamic SObjectType retrieval using Type.forName for better runtime flexibility -Shanvi Kayal
		Schema.SObjectType sObjectTypeObj = ((SObject)Type.forName(sObjectName).newInstance()).getSObjectType();        
        Schema.DescribeSObjectResult describeSObjectResultObj = sObjectTypeObj.getDescribe();     
        
        Schema.FieldSet fieldSetObj = describeSObjectResultObj.FieldSets.getMap().get(fieldSetName);
        List<Schema.FieldSetMember> fieldSetMemberList =  fieldSetObj.getFields();        
        for(Schema.FieldSetMember fieldSetMemberObj : fieldSetMemberList)
        {
            
            if (mapFields.containsKey(fieldSetMemberObj.getFieldPath())) {
                FieldsMap w = new FieldsMap();
                w.APIfield = fieldSetMemberObj.getFieldPath();
                if(maplookupFields.containsKey(fieldSetMemberObj.getFieldPath())){
                    w.label = maplookupFields.get(fieldSetMemberObj.getFieldPath());
                }else{
                    w.label = fieldSetMemberObj.getLabel();
                }
                
                w.editLabel = 'Edit ' + fieldSetMemberObj.getLabel(); 
                w.iseditable = mapFields.get(fieldSetMemberObj.getFieldPath());                           
            fieldsMaping.add(w);                                
            }            
        }
        return fieldsMaping;
    }
        
    public class CaseSectionDetailsWrapper{      
           
        @AuraEnabled public List<FieldsMap> detailAPIFields{get;set;}           
        @AuraEnabled public List<FieldsMap> hybrisAPIFields{get;set;}           
        @AuraEnabled public List<FieldsMap> symptomAPIFields{get;set;}
        @AuraEnabled public List<FieldsMap> prodInfoAPIFields{get;set;}   
        @AuraEnabled public List<FieldsMap> supportAPIFields{get;set;}           
        @AuraEnabled public List<FieldsMap> prodFinicialAPIFields{get;set;}   
        @AuraEnabled public List<FieldsMap> woInfoAPIFields{get;set;}   
        @AuraEnabled public List<FieldsMap> woSettlementAPIFields{get;set;}   
        @AuraEnabled public List<FieldsMap> replaceAPIFields{get;set;}   
        @AuraEnabled public List<FieldsMap> sysInfoAPIFields{get;set;} 
        @AuraEnabled public List<FieldsMap> ifuAPIFields{get;set;}    
    }

    public class FieldsMap{
        @AuraEnabled public String apifield{get;set;} 
        @AuraEnabled public String label{get;set;}
        @AuraEnabled public String editLabel{get;set;}                      
        @AuraEnabled public Boolean iseditable{get;set;}                      
    }
}