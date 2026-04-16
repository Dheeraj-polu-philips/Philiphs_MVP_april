public class B2C_CaseAssetSerial {    
    //before insert
    public static void checkForBlank(List<Case> caseList) {    
        Set<id> assetId = new Set<Id>();
        for (Case c: caseList) {
            assetId.add(c.AssetId);
        }
        //Saheli Pal - trigger optimization (added assetId null, not empty check)
        if (!assetId.isempty()) {
            Map<Id, Asset> assetMap = new Map<Id,Asset>([select id,Medical_Device__c,Product2.ProductId__c,Product2.ProductId__r.IsMedicalDevice__c,SerialNumber  
                                                         from asset where id IN :assetId AND
                                                         Asset.SerialNumber = NULL AND  Product2.Medical_Device__c = true AND
                                                         Product2.ProductId__r.IsMedicalDevice__c = true limit 50000]);																	 
            for(case c: caseList) {
                if(assetMap!=null && c.assetId!=null && assetMap.containsKey(c.assetId)) {
                    c.Serial_Number_Reason_For_Blank__c.addError('Please fill the Serial Number Reason For Blank field');
                }  
            }  
        }  
    }
 
    //before update
    public static void checkForBlankUpdate(List<case> newValue){
        List<Id> caseId = new List<Id>();
        Set<id> assid = new Set<id>();
        for(Case c: newValue) {
            caseId.add(c.id);
            assid.add(c.AssetId);
        }
        //Saheli Pal - trigger optimization (added assid not empty check)
        if (!assid.isempty()) {
            Map<id,Asset> assetMap = new Map<Id,Asset>([select id,Medical_Device__c	,Product2.ProductId__c,Product2.ProductId__r.IsMedicalDevice__c,SerialNumber  
                                                        from asset where id IN :assId AND
                                                        Asset.SerialNumber = NULL AND  Product2.Medical_Device__c = true AND
                                                        Product2.ProductId__r.IsMedicalDevice__c = true ]);
            //Saheli Pal - trigger optimization (kept assetMap!=null outside for loop)
            if (assetMap!=null && !assetMap.isempty()) {
                for (case cse: newValue) {
                    if(cse.assetId!=null && assetMap.containsKey(cse.assetId)) {
                        /*Missing SR Number : Commented below debug statements*/
                        cse.Serial_Number_Reason_For_Blank__c.addError('Please fill the Serial Number Reason For Blank field');
                    }
                }
            }
        }
    }
}