/*===================================================================================
* Class :          	BP_AutoChangeTerritoryInSampling 
* Author :          Sayali J (July 2023)
* Description :    	This is the class which is getting called from a Flow 'BP_ChangeSamplingIfOHCTerrioryMappingChanges' 
					to update sampling records.
==================================================================================*/

public with sharing class BP_AutoChangeTerritoryInSampling {
    
    @InvocableMethod(label='Get Sampling records')
    public static void getSampling(List<List<BP_Sampling__c>> smptoUpdate){
        updateSmp(json.serialize(smptoUpdate));
     
    }
    @future
    public static void updateSmp(string inputString){
        List<list<BP_Sampling__c>> samplingList = (List<list<BP_Sampling__c>>)JSON.deserialize(inputString, List<list<BP_Sampling__c>>.class);
        List<BP_Sampling__c> finalsmpLst = new List<BP_Sampling__c>();
        for(List<BP_Sampling__c> smplst :samplingList){            
            for(BP_Sampling__c inrSmpList:smplst){
                finalsmpLst.add(inrSmpList);
            }
        }
        update finalsmpLst;
    }
    
}