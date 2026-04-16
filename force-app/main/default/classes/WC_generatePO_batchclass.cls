/*===================================================================================
* Class :           WC_generatePO_batchclass 
* Author :          LTIMindtree
* Version :         1.0
* Description :     Batch class for generating PO, Line Items and Order Item Accounts.
* Created Date :    31 January 2025
* Iteration :       1
* Date Modified            Modified By             D escription of the update
________________________________________________________________________________

==================================================================================*/

public class WC_generatePO_batchclass implements  Database.Batchable<Sobject>, Database.stateful {
    
    public map<string,map<string,object>> preparedDataMap=new map<string,map<string,object>>();
    public  set<string> idList = new set<string>();
    public static Integer index = 0;
    string currentId;
    
    public  WC_generatePO_batchclass(String vendid,set<string>remainingvends) {
        this.currentId = vendid;
        this.idList=remainingvends;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {     
        return Database.getQueryLocator([select id from wc_Claim__c where (WC_Status__c='Valorised' )and WC_PO_Exclusion__c =null and
                                         WC_PO_Number__c=null and WC_Vendor_Purchaseorg__c 
                                         =:currentId and WC_Reimbursement_Domain__c<> null and WC_Functional_Area__c<> null 
                                         and WC_PO_Number__r.WC_Order_Status__c!='Confirmed']);
    }
    
    public void execute(Database.BatchableContext bc, List<wc_Claim__c> scope){
        
        try{
            
            
            Boolean isinsertpo=false;
            map<id, string> vendclm=new map<id,string>();
            set<string> vendorsap=new set<string>();
            set<id> clid=new set<id>();
            set<string> purchorg=new set<string>();
            
            map<id, string> compcode1=new  map<id, string>();
            id poid;
            string country;
            map<id,string> materialid=new map<id,string>();
            for (wc_Claim__c clm : [select id,WC_Vendor_SAP_Identification__c ,Account__r.WC_Country__c,
                                    WC_Purchase_Organisation__c from wc_Claim__c where id in:  scope  ]){
                
                for (account acc: [select id,WC_Purchase_Organization__r.WC_Company_Code__c
                                   from account where RecordType.Name='Partner' and  WC_Partner_Function__c='WL'	
                                   and WC_SAP_Identification__c = : clm.WC_Vendor_SAP_Identification__c
                                  ]){
                                      vendorsap.add(clm.WC_Vendor_SAP_Identification__c);
                                      clid.add(clm.id);
                                      vendclm.put(clm.id,clm.WC_Vendor_SAP_Identification__c);
                                      compcode1.put(clm.id,acc.WC_Purchase_Organization__r.WC_Company_Code__c);     
                                      purchorg.add(clm.WC_Purchase_Organisation__c);
                                      country=clm.Account__r.WC_Country__c;
                                  }
            }            //remove for in for
            prepareDataForPO(scope);
            List<WC_Purchase_Order_Line_Item__c> poli1=[select id, WC_Material_Identification__c,WC_Purchase_Order__c,WC_OrderItemNumber__c
                                                        ,WC_ECC_08001_PO_Item_Account_Count__c,CurrencyIsoCode,
                                                        WC_ECC_08002_PO_Item_Account_Count__c,WC_ECC_08003_PO_Item_Account_Count__c,
                                                        WC_ECC_08004_PO_Item_Account_Count__c,WC_Purchase_Order__r.WC_AccountID__r.WC_Country__c
                                                        from WC_Purchase_Order_Line_Item__c where
                                                        WC_Purchase_Order__r.WC_Vendor_Number__c=: vendorsap and 
                                                        WC_Purchase_Order__r.wc_Purchase_Organization__r.WC_Purchase_Organisation_Name__c=:purchorg and
                                                        WC_Purchase_Order__r.WC_Order_Sent_Date__c=null and 
                                                        (WC_ECC_08001_PO_Item_Account_Count__c<99 and WC_ECC_08002_PO_Item_Account_Count__c<99 and
                                                         WC_ECC_08003_PO_Item_Account_Count__c<99 and WC_ECC_08004_PO_Item_Account_Count__c<99)];
            
            
            
            if (poli1.size()>0){
                for (WC_Purchase_Order_Line_Item__c poli: poli1 )
                {
                    poid=poli.WC_Purchase_Order__c;
                    //country=poli.WC_Purchase_Order__r.WC_AccountID__r.WC_Country__c;
                    materialid.put(poli.id, poli.WC_Material_Identification__c); 
                    system.debug('PO is '+poli.WC_Purchase_Order__r.WC_AccountID__r.WC_Country__c);
                }
            }
            else {
                isinsertpo=true;
            }
              
            if ( isinsertpo ){
                UpdateInsertPO(vendorsap, scope);                
            }
            else {
                poitemaccInsert( poli1,scope,poid,country);
            }
        }
        Catch(Exception e){            
            System.debug('Error uploading record '+ contentDocumentLink.id + ':' +e.getMessage()+ ' at '+e.getLineNumber());
        }       
        
    }
    public void prepareDataForPO(List<wc_claim__c> cls){
        map<id, string> vendclm=new map<id,string>();
        set<string> vendorsap=new set<string>();
        set<id> clid=new set<id>();
        map<String, object>fielddata=new map<string, object>();
        try{
            for (wc_Claim__c clm : [select id,WC_Vendor_SAP_Identification__c,WC_Reimbursement_Domain__c, WC_Purchase_Organisation__c,
                                    currencyisocode,WC_Reporting_organization__c, account__r.WC_Purchase_Order_Generation__c from wc_Claim__c where id in:  cls  ]){
                
                for (account acc: [select id,WC_Purchase_Organization__r.WC_Company_Code__c, WC_Vendor_Name__c,WC_Purchase_Organization__c
                                   ,WC_Purchase_Organization__r.WC_ERS_Indicator__c from account where RecordType.Name='Partner' and  WC_Partner_Function__c='WL'	
                                   and WC_SAP_Identification__c = : clm.WC_Vendor_SAP_Identification__c 
                                   and WC_Purchase_Organization__r.WC_Purchase_Organisation_Name__c=: clm.WC_Purchase_Organisation__c
                                  ]){
                                      vendorsap.add(clm.WC_Vendor_SAP_Identification__c);
                                      clid.add(clm.id);
                                      vendclm.put(clm.id,clm.WC_Vendor_SAP_Identification__c);
                                      fielddata.put('CompanyCode',acc.WC_Purchase_Organization__r.WC_Company_Code__c);  
                                      fielddata.put('ReimbDomain',clm.WC_Reimbursement_Domain__c); 
                                      fielddata.put('ReportOrg' ,clm.WC_Reporting_Organization__c) ; 
                                      fielddata.put('VendName',acc.WC_Vendor_Name__c)  ;   
                                      fielddata.put('Purchaseorgid',acc.WC_Purchase_Organization__c) ; 
                                      fielddata.put('ERS',acc.WC_Purchase_Organization__r.WC_ERS_Indicator__c);  
                                      fielddata.put('Cur' ,clm.currencyisocode) ;     
                                      fielddata.put('POFreq',clm.Account__r.WC_Purchase_Order_Generation__c);
                                  }//for in for
                for (WC_Domain_Classification__mdt reimbd:[select id , WC_PO_Document_Type__c,WC_Purchase_Group__c,WC_PO_Document_Category__c,
                                                           WC_Plant_Purchase_Order__c,WC_Purchase_Order_Generation__c,
                                                           WC_PO_Account_Assign_Category__c,WC_PO_Distribution__c,WC_PO_Goods_Receipt__c,
                                                           WC_Purchase_Order_UOM__c,
                                                           OTC_One_Time_Customer__c from WC_Domain_Classification__mdt 
                                                           where DeveloperName = :clm.WC_Reimbursement_Domain__c])
                {//need to check here
                    
                    fielddata.put('DocType',reimbd.WC_PO_Document_Type__c);
                    fielddata.put('DocCat',reimbd.WC_PO_Document_Category__c) ;                                   
                    fielddata.put('PurchaseGrp',reimbd.WC_Purchase_Group__c); 
                    fielddata.put('AccAssignCat',reimbd.WC_PO_Account_Assign_Category__c);
                    fielddata.put('GoodsRecipt',reimbd.WC_PO_Goods_Receipt__c);                                      
                    fielddata.put('UOM',reimbd.WC_Purchase_Order_UOM__c);                                                          
                    fielddata.put('POdistribution',reimbd.WC_PO_Distribution__c);                                 
                    fielddata.put('Purchaseplant',reimbd.WC_Plant_Purchase_Order__c);  
                    fielddata.put('POFreqdom',reimbd.WC_Purchase_Order_Generation__c);  
                    
                }
                preparedDataMap.put(clm.WC_Vendor_SAP_Identification__c,fielddata);
            }
        }
        catch(exception e){
            System.debug('Error uploading record '+ contentDocumentLink.id + ':' +e.getMessage()+ ' at '+e.getLineNumber());
        }
    }
    
    public  void updateInsertPO(set<string> vendsap, list<wc_claim__c>scope ){
        List<WC_Purchase_Order__c> poinsert=new  List<WC_Purchase_Order__c>();        
        for (string vend:vendsap){
            if(preparedDataMap.containsKey(vend)){
                map<string,object> data=preparedDataMap.get(vend);
                WC_Purchase_Order__c poin=new WC_Purchase_Order__c();
                poin.WC_Company_Code__c=(string)data.get('CompanyCode');
                poin.WC_Document_Type__c=(string)data.get('DocType');
                poin.WC_AccountID__c=(string)data.get('VendName');
                poin.wc_Purchase_Organization__c=(string)data.get('Purchaseorgid');
                poin.WC_Purchase_Group__c=(string)data.get('PurchaseGrp');
                poin.WC_Reporting_Organization__c=  (string)data.get('ReportOrg');//need to update
                poin.WC_Order_Status__c='Created';
                poin.WC_Purchase_Document_Category__c=(string)data.get('DocCat');
                if ((string)data.get('POFreq')!=null){
                poin.WC_Purchase_Order_Generation__c=(string)data.get('POFreq');
                }
                else {
                    poin.WC_Purchase_Order_Generation__c=(string)data.get('POFreqdom'); 
                }
                poin.CurrencyIsoCode=(string)data.get('Cur');
                poinsert.add(poin);                
            }
        }
        if (!poinsert.isEmpty()){
            insert poinsert;
        }
        insertPOlineitem(vendsap,scope,poinsert );
    }
   
    public  void insertPOlineitem(set<string> vendsap, List<wc_claim__c> scope, List<WC_Purchase_Order__c> poin){
        List<WC_Purchase_Order_Line_Item__c> polinsert=new  List<WC_Purchase_Order_Line_Item__c>();  
        WC_Purchase_Order__c purod=[select id,WC_AccountID__r.WC_Home_Address__CountryCode__s from WC_Purchase_Order__c where id in :poin];
        system.debug('PO is '+purod);
        integer count=0;
        for (string vend:vendsap){
            if(preparedDataMap.containsKey(vend)){
                map<string,object> data=preparedDataMap.get(vend);
                WC_Purchase_Order_Line_Item__c polin1=new WC_Purchase_Order_Line_Item__c();                                           
                WC_Purchase_Order_Line_Item__c polin2=new WC_Purchase_Order_Line_Item__c();
                WC_Purchase_Order_Line_Item__c polin3=new WC_Purchase_Order_Line_Item__c();
                WC_Purchase_Order_Line_Item__c polin4=new WC_Purchase_Order_Line_Item__c();
                
                polin1.WC_Purchase_Order__c=purod.id;
                polin1.WC_OrderItemNumber__c='00010';
                polin1.WC_Material_Identification__c='ECC-08001';
                polin1.WC_Purchase_Plant__c=(string)data.get('Purchaseplant');	
                polin1.WC_Quantity__c=1;
                polin1.WC_Account_Assignment_Category__c=(string)data.get('AccAssignCat');
                polin1.WC_Distribution__c=(string)data.get('POdistribution');//;--> datatype mismatch need to clarify
                polin1.WC_Goods_Receipt__c=(string)data.get('GoodsRecipt');
                polin1.WC_Measure__c=(string)data.get('UOM');
                polin1.CurrencyIsoCode=  (string)data.get('Cur');
                if ((boolean)data.get('ERS')	){
                    polin1.WC_Evaluated_Receipt__c='X';
                }
                else {
                    polin1.WC_Invoice_Receipt__c='X';
                }
                polin1.WC_Schedule_Line__c=1;
                polin1.WC_ECC_08002_PO_Item_Account_Count__c=count;
                polin1.WC_ECC_08001_PO_Item_Account_Count__c=count;
                polin1.WC_ECC_08003_PO_Item_Account_Count__c=count;
                polin1.WC_ECC_08004_PO_Item_Account_Count__c=count;
                polinsert.add(polin1);
                
                polin2.WC_OrderItemNumber__c='00020';
                polin2.WC_Purchase_Order__c=purod.id;
                polin2.WC_Material_Identification__c='ECC-08002';
                polin2.WC_Purchase_Plant__c=(string)data.get('Purchaseplant');	
                polin2.WC_Quantity__c=1;
                polin2.WC_Account_Assignment_Category__c=(string)data.get('AccAssignCat');
                polin2.WC_Distribution__c=(string)data.get('POdistribution');//--> datatype mismatch need to clarify
                polin2.WC_Goods_Receipt__c=(string)data.get('GoodsRecipt');
                polin2.WC_Measure__c=(string)data.get('UOM');
                polin2.CurrencyIsoCode=  (string)data.get('Cur');
                if ((boolean)data.get('ERS')	){
                    polin2.WC_Evaluated_Receipt__c='X';
                }
                else {
                    polin2.WC_Invoice_Receipt__c='X';
                }
                polin2.WC_Schedule_Line__c=1;
                polin2.WC_ECC_08002_PO_Item_Account_Count__c=count;
                polin2.WC_ECC_08001_PO_Item_Account_Count__c=count;
                polin2.WC_ECC_08003_PO_Item_Account_Count__c=count;
                polin2.WC_ECC_08004_PO_Item_Account_Count__c=count;                                   
                polinsert.add(polin2);                
                
                polin3.WC_OrderItemNumber__c='00030';
                polin3.WC_Purchase_Order__c=purod.id;
                polin3.WC_Material_Identification__c='ECC-08003';
                polin3.WC_Purchase_Plant__c=(string)data.get('Purchaseplant');	
                polin3.WC_Quantity__c=1;
                polin3.WC_Account_Assignment_Category__c=(string)data.get('AccAssignCat');
                polin3.WC_Distribution__c=(string)data.get('POdistribution');//;--> datatype mismatch need to clarify
                polin3.WC_Goods_Receipt__c=(string)data.get('GoodsRecipt');
                polin3.WC_Measure__c=(string)data.get('UOM');
                polin3.CurrencyIsoCode=  (string)data.get('Cur');
                if ((boolean)data.get('ERS')	){
                    polin3.WC_Evaluated_Receipt__c='X';
                }
                else {
                    polin3.WC_Invoice_Receipt__c='X';
                }
                polin3.WC_Schedule_Line__c=1;
                polin3.WC_ECC_08002_PO_Item_Account_Count__c=count;
                polin3.WC_ECC_08001_PO_Item_Account_Count__c=count;
                polin3.WC_ECC_08003_PO_Item_Account_Count__c=count;
                polin3.WC_ECC_08004_PO_Item_Account_Count__c=count;
                
                polinsert.add(polin3);                
                polin4.WC_OrderItemNumber__c='00040';
                polin4.WC_Purchase_Order__c=purod.id;
                polin4.WC_Material_Identification__c='ECC-08004';
                polin4.WC_Purchase_Plant__c=(string)data.get('Purchaseplant');	
                polin4.WC_Quantity__c=1;
                polin4.WC_Account_Assignment_Category__c=(string)data.get('AccAssignCat');
                polin4.WC_Distribution__c=(string)data.get('POdistribution');//;--> datatype mismatch need to clarify
                polin4.WC_Goods_Receipt__c=(string)data.get('GoodsRecipt');
                polin4.WC_Measure__c=(string)data.get('UOM');
                polin4.CurrencyIsoCode=  (string)data.get('Cur');
                if ((boolean)data.get('ERS')	){
                    polin4.WC_Evaluated_Receipt__c='X';
                }
                else {
                    polin4.WC_Invoice_Receipt__c='X';
                }
                polin4.WC_Schedule_Line__c=1;
                polin4.WC_ECC_08002_PO_Item_Account_Count__c=count;
                polin4.WC_ECC_08001_PO_Item_Account_Count__c=count;
                polin4.WC_ECC_08003_PO_Item_Account_Count__c=count;
                polin4.WC_ECC_08004_PO_Item_Account_Count__c=count;
                
                polinsert.add(polin4);                
            }
        }
                
        if (!polinsert.isEmpty()){
            insert polinsert;
        }
        poItemAccInsert(polinsert, scope,purod.id,purod.WC_AccountID__r.WC_Home_Address__CountryCode__s);
    }
    
    public static void poItemAccInsert(List<WC_Purchase_Order_Line_Item__c> polinsert,List<wc_claim__c> cls1,id purod,string poContry )
    { 
        try{
            map< id,map<string,WC_WrapperForPO>> pocon=new Map<id,map<string,WC_WrapperForPO>>();
            map<string,WC_WrapperForPO> flistofecc=new map<string,WC_WrapperForPO>();
            map <string,List<string>> poca=new map <string,List<string>>();
            
            id ec1;
            id ec2;
            id ec3;
            id ec4;
            decimal cont1=0;
            decimal cont2=0;
            decimal cont3=0;
            decimal cont4=0;
            set<id>poliid=new set<id>();
            set<string>flecc=new set<string>();
            string cur;
            system.debug('poContry is '+poContry);
                    integer decimalVal=calculateDecimalPlace(poContry);
            
            for (WC_Purchase_Order_Line_Item__c poit:polinsert){
                poliid.add(poit.id);
                if (poit.WC_OrderItemNumber__c=='00010'){
                    ec1=poit.id;
                    cont1=poit.WC_ECC_08001_PO_Item_Account_Count__c;
                }
                else if (poit.WC_OrderItemNumber__c=='00020'){
                    ec2=poit.id;
                    cont2=poit.WC_ECC_08002_PO_Item_Account_Count__c;
                    
                }
                else  if (poit.WC_OrderItemNumber__c=='00030'){
                    ec3=poit.id;
                    cont3=poit.WC_ECC_08003_PO_Item_Account_Count__c;
                    
                }
                else  if (poit.WC_OrderItemNumber__c=='00040'){
                    ec4=poit.id;
                    cont4=poit.WC_ECC_08004_PO_Item_Account_Count__c;
                    
                }
                cur=poit.CurrencyIsoCode;
            }
            List<WC_Purchase_OrderItem_Account__c> poiacin=new List<WC_Purchase_OrderItem_Account__c>();               
            for (WC_Claim__c c1 : [select id,WC_PO_concat_fields__c, WC_Ecc1__c,WC_Total_amount_sundries__c
                                   ,wc_Small_Material_Charges_cur__c,wc_Spare_Part_charges_cur__c,WC_POCA__c,
                                   WC_Product_Model__r.Main_Article_Group_Code__c,
                                   WC_Claim_Country__c,WC_Customer_Business_Area__c,WC_Functional_Area__c from WC_Claim__c where id in :cls1])
            {
                pocon.put( c1.id,new map<string,WC_WrapperForPO>{
                    c1.WC_PO_concat_fields__c=>new WC_WrapperForPO (c1.WC_Ecc1__c,c1.WC_Total_amount_sundries__c,
                                                                    c1.wc_Small_Material_Charges_cur__c,c1.wc_Spare_Part_charges_cur__c) });
                poca.put(c1.WC_PO_concat_fields__c,new List<string>{c1.WC_POCA__c,c1.WC_Customer_Business_Area__c,c1.WC_Functional_Area__c,
                    c1.WC_Product_Model__r.Main_Article_Group_Code__c, c1.wc_claim_country__c});
                
            }
             for( WC_Purchase_OrderItem_Account__c poiacex:[select id ,WC_FlistEcc__c from
                                                           WC_Purchase_OrderItem_Account__c where 
                                                           WC_Purchase_Order_Line_Item__r.id in :poliid])
            {
                if (poiacex!=null){
                    flecc.add(poiacex.WC_FlistEcc__c);
                }
                else{
                    flecc=null;
                }
            }
            for (id clid:pocon.keyset()){
                map<string, WC_WrapperForPO> innermap=pocon.get(clid);
                for (string poc:innermap.keyset()){
                    WC_WrapperForPO valuesList = innerMap.get(poc);
                    if (flistofecc.containsKey(poc)) {
                        flistofecc.get(poc).addValues(valuesList);
                    } else {
                        flistofecc.put(poc, new WC_WrapperForPO(
                            valuesList.value1, valuesList.value2, valuesList.value3, valuesList.value4
                        ));
                    }
                }
            }
            for( string p:flistofecc.keyset()){
                if (poca.containskey(p)){
                    List<String> items = poca.get(p);
                    String poc = (items.size() > 0) ? items[0] : null;
                    String bg = (items.size() > 1) ? items[1] : null;
                    string farea=(items.size() > 2) ? items[2] : null;
                    String pmodel = (items.size() > 3) ? items[3] : null;
                    string clcon=(items.size() > 4) ? items[4] : null;          
                    WC_Purchase_OrderItem_Account__c poac1=new WC_Purchase_OrderItem_Account__c();
                    WC_Purchase_OrderItem_Account__c poac2=new WC_Purchase_OrderItem_Account__c();
                    WC_Purchase_OrderItem_Account__c poac3=new WC_Purchase_OrderItem_Account__c();
                    WC_Purchase_OrderItem_Account__c poac4=new WC_Purchase_OrderItem_Account__c();
                    
                    if (flecc.isempty() || !(flecc.contains(p))){                                 
                        if (ec1<>null  && flistofecc.get(p).value1!=null  ){                            
                            poac1.WC_Business_Area__c=bg;//need to add business area 
                            poac1.WC_Functional_Area__c=farea;
                            poac1.WC_General_Ledger_Account__c=poc;
                            poac1.WC_Goods_Receipt_Country__c=clcon;
                            poac1.WC_Main_Article_Group__c=pmodel;
                            poac1.WC_Purchase_Order_Line_Item__c=ec1;
                            poac1.WC_Amount__c=flistofecc.get(p).value1.setScale(decimalVal, RoundingMode.Half_Up);
                            poac1.WC_FlistEcc__c=p;
                            poac1.CurrencyIsoCode= cur;   
                            poiacin.add(poac1);
                        }
                        if (  ec2<>null && flistofecc.get(p).value2!=null){
                            poac2.WC_Business_Area__c=bg;//need to add business area 
                            poac2.WC_Functional_Area__c=farea;
                            poac2.WC_General_Ledger_Account__c=poc;
                            poac2.WC_Goods_Receipt_Country__c=clcon;
                            poac2.WC_Main_Article_Group__c=pmodel;
                            poac2.WC_Purchase_Order_Line_Item__c=ec2;
                            poac2.WC_Amount__c=flistofecc.get(p).value2.setScale(decimalVal, RoundingMode.Half_Up);
                            poac2.WC_FlistEcc__c=p;   
                            poac2.CurrencyIsoCode= cur;       
                            poiacin.add(poac2);
                            
                        }
                        if (ec3<>null && flistofecc.get(p).value3!=null ){
                            poac3.WC_Business_Area__c=bg;//need to add business area 
                            poac3.WC_Functional_Area__c=farea;
                            poac3.WC_General_Ledger_Account__c=poc;
                            poac3.WC_Goods_Receipt_Country__c=clcon;
                            poac3.WC_Main_Article_Group__c=pmodel;
                            poac3.WC_Purchase_Order_Line_Item__c=ec3;
                            poac3.WC_Amount__c=flistofecc.get(p).value3.setScale(decimalVal, RoundingMode.Half_Up);
                            poac3.WC_FlistEcc__c=p; 
                            poac3.CurrencyIsoCode= cur;         
                            poiacin.add(poac3);
                        }
                        if (ec4<>null && flistofecc.get(p).value4!=null ){
                            poac4.WC_Business_Area__c=bg;//need to add business area 
                            poac4.WC_Functional_Area__c=farea;
                            poac4.WC_General_Ledger_Account__c=poc;
                            poac4.WC_Goods_Receipt_Country__c=clcon;
                            poac4.WC_Main_Article_Group__c=pmodel;
                            poac4.WC_Purchase_Order_Line_Item__c=ec4;
                            poac4.WC_Amount__c=flistofecc.get(p).value4.setScale(decimalVal, RoundingMode.Half_Up);
                            poac4.CurrencyIsoCode= cur;        
                            poac4.WC_FlistEcc__c=p;      
                            poiacin.add(poac4);
                        }
                        
                    }
                    if (!(flecc.isempty() && (flecc.contains(p)))) {
                        for (WC_Purchase_OrderItem_Account__c poiace:[select id ,WC_FlistEcc__c,WC_Amount__c,WC_Purchase_Order_Line_Item__c,
                                                                      WC_Purchase_Order_Line_Item__r.WC_Material_Identification__c from
                                                                      WC_Purchase_OrderItem_Account__c where 
                                                                      WC_FlistEcc__c in :flecc and 
                                                                      WC_Purchase_Order_Line_Item__c in :poliid])
                            
                            
                        {

                            if (flecc.contains(p) && poiace.WC_FlistEcc__c==p && flistofecc.get(p).value1>0 &&
                                poiace.WC_Purchase_Order_Line_Item__r.WC_Material_Identification__c=='ECC-08001'  ){
                                    poac1.id=poiace.id;
                                    poac1.WC_Amount__c=poiace.WC_Amount__c+flistofecc.get(p).value1.setScale(decimalVal, RoundingMode.Half_Up);
                                    poiacin.add(poac1);
                                }
                            else if (flecc.contains(p) && poiace.WC_FlistEcc__c==p && flistofecc.get(p).value2>0 &&
                                     poiace.WC_Purchase_Order_Line_Item__r.WC_Material_Identification__c=='ECC-08002'){
                                         poac2.id=poiace.id;
                                         poac2.WC_Amount__c=poiace.WC_Amount__c+flistofecc.get(p).value2.setScale(decimalVal, RoundingMode.Half_Up);
                                         poiacin.add(poac2);
                                     }
                            else if (flecc.contains(p) && poiace.WC_FlistEcc__c==p && flistofecc.get(p).value3>0 &&
                                     poiace.WC_Purchase_Order_Line_Item__r.WC_Material_Identification__c=='ECC-08003'){
                                         poac3.id=poiace.id;
                                         poac3.WC_Amount__c=poiace.WC_Amount__c+flistofecc.get(p).value3.setScale(decimalVal, RoundingMode.Half_Up);
                                         poiacin.add(poac3);
                                     }
                            else if (flecc.contains(p) && poiace.WC_FlistEcc__c==p && flistofecc.get(p).value4>0 &&
                                     poiace.WC_Purchase_Order_Line_Item__r.WC_Material_Identification__c=='ECC-08004'){
                                         poac4.id=poiace.id;
                                         poac4.WC_Amount__c=poiace.WC_Amount__c+flistofecc.get(p).value4.setScale(decimalVal, RoundingMode.Half_Up);
                                         poiacin.add(poac4);
                                     }
                        }
                        
                    }
                    
                }                
            }            
            if (!poiacin.isEmpty()){
                upsert poiacin poiacin.id;
            }
            List<WC_Purchase_Order_Line_Item__c> purli =new List<WC_Purchase_Order_Line_Item__c>();
            for (WC_Purchase_Order_Line_Item__c pl :[select id,WC_ECC_08001_PO_Item_Account_Count__c,WC_OrderItemNumber__c,
                                                     WC_ECC_08002_PO_Item_Account_Count__c,WC_ECC_08003_PO_Item_Account_Count__c,
                                                     WC_ECC_08004_PO_Item_Account_Count__c,
                                                     (select id from Purchase_OrderItem_Accounts__r)
                                                     from WC_Purchase_Order_Line_Item__c
                                                       where id in:poliid]){
                                                         WC_Purchase_Order_Line_Item__c pl1=new WC_Purchase_Order_Line_Item__c();
                                                         WC_Purchase_Order_Line_Item__c pl2=new WC_Purchase_Order_Line_Item__c();
                                                         WC_Purchase_Order_Line_Item__c pl3=new WC_Purchase_Order_Line_Item__c();
                                                         WC_Purchase_Order_Line_Item__c pl4=new WC_Purchase_Order_Line_Item__c();
                                                         if (pl.WC_OrderItemNumber__c=='00010')  {
                                                             pl1.id=pl.id;                 
                                                             pl1.WC_ECC_08001_PO_Item_Account_Count__c=pl.Purchase_OrderItem_Accounts__r.size(); 
                                                             pl1.WC_ECC_08002_PO_Item_Account_Count__c=0;              
                                                             pl1.WC_ECC_08003_PO_Item_Account_Count__c=0;              
                                                             pl1.WC_ECC_08004_PO_Item_Account_Count__c=0;     
                                                             purli.add(pl1);
  
                                                         }
                                                         
                                                         
                                                         else if (pl.WC_OrderItemNumber__c=='00020')  {
                                                             pl2.id=pl.id;                 
                                                             pl2.WC_ECC_08001_PO_Item_Account_Count__c=0; 
                                                             pl2.WC_ECC_08002_PO_Item_Account_Count__c=pl.Purchase_OrderItem_Accounts__r.size();              
                                                             pl2.WC_ECC_08003_PO_Item_Account_Count__c=0;              
                                                             pl2.WC_ECC_08004_PO_Item_Account_Count__c=0;     
                                                             purli.add(pl2);
                                                             
                                                         }
                                                         
                                                         else if (pl.WC_OrderItemNumber__c=='00030') {
                                                             pl3.id=pl.id;                 
                                                             pl3.WC_ECC_08001_PO_Item_Account_Count__c=0; 
                                                             pl3.WC_ECC_08002_PO_Item_Account_Count__c=0;              
                                                             pl3.WC_ECC_08003_PO_Item_Account_Count__c=pl.Purchase_OrderItem_Accounts__r.size();              
                                                             pl3.WC_ECC_08004_PO_Item_Account_Count__c=0;     
                                                             purli.add(pl3);             
                                                         }
                                                         if (pl.WC_OrderItemNumber__c=='00040') {
                                                             pl4.id=pl.id;                 
                                                             pl4.WC_ECC_08001_PO_Item_Account_Count__c=0; 
                                                             pl4.WC_ECC_08002_PO_Item_Account_Count__c=0;              
                                                             pl4.WC_ECC_08003_PO_Item_Account_Count__c=0;              
                                                             pl4.WC_ECC_08004_PO_Item_Account_Count__c=pl.Purchase_OrderItem_Accounts__r.size();     
                                                             purli.add(pl4);                          
                                                         }
                                                     }
            
            if (!purli.IsEmpty()){
                update purli;
            }   
            
            List<wc_Claim__c>  cls=new List<wc_Claim__c>();                         
            for (wc_Claim__c cl1:[select id,WC_PO_Number__c from wc_Claim__c where id in :cls1 ] ){
                cl1.WC_PO_Number__c=purod;
                cls.add(cl1) ;        
            }
            if(!cls.isEmpty()){
                update cls;
            }
            decimal clcount=0;
            WC_Purchase_Order__c por=[select  id ,WC_No_Of_Claims__c from WC_Purchase_Order__c  where id =:purod];
            if (por.WC_No_Of_Claims__c>0){
                clcount=por.WC_No_Of_Claims__c+cls.size();
            }
            else{
                clcount=cls.size();
            }
            por.WC_No_Of_Claims__c=clcount;
            upsert por;
        }
        catch(Exception e){
            System.debug('Error uploading record '+ contentDocumentLink.id + ':' +e.getMessage()+ ' at '+e.getLineNumber());
        }
    }
    
    
    public void finish(Database.BatchableContext bc){
          idList.remove(currentId);
        if (!idList.isEmpty()) {
            string nextId;
           
            for (string s: idlist){
                nextId=s;
                break;
            }
            
            Database.executeBatch( new WC_generatePO_batchclass(nextId,idList), 1);
        }
        
    } 
      public static integer calculateDecimalPlace(string country){
        decimal value=0;
        WC_Country_Config__mdt countryConfig=[select id,WC_Currency_number_of_decimal__c from WC_Country_Config__mdt 
                                              where WC_Country_ISO_Code__c =:country];
        value=countryConfig.WC_Currency_number_of_decimal__c;

        return (integer)value;
    }
    
}