/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   09-Jul-2018
* Description   :  server side class for getting data from user object
* Modification Log:
*    
*   Developer           Date          Description
*    
*    Vishal Kumar         19-Jul-2018       Created  
*****************************************************************************************/



public inherited sharing class lookUpController {
   @AuraEnabled
 public static List < User > fetchAccount(String searchKeyWord) {
  String searchKey = searchKeyWord + '%';
  List < User > returnList = new List < User > ();
  List < User > lstOfAccount = [select id, Name from User where Name LIKE: searchKey];
 
  for (User acc: lstOfAccount) {
     returnList.add(acc);
     }
  return returnList;
 }
     @AuraEnabled
 public static List < Group > fetchqueue(String searchKeyWord) {
  String searchKey = searchKeyWord + '%';
  List < Group > returnList = new List < Group > ();
  List < Group > lstOfgroup = [SELECT Id,Name,QueueRoutingConfigId,Type FROM Group WHERE Type = 'Queue' AND Name LIKE: searchKey AND QueueRoutingConfigId!=''];
 system.debug('***group**'+lstOfgroup);
  for (Group acc: lstOfgroup) {
     returnList.add(acc);
     }
  return returnList;
 }
}