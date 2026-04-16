/**
 * Created by jevgenisa on 25.03.2021.
 */

public class AuraCaseAccountFormController {

    @AuraEnabled
    public static Id saveAccount(String caseId, String payload){
        Account accountDto =(Account)JSON.deserialize(payload, Account.class);
        if(accountDto.Id!=null)
            update accountDto;
        else{
            insert accountDto;
            update new Case(Id=caseId, AccountId=accountDto.Id);
        }
        return accountDto.Id;
    }
}