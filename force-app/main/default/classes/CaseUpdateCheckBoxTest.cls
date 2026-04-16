@isTest
public class CaseUpdateCheckBoxTest {

    public static testmethod void CaseUpdateCheckBoxTestM() {
        RecordType RecTypID = [Select Id From RecordType Where SobjectType = 'case' and DeveloperName = 'Product_Tester' limit 1];
        Case cs1 = new Case();
        cs1.status='New';
        cs1.PTP_Consumer_Replied__c = true;
        insert cs1;
        
        cs1.recordtypeId = RecTypID.Id;
        update cs1;
        
        EmailMessage em = new EmailMessage();
        em.parentid = cs1.id;
        em.status = '0';
        insert em;

        EmailMessage emg = [Select id, parentid, status from EmailMessage where id=: em.id];
        emg.status = '1';
        update emg;

        
        Case cs2 = new Case();
        cs2 = [Select id, PTP_Consumer_Replied__c from
            case where id = :
               cs1.id
        ];
       
        cs2.PTP_Consumer_Replied__c = false;
        update cs2;

        ApexPages.StandardController sc = new ApexPages.StandardController(cs2);
        ApexPages.currentPage().getParameters().put('id',String.valueOF(em.ID));
        CaseUpdateCheckBox cscheck = new CaseUpdateCheckBox(sc);
        cscheck.init();
    }

}