/*===================================================================================================================
*Class			  :  DA_PH_SplitClassTest
*Author           :  Anustup Biswal
*Version		  :	 1.0
*Description      :  Test class for DA_PH_SplitClass
*Created Date     :  15-Jul-2021
*Date Modified             Modified By             Description of the update

=====================================================================================================================*/
public class DA_PH_SplitClass {
    public static void splitDA(List<Case> caseListwithProduct)
    {  
        List<DA_PH_Split_Products__c> splitList= new List<DA_PH_Split_Products__c>();
        Map<String,Set<String>> splitMap = new Map<String,Set<String>>();
        String query1;String query2;Set<String> totalFields=new Set<String>();
       
        if(!Test.isRunningTest()) {  
        	splitList=Database.query('Select name,Product_Field_API_Name__c,Product_Field_API_Values__c from DA_PH_Split_Products__c');
        }
        else{
            DA_PH_Split_Products__c d1 = B2C_DA_Utility.splitSetting();
            insert d1;
            splitList.add(d1);
        }
        
        for(DA_PH_Split_Products__c c : splitList) {
            if(splitMap.containsKey(c.Product_Field_API_Name__c)) {
				Set<String> contentId = splitMap.get(c.Product_Field_API_Name__c);
				contentId.add(c.Product_Field_API_Values__c);
				splitMap.put(c.Product_Field_API_Name__c, contentId);
			} 
            else {
				splitMap.put(c.Product_Field_API_Name__c, new Set<String> { c.Product_Field_API_Values__c });
			}
            if(query2!=null){
                query2=query2 + c.Product_Field_API_Name__c +'='+'\''+c.Product_Field_API_Values__c+'\''+' OR ';
            }
            else{
                query2=c.Product_Field_API_Name__c +'='+'\''+c.Product_Field_API_Values__c+'\''+' OR ';
            }
        }
        query2=query2.substring(0, query2.length()-3);System.debug('query2'+query2);
        totalFields = splitMap.keyset();System.debug('totalFields'+totalFields);
        Set<Id> ProdIdSet1 = new Set<Id>();
        for(case cid : caseListwithProduct)
        {
            ProdIDSet1.add(cid.Product__c);
        }
        for(String s : totalFields)
        {
            if(query1!=null)
            {
                query1=query1+','+s;
            }
            else
            {
                query1=s;
            }
        }
        
        String finalQuery = 'Select id,'+query1+' from Product2 where ('+query2+') and id in: ProdIDSet1';System.debug('finalQuery'+finalQuery);
        List<Product2> Prod2List = new List<Product2>();      
        
        Prod2List = Database.query(finalQuery);System.debug('Prod2List'+Prod2List);
        Set<id> DAprodIDs = new Set<Id>();
        for(Product2 p : Prod2List)
        {
            DAprodIDs.add(p.id);
        }
        for(case cid : caseListwithProduct)
        {
            if(DAprodIDs.contains(cid.Product__c))
            {
                cid.Business_Type__c='DA';
            }
            else
            {
                cid.Business_Type__c='PH';
            }
            
        }
       
    }
}