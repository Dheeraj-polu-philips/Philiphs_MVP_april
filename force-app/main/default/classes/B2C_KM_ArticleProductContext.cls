Public with Sharing Class B2C_KM_ArticleProductContext
{
  
  Public List<String> ProductContext(String Locale,String CTNList)
  {
      String ProductContext;
      List<String> LocaleCTNList = new List<String>();
      if(CTNList!=Null && Locale!=Null)
      {
          //US-2805579 Removed the Blank white spaces from the CTN List.
          String[] stringArray = CTNList.split(',');
          List<String> lstCTN = new List<String>();
          for (String str : stringArray) {
              if(String.isNotBlank(str)){
                  lstCTN.add(str.trim());
              }
          }
          
          /* US-2805579 commented
          String ModifiedString = CTNList.replaceAll(', ','\', \'');
          ModifiedString ='\''+ModifiedString+'\'';
          List<String> lstCTN = new List<String>{ModifiedString};
          */
          
          String ModifiedLocale= '\''+Locale+'\'';
          
          Date myDate = date.today();
          String dayString = myDate.format();
          String ProductType = Label.B2C_ProductType;
          
          string s= 'Select Id,Name,LocaleId__r.Loacle_ID__c from Product2 where ProductId__c != Null And LocaleId__c != Null ';
          s+=' And ProductId__r.Name IN: lstCTN';
          s+=' And LocaleId__r.Loacle_ID__c=:Locale';
          //commented below line to use SatartofPublication instead of startofSales US 1086198
          //s+=' And StartofSales__c <= TODAY';
          if( B2C_KM_ArticleExportForProductsBatch.isInArticleExportForProductsBatch != null &&  B2C_KM_ArticleExportForProductsBatch.isInArticleExportForProductsBatch == True){
              s+=' And StartOfPublication__c= TODAY';
          }
          else{
              s+=' And StartOfPublication__c<= TODAY';
          }
          
          //s+=' AND Product_Type__c =:ProductType';
          s+=' AND IsActive=TRUE';
          s+=' ORDER BY StartofSales__c desc';
          
          List<Product2> lstLocaleProduct = dataBase.query(s);
          
          for(Product2 product :lstLocaleProduct )
          {
              if(product.LocaleId__r.Loacle_ID__c== Locale )
              {
                  LocaleCTNList.add(product.Name);
              }
              
          }
          
          return LocaleCTNList;
      }
      
      else
      {
          return LocaleCTNList;
      }
  }
}