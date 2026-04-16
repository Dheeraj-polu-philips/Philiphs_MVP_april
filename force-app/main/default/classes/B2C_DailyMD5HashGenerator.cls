/**
@Classname :       B2C_DailyMD5HashGenerator
@Description :     This class is written to generate MD5 Hash on a daily basis for ps4 link
@Author:           Anurag Singh NS
@Last Modified:    02/26/2016
**/
global inherited sharing class B2C_DailyMD5HashGenerator implements  Schedulable,Database.Batchable<sobject>, Database.Stateful{
  
  
  global void execute(SchedulableContext SC)
    {
      B2C_DailyMD5HashGenerator batchInstance = new B2C_DailyMD5HashGenerator ();
      database.executebatch(batchInstance);
    }
  //Start Method queries required products
  global Database.Querylocator start (Database.BatchableContext BC) {
    return Database.getQueryLocator('Select id, Hash_Code__c From Md5Hash__c');
  }

  //Execute method pulls out lookup and corresponding id fields dynamically and updates the selfLookup's
  global void execute (Database.BatchableContext BC, List<Md5Hash__c> defaultOrgValueList) {
      Md5Hash__c OrgDefaults=Md5Hash__c.getOrgDefaults();
      string MD5string = label.B2C_MD5Name+label.B2C_Secretphrase+label.B2C_CookieName+date.today().year();
      if(date.today().Month()>9) {
          MD5string+=date.today().Month();
      }else {
          MD5string+='0'+date.today().Month();
      }
      if(date.today().day()>9) {
          MD5string+=date.today().day();
      }else {
          MD5string+='0'+date.today().day();
      }
      Blob targetBlob = Blob.valueOf(MD5string);
      Blob hash = Crypto.generateDigest('MD5', targetBlob);
      String md5Hashcode =EncodingUtil.convertToHex(hash);
      Md5Hash__c newHash= new Md5Hash__c();
      newHash.id=OrgDefaults.id;
      newHash.Hash_Code__c =md5Hashcode;
      try{
      update newHash;
      }catch(DmlException e)
      {
          system.debug('Exception for updating newHash :- '+e.getMessage());
      }

      


  }
  global void finish(Database.BatchableContext BC){
  
  }
  }