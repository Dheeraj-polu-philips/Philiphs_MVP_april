/* Modification Log ===================================================================================================
    Date            Author                           Modification description 
04 Jun 2021     Abhinaba Poddar         US1370375: Added Gender field in the method updateAccountInformation
**/

public inherited sharing class B2C_AccountFutureClass{
 
  @future 
  public static void updateAccountInformation(set<string> accountvalues) {
  try{
    system.debug('inside future method');
    
    set<string> accountidset = new set<string>();
    List<account> updateacctlist = new list<account>();    
    for(string acc:accountvalues){
        system.debug('acc----------------->'+acc);
         string [] strarray = acc.split(':');
         Account acct = new account(id=strarray[0]);
        if(strarray[1] != '' && strarray[1] != 'null'){
            acct.PersonHomePhone = strarray[1];
        }
        if(strarray[2] != '' && strarray[2] != 'null'){
            acct.Home_Phone_Ext__pc = strarray[2];
        }
        if(strarray[3] != '' && strarray[3] != 'null'){
            acct.PersonMobilePhone = strarray[3];
        }
        if(strarray[4] != '' && strarray[4] != 'null'){
            acct.personOtherphone = strarray[4];
        }
        if(strarray[5] != '' && strarray[5] != 'null'){
            acct.Phone_Type__pc = strarray[5];
        }
        if(strarray[6] != '' && strarray[6] != 'null'){
            acct.Other_Phone_Ext__pc = strarray[6];
        }
        if(strarray[7] != 'null' && strarray[7] != ''){
            acct.personemail = strarray[7];
        }
        if(strarray[8] != 'null' && strarray[8] != ''){
            acct.Home_Complex_Facility_Name__pc = strarray[8];
        }
        if(strarray[9] != 'null' && strarray[9] != ''){
            acct.PersonOtherStreet = strarray[9];
        }
        if(strarray[10] != 'null' && strarray[10] != ''){
            acct.PersonOtherCity = strarray[10];
        }
        if(strarray[11] != 'null' && strarray[11] != ''){
            acct.PersonOtherState = strarray[11];
        }
        if(strarray[12] != 'null' && strarray[12] != ''){
            acct.PersonOtherCountry = strarray[12];
        }
        if(strarray[13] != 'null' && strarray[13] != ''){
            acct.PersonOtherPostalCode = strarray[13];
        }
        if(strarray[14] != 'null' && strarray[14] != ''){
            acct.Language__c = strarray[14];
        }        
        /*system.debug('strarray.size()----------------->'+strarray.size());
        if(strarray.size() == 16){*/
        if(strarray[15] != 'null' && strarray[15] != ''){
            acct.PersonBirthdate = date.valueof(strarray[15]);
        }
        
        //US1370375: Added check for Gender field - START
        if(strarray[16] != 'null' && strarray[16] != ''){
            acct.Gender__c = strarray[16];
        }
        //US1370375: Added check for Gender field - END
        //}
        updateacctlist.add(acct);         
    } 
      if(updateacctlist.size()>0){
          update updateacctlist;
      } 
      }
      Catch(DmlException e){
        System.debug('A DML error occurs at updateacctlist :-'+ e.getMessage());
           }
    }
}