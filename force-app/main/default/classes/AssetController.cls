public inherited sharing class AssetController {

    
    @AuraEnabled
    public static List<String> fetchAssetTT(String searchKeyWord,String caseids,String objectName)
    {   
        if(objectName == 'Asset'){
         List<String> assetlist = new List<String>();
        //for(Asset asst: [Select name from Asset where accountid IN (select accountid from case where id =: caseids)])
        for(Asset asst: [Select name from Asset where name like: (searchKeyWord+'%') Limit 5])
        {
            assetlist.add(asst.name);
        }
        return assetlist;
        }
        else if(objectName == 'Account'){
                 List<String> accountlist = new List<String>();
        //for(Asset asst: [Select name from Asset where accountid IN (select accountid from case where id =: caseids)])
        for(Account asst: [Select name from account where name like: (searchKeyWord+'%') Limit 5])
        {
            accountlist.add(asst.name);
        }
        return accountlist;
            
        }
        else if(objectName == 'Product'){
                 List<String> productlist = new List<String>();
        //for(Asset asst: [Select name from Asset where accountid IN (select accountid from case where id =: caseids)])
        for(product2 asst: [Select name from product2 where name like: (searchKeyWord+'%') Limit 5])
        {
            productlist.add(asst.name);
        }
        return productlist;
            
        }
        return null;
    }
   
}