public with sharing class B2C_PTP_VoucherTriggerHandler{

        public static void UpdateVoucherOnPTR(List<PTP_Voucher__c > vouList)
        {
                try{
				Integer vouSize = vouList.size();
                string testId;
                map<String ,String> mapPTRtoVoucher= new map<String ,String>();
                Set<String> vouCodes = new Set<string>();
                List<Product_Test_Registration__c> ptrtoUpdate = new List<Product_Test_Registration__c>();
                List<PTP_Voucher__c> voutoUpdate = new List<PTP_Voucher__c>();
                if(vouSize > 0)
                {
                    for(Integer i=0; i<1 ;i++)
                    {
                       testId = vouList[i].Product_Test__c;
                    }
                    List<Product_Test_Registration__c> ptrs= [Select Id,PTP_Hybris_Voucher_Code__c From Product_Test_Registration__c where Product_Test__c =: testId AND (Status__c =: 'Closed' Or Status__c =: 'Return Product' Or (Status__c =: 'Rejected' And Auto_Rejected__c =: false)) AND (PTP_Hybris_Voucher_Code__c =: '' Or PTP_Hybris_Voucher_Code__c =: null) limit : vousize];
                    system.debug('ptrs'+ptrs);
                    if(ptrs.size() > 0)
                    {
                    for(Integer i=0; i<vouSize; i++)
                    {
                       if((vouList[i].PTP_Voucher_Code__c != null || vouList[i].PTP_Voucher_Code__c != '') && vouList[i].Voucher_Used__c == false)
                       mapPTRtoVoucher.put(ptrs[i].Id,vouList[i].PTP_Voucher_Code__c);
                    }
                   
                   for(Product_Test_Registration__c ptr : ptrs)
                   {
                     if(mapPTRtoVoucher.containsKey(ptr.Id))
                     {
                       ptr.PTP_Hybris_Voucher_Code__c = mapPTRtoVoucher.get(ptr.Id);
                       vouCodes.add(mapPTRtoVoucher.get(ptr.Id));
                       ptr.Voucher_Assigned__c = true;
                       ptrtoUpdate.add(ptr);    
                     }
                   }
                   
                   update ptrtoUpdate;
                   
                   List<PTP_Voucher__c> vouchrs =[Select id,Voucher_Used__c from PTP_Voucher__c where PTP_Voucher_Code__c IN: vouCodes];
                   for(PTP_Voucher__c vou : vouchrs )
                   {
                   vou.Voucher_Used__c = true;
                   voutoUpdate.add(vou);
                   } 
                   update voutoUpdate;
                   }
                }   
             }		
				catch(Exception exc){		
					//catch any exception which prevents save action		
					String exceptionMessage = exc.getMessage();   		
					system.debug('*** exceptionMessage :'+exceptionMessage );  		
						
				 }    
        }
}