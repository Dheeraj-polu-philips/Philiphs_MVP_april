public inherited sharing class CaseUpdateCheckBox {

EmailMessage emailmsz = new EmailMessage();
public CaseUpdateCheckBox (ApexPages.StandardController controller){
     //do nothing
}

public pagereference init(){
              Id emid = ApexPages.currentPage().getParameters().get('id');
              EmailMessage em = new EmailMessage();
              em = [Select id,status,parentid from EmailMessage where Id =: emid];
           
              list<EmailMessage> emlist = new list<EmailMessage> ();
              For(EmailMessage  emssge : [Select id,status from EmailMessage where parentid =:em.parentid]){
                 if(emssge.status == '0')
                 emlist.add(emssge);
   }
    if(emlist.size()==0){
               case cs= [Select id,PTP_Consumer_Replied__c,RecordType.DeveloperName from case where Id =: em.parentid ];
               if(cs.RecordType.DeveloperName == 'Product_Tester'){
               cs.PTP_Consumer_Replied__c= False;
                try{
                 	update cs;
                }
               Catch(Exception e){
                	System.debug('An error occurs'+ e.getMessage());
               }
              
               }
    
}

   pagereference prf = new ApexPages.StandardController(emailmsz).view();
    prf.setredirect(false); 
    return prf;
}
}