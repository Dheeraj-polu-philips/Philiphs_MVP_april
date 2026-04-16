/**
 * Created by jevgenisa on 01.10.2021.
 */

@IsTest
public class AuraPdControllerTest {

    class AuraPdControllerMock extends AuraPdController{
        protected override String getAccessToken(){
            return 'token';
        }
    }

    @IsTest
    static void getConnectionShouldReturnConnectionForAccount(){
        Account acc = new Account(Name='accName', PDLocalId__c='1234');
        insert acc;
        AuraPdController.Connection result = new AuraPdControllerMock().getConnectionImpl(acc.Id, 'Account');
        System.assertNotEquals(null, result);
        System.assertEquals('token', result.token);
        System.assertEquals('1234', result.externalId);
    }

    @IsTest
    static void getConnectionShouldThrowExceptionIfObjectNotSupported(){
        Account acc = new Account(Name='accName', PDLocalId__c='1234');
        insert acc;
        Boolean exThrown=false;
        try {
            new AuraPdControllerMock().getConnectionImpl(acc.Id, 'Task');
        }
        catch(Exception e){
            exThrown=true;
        }
        System.assertEquals(true, exThrown);
    }
}