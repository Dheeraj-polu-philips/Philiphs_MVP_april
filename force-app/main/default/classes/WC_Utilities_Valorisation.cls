/*===================================================================================
* Class :           WC_Utilities_Valorisation 
* Author :          Nancy Gopale
* Version :         1.0
* Description :     Apex class used for Reimbursement and CONQ calculations 
* Created Date :    30-May-2024
* Iteration :       1 
* Date Modified             Modified By             Description of the update
==================================================================================*/



public without sharing class WC_Utilities_Valorisation {
    
    public static string pps='pick up service per value';
    public static string opu='others per unit';
    public static string sppv='spare partsun per value';
    public static string opv='others per value';
    public static string hs='home service';
    public static string ptc='public transport con';
    public static string tpu='transport per unit';
    public static string rpu='refund per unit';
    public static string pspu='pick up service per unit';
    public static string sppu='spare partsun per unit';
    public static string tpv='transport per value';
    public static string tv='transport voucher1';
    public static string al='add labour';
    
    
    
    
    
    
    
    @InvocableMethod(label='Run_Valorisation')
    public static void invokeValorise(List<id> inputVarList) {
        
        Id inputVar; 
        
        for(Id rec : inputVarList){
            inputVar=rec;
        }
        String claimType;
        decimal reimbursementAmount;
        
        decimal fcp=0;
        decimal totalamt=0;
        decimal tcred=0;
        decimal managefee=0;
        string shiptocur;
        datetime todate=Date.today();
        string dt=todate.format('yyyyMMdd');
        string sapid;
        string classcode;
        decimal curencyRate=0;
        try{
            
            
            WC_Claim__c cl1 = [select id,WC_Product_Model__c, WC_Product_Model__r.WC_Product_Group__r.id,WC_ClaimType__c, Account__r.id, 
                               WC_Claim_Origin_Country_Code__c,WC_Purchase_Date__c,
                               CurrencyIsoCode,WC_Product_Model__r.Main_Article_Group_Code__c,WC_FCP_Plus_Price__c, 
                               Account__r.WC_Ship_To_Partner__c,WC_Product_Model__r.Name,WC_Has_Extended_Warranty__c,
                               WC_Product_Model__r.Article_Group_Code__c,WC_Total_Credit_Amount_Cur__c,WC_Claim_Country__c,
                               WC_Consumer_EmailAddr__c,WC_Consumer_Country__c,WC_Extended_Warranty_Identification__c,
                               WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Sales_Organization__c,WC_Credit_Domain__c,
                               WC_Claim_Origin__c,WC_Consumer_Zip_Code__c,
                               Account__r.WC_SPM_Customer_Group__c,WC_Associated_Product_Group_id__c,WC_Status__c,WC_ConfigSetting_Vendor__c,
                               WC_Description__c ,WC_Vendor_SAP_Identification__c,
                               WC_Interim_Status__c,Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Sales_Organization__c,
                               WC_Consumer_Name__c,WC_Internal_Claimer_Acc__r.WC_Home_Address__CountryCode__s,
                               Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Distribution_Channel__c,WC_Reimbursement_Domain__c,
                               WC_Consumer_Address__c,WC_Production_number__c,
                               Account__r.WC_Ship_To_Partner__r.WC_Sales_Area__r.WC_Division__c,account__c, WC_Internal_Claimer_Acc__c,
                               account__r.wc_vendor_name__c,Account__r.WC_Country__c,
                               WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Distribution_Channel__c,
                               WC_Voucher_Identification__c,WC_Consumer_Phone_Number__c,
                               WC_Claimer_Class_Code__c,WC_Management_Fees__c,WC_Management_Fees_EUR__c,
                               Account__r.WC_Management_Fees__c,WC_Internal_Claimer_Acc__r.WC_Language__c,
                               WC_Dealer_Ship_To_Identification__r.WC_Sales_Area__r.WC_Division__c,
                               WC_Internal_Claimer_Acc__r.WC_Ship_To_Partner__r.CurrencyIsoCode,
                               WC_In_Warranty__c,WC_Internal_Claimer_Acc__r.WC_Customer__r.WC_Customer_Classification_Code__c,
                               WC_Internal_Claimer_Acc__r.WC_Vendor_SAP_Id__c,
                               WC_Internal_Claimer_Acc__r.WC_Ship_To_SAP_Id__c,Name,WC_Dealer_Ship_To_Identification__c,
                               (select id, WC_Associated_Product_Group__r.Id,
                                                                                     WC_Home_Service_Amount__c,WC_Small_Material_Amount__c
                                                  , Labour_Amount__c,WC_Handling_Collection_Point__c,
                                                  WC_Handling_Product_Exchange_Amount__c,WC_Handling_Refund_Amount__c,CurrencyIsoCode,
                                                  WC_Handling_Repair_Amount__c, WC_Claims__c
                                                  from Claim_Reimbursements1__r limit 1)   from WC_Claim__c where id= :inputVar limit 1];
            
            if (cl1<> null ){
                shiptocur=cl1.WC_Internal_Claimer_Acc__r.WC_Ship_To_Partner__r.CurrencyIsoCode;
                fcp=(cl1.WC_FCP_Plus_Price__c!=null)?cl1.WC_FCP_Plus_Price__c:0;
                tcred=(cl1.WC_Total_Credit_Amount_Cur__c!=null)?cl1.WC_Total_Credit_Amount_Cur__c.setScale(2, RoundingMode.Half_Up):0;
                sapid=cl1.WC_Internal_Claimer_Acc__r.WC_Ship_To_SAP_Id__c;
                classcode=cl1.WC_Internal_Claimer_Acc__r.WC_Customer__r.WC_Customer_Classification_Code__c;
                if(cl1.Account__r.WC_Management_Fees__c!=null){
                    managefee=cl1.Account__r.WC_Management_Fees__c;
                    
                }
                else if (cl1.Account__r.WC_Management_Fees__c==null) {
                    List<WC_Claimer_Class__c> cc=[ select id, WC_Management_Fees__c from WC_Claimer_Class__c where 
                                            WC_Claimer_Class_Code__c=:cl1.WC_Claimer_Class_Code__c and WC_Country__c=: cl1.WC_Claim_Country__c]; 
                    if (!(cc.IsEmpty())){
                        for (WC_Claimer_Class__c cc1:cc)
                    managefee=cc1.WC_Management_Fees__c;
                    }
                    else {
                         managefee=0;
                    }
                }
                else {
                    managefee=0;
                }
            }

            
            
            
            WC_Claim__c cl=new WC_Claim__c();
            if (cl1.Claim_Reimbursements1__r<> null && cl1.WC_Status__c!='Rejected'){
                WC_ClaimReimbursement__c cr=cl1.Claim_Reimbursements1__r;
                map<string, decimal> spamt= new map<string, decimal> ();
                map<string, decimal>chargtypeval= new map<string, decimal>();    
                spamt=calculateSparePartsAmount( cl1, cl1.Account__r.WC_SPM_Customer_Group__c);
                chargtypeval=additionalCostChargeType(cl1,cl1.CurrencyIsoCode);   
                integer decimalVal=calculateDecimalPlace(cl1.Account__r.WC_Country__c);
                integer decimalValShipto=calculateDecimalPlace(cl1.WC_Claim_Country__c);
                cl.id=inputvar;
                cl.WC_Customer_Business_Area__c=custBusinessArea(sapid,classcode);
                cl.WC_Management_Fees__c= (managefee!=null)? managefee.setScale(decimalVal, RoundingMode.Half_Up) :0;
                cl.WC_Management_Fees_EUR__c=convertCurrency(cl1) * cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                
                map<string, object> soldtodet=new map<string, object>();
                soldtodet=soldtoconvCurrency(cl1.CurrencyIsoCode,cl1.WC_Dealer_Ship_To_Identification__c);
                cl.WC_Total_Credit_Amount_Sold_to__c=(decimal) soldtodet.get('rate')* tcred;
                cl.WC_Sold_to_Currency__c=(string) soldtodet.get('currency');
                cl.WC_Sold_to_Language__c=(string) soldtodet.get('language');
                cl.WC_Sold_to_Country__c=(string) soldtodet.get('country');
                cl.wc_Spare_Part_charges_cur__c=(spamt.get('ext')!=null)? spamt.get('ext').setScale(decimalVal, RoundingMode.Half_Up):0 ;
                cl.wc_Additional_Cost_Categories_Charges_cu__c= calculateAdditionalCostCategoryAmount(cl1, cl1.CurrencyIsoCode).setscale(decimalVal, RoundingMode.Half_Up);
                cl.wc_Spare_Part_charges_CONQ__c=(spamt.get('int')!=null)? spamt.get('int').setScale(decimalVal, RoundingMode.Half_Up):0;
                cl.WC_FCP_Plus_Price__c=(fcp!=null)? fcp:0;
                
                                if (cl1.WC_ClaimType__c == 'R') {
                                    if (cr.CurrencyIsoCode==cl1.CurrencyIsoCode){
                     cl.wc_Labour_charges_cur__c=(cr.Labour_Amount__c!=null)? cr.Labour_Amount__c.setScale(decimalVal, RoundingMode.Half_Up): 0;    
                    cl.wc_Home_Service_charges_cur__c=(cr.WC_Home_Service_Amount__c!=null) ? cr.WC_Home_Service_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                    cl.wc_Small_Material_Charges_cur__c= (cr.WC_Small_Material_Amount__c!=null)? cr.WC_Small_Material_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0 ;
                    cl.wc_Handling_repair_charges_cur__c=(cr.WC_Handling_Repair_Amount__c !=null)? cr.WC_Handling_Repair_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                   
                }
                else{
                    cl.wc_Labour_charges_cur__c=(cr.Labour_Amount__c!=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode)).setScale(decimalVal, RoundingMode.Half_Up)* cr.Labour_Amount__c.setScale(2, RoundingMode.Half_Up): 0;    
                    cl.wc_Home_Service_charges_cur__c=(cr.WC_Home_Service_Amount__c!=null) ? (convertCurforCRD(cl1,cr.CurrencyIsoCode)).setScale(decimalVal, RoundingMode.Half_Up)* cr.WC_Home_Service_Amount__c.setScale(2, RoundingMode.Half_Up):0;
                    cl.wc_Small_Material_Charges_cur__c= (cr.WC_Small_Material_Amount__c!=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode)).setScale(decimalVal, RoundingMode.Half_Up)* cr.WC_Small_Material_Amount__c.setScale(2, RoundingMode.Half_Up):0 ;
                    cl.wc_Handling_repair_charges_cur__c=(cr.WC_Handling_Repair_Amount__c !=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode)).setScale(decimalVal, RoundingMode.Half_Up)* cr.WC_Handling_Repair_Amount__c.setScale(2, RoundingMode.Half_Up):0;
                    
                }
                    reimbursementAmount = cl.wc_Labour_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) + cl.wc_Spare_Part_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) + 
                        cl.wc_Home_Service_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) + cl.wc_Handling_repair_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) +
                        cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up)+cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up)+cl.wc_Small_Material_Charges_cur__c.setScale(2, RoundingMode.Half_Up) ;
                    totalamt=(reimbursementAmount!=null)? reimbursementAmount:0;
                    cl.wc_Total_Amount_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Total_Amount_CoNQ_cur__c=(totalamt - cl.wc_Spare_Part_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) )+ cl.wc_Spare_Part_charges_CONQ__c.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Handling_Product_Exchange_charges_cur__c=0;
                    cl.wc_Handling_Refund_Charges_cur__c=0;
                    cl.wc_Handling_Collection_Point_charges_cur__c=0; 
                    cl.WC_Handling_Voucher_Charges__c=0;                
                    
                }
                
                
                else if  (cl1.WC_ClaimType__c == '1' || cl1.WC_ClaimType__c == 'E') {
                    
                    if (cr.CurrencyIsoCode==cl1.CurrencyIsoCode){
                   
                    cl.wc_Handling_Product_Exchange_charges_cur__c=(cr.WC_Handling_Product_Exchange_Amount__c!=null)? cr.WC_Handling_Product_Exchange_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                   
                }
                else{
                    
                    cl.wc_Handling_Product_Exchange_charges_cur__c=(cr.WC_Handling_Product_Exchange_Amount__c!=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode))* cr.WC_Handling_Product_Exchange_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                    
                }
                    
                    reimbursementAmount = cl.wc_Handling_Product_Exchange_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) 
                        + cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up)+cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                    totalamt=(reimbursementAmount!=null)? reimbursementAmount:0;
                    
                    cl.wc_Total_Amount_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Total_Amount_CoNQ_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up) + fcp.setScale(decimalVal, RoundingMode.Half_Up);
                     cl.wc_Labour_charges_cur__c=0;    
                    cl.wc_Home_Service_charges_cur__c=0;
                    cl.wc_Small_Material_Charges_cur__c= 0 ;
                    cl.wc_Handling_repair_charges_cur__c=0;
                     cl.wc_Handling_Collection_Point_charges_cur__c=0;
                    cl.wc_Handling_Refund_Charges_cur__c=0;
                    cl.WC_Handling_Voucher_Charges__c=0; 
                }

                    if (cl1.WC_ClaimType__c == 'A' ){
                        
                        if (cr.CurrencyIsoCode==cl1.CurrencyIsoCode){
                   
                    cl.WC_Handling_Voucher_Charges__c=(cr.WC_Handling_Collection_Point__c!=null)? cr.WC_Handling_Collection_Point__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                   
                }
                else{
                    
                    cl.WC_Handling_Voucher_Charges__c=(cr.WC_Handling_Collection_Point__c!=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode))* cr.WC_Handling_Collection_Point__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                    
                }
                        
                        
                    reimbursementAmount = cl.WC_Handling_Voucher_Charges__c.setScale(decimalVal, RoundingMode.Half_Up) 
                        + cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up)+cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                    totalamt=(reimbursementAmount!=null)? reimbursementAmount:0;
                         cl.wc_Total_Amount_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Total_Amount_CoNQ_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up) + fcp.setScale(decimalVal, RoundingMode.Half_Up);
                     cl.wc_Labour_charges_cur__c=0;    
                    cl.wc_Home_Service_charges_cur__c=0;
                    cl.wc_Small_Material_Charges_cur__c= 0 ;
                    cl.wc_Handling_repair_charges_cur__c=0;
                     cl.wc_Handling_Collection_Point_charges_cur__c=0;
                    cl.wc_Handling_Refund_Charges_cur__c=0;
                   cl.wc_Handling_Product_Exchange_charges_cur__c=0;
                        
                       List< WC_Voucher__c >vou=new List<WC_Voucher__c>();
                        for (WC_Voucher__c v:[select id,WC_Credit_Amount__c  from WC_Voucher__c where WC_Voucher_Number__c=: cl1.WC_Voucher_Identification__c]){
                            v.WC_Claim_Number__c=cl1.name;
                            v.WC_Credit_Amount__c=cl1.WC_Total_Credit_Amount_Cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                            vou.add(v);
                        }
                        if(!vou.isEmpty()){ 
                            update vou;
                        }
                    }
                    
                
                else if (cl1.WC_ClaimType__c == 'C' ) {
                    if (cr.CurrencyIsoCode==cl1.CurrencyIsoCode){
                    
                    cl.wc_Handling_Collection_Point_charges_cur__c=(cr.WC_Handling_Collection_Point__c!=null)?cr.WC_Handling_Collection_Point__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                }
                else{
                    
                    cl.wc_Handling_Collection_Point_charges_cur__c=(cr.WC_Handling_Collection_Point__c!=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode))* cr.WC_Handling_Collection_Point__c.setScale(decimalVal, RoundingMode.Half_Up):0;

                    
                }
                    reimbursementAmount = cl.wc_Handling_Collection_Point_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) 
                        + cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up)+cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                    totalamt=(reimbursementAmount!=null)? reimbursementAmount:0;
                    cl.wc_Total_Amount_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Total_Amount_CoNQ_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up)+ fcp.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Labour_charges_cur__c= 0;    
                    cl.wc_Home_Service_charges_cur__c=0;
                    cl.wc_Small_Material_Charges_cur__c=0 ;
                    cl.wc_Handling_repair_charges_cur__c=0;
                    cl.wc_Handling_Product_Exchange_charges_cur__c=0;
                    cl.wc_Handling_Refund_Charges_cur__c=0;
                    cl.WC_Handling_Voucher_Charges__c=0; 
                }
                else if (cl1.WC_ClaimType__c == 'T' ) {
                    reimbursementAmount = cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up) +cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                    totalamt=(reimbursementAmount!=null)? reimbursementAmount:0;
                    cl.wc_Total_Amount_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Total_Amount_CoNQ_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Labour_charges_cur__c=0;    
                    cl.wc_Home_Service_charges_cur__c=0;
                    cl.wc_Small_Material_Charges_cur__c= 0 ;
                    cl.wc_Handling_repair_charges_cur__c=0;
                    cl.wc_Handling_Product_Exchange_charges_cur__c=0;
                    cl.wc_Handling_Refund_Charges_cur__c=0;
                    cl.wc_Handling_Collection_Point_charges_cur__c=0;
                    cl.WC_Handling_Voucher_Charges__c=0; 
                }
                else if (cl1.WC_ClaimType__c == 'F' ) {
                     if (cr.CurrencyIsoCode==cl1.CurrencyIsoCode){
                    
                    cl.wc_Handling_Refund_Charges_cur__c=(cr.WC_Handling_Refund_Amount__c!=null)? cr.WC_Handling_Refund_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                }
                else{
                   
                    cl.wc_Handling_Refund_Charges_cur__c=(cr.WC_Handling_Refund_Amount__c!=null)? (convertCurforCRD(cl1,cr.CurrencyIsoCode))* cr.WC_Handling_Refund_Amount__c.setScale(decimalVal, RoundingMode.Half_Up):0;
                }
                    reimbursementAmount = cl.wc_Handling_Refund_Charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up) + 
                        cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up)+
                        cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                    totalamt=(reimbursementAmount!=null)? reimbursementAmount:0;
                    cl.wc_Total_Amount_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                    cl.wc_Total_Amount_CoNQ_cur__c=totalamt.setScale(decimalVal, RoundingMode.Half_Up);
                     cl.wc_Labour_charges_cur__c=0;    
                    cl.wc_Home_Service_charges_cur__c=0;
                    cl.wc_Small_Material_Charges_cur__c=0 ;
                    cl.wc_Handling_repair_charges_cur__c=0;
                    cl.wc_Handling_Product_Exchange_charges_cur__c=0;
                    cl.wc_Handling_Collection_Point_charges_cur__c=  0;
                    cl.WC_Handling_Voucher_Charges__c=0; 
                }
                
                
                
                cl.currencyisocode=cl1.CurrencyIsoCode;    
                cl.WC_Spare_Part_charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Spare_Part_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Home_Service_charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Home_Service_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.wc_Small_Material_Charges__c= convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Small_Material_Charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Handling_Repair_Charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Handling_repair_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Handling_Product_Exchange_Charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Handling_Product_Exchange_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Handling_Collection_Point_charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Handling_Collection_Point_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Handling_Refund_Charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Handling_Refund_Charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Labour_Charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Labour_charges_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Additional_Cost_Categories_Charges__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Additional_Cost_Categories_Charges_cu__c.setScale(decimalVal, RoundingMode.Half_Up);


              cl.wc_FCP_plus_price_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up)* fcp.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Total_Credit_Amount__c=convertCurforTotalCred(shiptocur).setScale(decimalVal, RoundingMode.Half_Up)* tcred.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Amount_Addi_Labor__c= (chargtypeval.get(al)!=null)? chargtypeval.get(al).setScale(decimalVal, RoundingMode.Half_Up):0 ;
                cl.WC_Amount_Home_service__c= (chargtypeval.get(hs)!=null)? chargtypeval.get(hs).setScale(decimalVal, RoundingMode.Half_Up):0 ;  
                cl.WC_Amount_Other_Per_Unit__c=(chargtypeval.get(opu)!=null)? chargtypeval.get(opu).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Amount_Other_Per_Value__c=(chargtypeval.get(opv)!=null)? chargtypeval.get(opv).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Pick_Up_Service_per_value__c=(chargtypeval.get(pps)!=null)? chargtypeval.get(pps).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Amount_Public_Transport_Consumer__c=(chargtypeval.get(ptc)!=null)? chargtypeval.get(ptc).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Amount_Refund_per_unit__c=(chargtypeval.get(rpu)!=null)? chargtypeval.get(rpu).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Amount_Pickup_service_per_unit__c=(chargtypeval.get(pspu)!=null)? chargtypeval.get(pspu).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Spare_Part_sundries_per_unit__c=(chargtypeval.get(sppu)!=null)? chargtypeval.get(sppu).setScale(decimalVal, RoundingMode.Half_Up):0 ;   
                cl.WC_Spare_part_sundries_Per_Value__c=(chargtypeval.get(sppv)!=null)? chargtypeval.get(sppv).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Transport_per_Unit__c=(chargtypeval.get(tpu)!=null)? chargtypeval.get(tpu).setScale(decimalVal, RoundingMode.Half_Up):0 ;   
                cl.WC_Transport_per_Value__c=(chargtypeval.get(tpv)!=null)? chargtypeval.get(tpv).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Transport_Voucher_1__c=(chargtypeval.get(tv)!=null)? chargtypeval.get(tv).setScale(decimalVal, RoundingMode.Half_Up):0 ; 
                cl.WC_Addi_Labor_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Addi_Labor__c.setScale(decimalVal, RoundingMode.Half_Up);    
                cl.WC_Home_service_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Home_service__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Others_Per_Unit_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Other_Per_Unit__c.setScale(decimalVal, RoundingMode.Half_Up);      
                cl.WC_Others_Per_Value_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Other_Per_Value__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Pick_Up_Service_per_value_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Pick_Up_Service_per_value__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Pickup_service_per_unit_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Pickup_service_per_unit__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Public_Transport_Consumer_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Public_Transport_Consumer__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Refund_per_unit_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Amount_Refund_per_unit__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Spare_part_sundries_per_unit_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Spare_Part_sundries_per_unit__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Transport_per_Unit_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Transport_per_Unit__c.setScale(decimalVal, RoundingMode.Half_Up);  
                cl.WC_Transport_Voucher_1_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Transport_Voucher_1__c.setScale(decimalVal, RoundingMode.Half_Up);      
                cl.WC_Transport_per_Value_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Transport_per_Value__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Spare_part_sundries_Per_Value_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Spare_part_sundries_Per_Value__c.setScale(decimalVal, RoundingMode.Half_Up);     


                cl.WC_Management_Fees_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Management_Fees__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Total_Amount__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Total_Amount_cur__c.setScale(decimalVal, RoundingMode.Half_Up);
                cl.WC_Total_Amount_CoNQ__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.wc_Total_Amount_CoNQ_cur__c.setScale(decimalVal, RoundingMode.Half_Up);    
                cl.WC_Handling_Voucher_charges_EUR__c=convertCurrency(cl1).setScale(decimalVal, RoundingMode.Half_Up) * cl.WC_Handling_Voucher_Charges__c.setScale(decimalVal, RoundingMode.Half_Up);
                if (cl1.WC_Status__c!='Rejected' && ( cl1.WC_Interim_Status__c=='Case Created' ||cl1.WC_Interim_Status__c=='Business Rules Completed') )
                {
                    
                    cl.WC_Status__c='Valorised';
                    cl.WC_Claim_Result__c = 'Accepted';
                    cl.wc_Valorisation_Deleted_Date__c=system.now();
                }
                
                cl.WC_Interim_Status__c='Valorization Completed'; 
                
                
                
            }
            else if (cl1.WC_Status__c=='Rejected'){
                updateclaimforrejection(inputvar,sapid,classcode);
                
                
            }
            
            if (cl.wc_Total_Amount_cur__c==0 ){
                cl.WC_PO_Exclusion__c='POZ'+dt;
                
            }
            else {
                cl.WC_PO_Exclusion__c=poExclusion(cl1);
               
            }
            if (cl.WC_PO_Exclusion__c!=null){
                cl.WC_POExclusion__c=true;
            }
            
            if (cl.Id!=null){
                update cl;
            }            
        }
        
        catch(exception e){
            system.debug('exception in line ' +e.getMessage() + ' - Line Number : ' + e.getLineNumber() );
            WC_ErrorLoggerClass.createErrorLog('WCMS','','WC_Utilities_Valorisation',e,'Valorisation',inputVar,'Valorisation');
            WC_Claim__c objClaimNew = new WC_Claim__c();
            objClaimNew.id=inputVar;
            objClaimNew.WC_Status__c='Wait';
			objClaimNew.WC_CalloutError__c=e.getMessage(); // Added for Storing exception message on Claim Record
            update(objClaimNew);
        }
    }
    
    
    public static decimal calculateAdditionalCostCategoryAmount(wc_claim__c cl1, string clcur) {
        decimal amount=0;
        
        List<WC_Claim_Additional_Cost_Category__c> addcost=[select Id, WC_Claims__r.id,CurrencyIsoCode,
                                                            WC_Additional_Cost_Categories_Charges__c from
                                                            WC_Claim_Additional_Cost_Category__c where WC_Claims__c =:cl1.id];
        if (addcost.size()>0){
            for (WC_Claim_Additional_Cost_Category__c adcostcat:addcost ){ 
                if (adcostcat.CurrencyIsoCode==clcur){
                    amount+=adcostcat.WC_Additional_Cost_Categories_Charges__c;
                }
                else{
                    amount+=adcostcat.WC_Additional_Cost_Categories_Charges__c * convertCurforCRD(cl1,adcostcat.CurrencyIsoCode);
                }
            }
            
        }
        else {
            amount=0;
        }
        
        return amount;
    }
    
    public static map<string,decimal> calculateSparePartsAmount(WC_Claim__c cl1,string spm) {// get whole object for claim 
        set<id> product2id=new set<id>();
        map<id,decimal> spint=new map<id,decimal>();
        map<id,decimal> spxt=new map<id,decimal>();
        decimal famxt=0;
        decimal uplift;
        decimal maxUpl;
        map<id,decimal> quantity=new map<id,decimal>();
        id accountIDS;
        decimal subtotal;
        decimal subt;
        decimal fcatp=0;
        decimal famint=0;
        map< string, decimal> amt= new map< string, decimal>();
        decimal discount;
        
        List<WC_Claim_Repair_Data__c> claimitem=[select id, WC_Spare_Part__c,WC_Claims__r.Account__r.id, 
                                                 WC_Spare_Part__r.WC_Main_Article_Group_Code__c,
                                                 WC_Quantity__c, WC_Claims__c,WC_Internal_Price__c,WC_External_Price__c,
                                                 WC_Claims__r.CurrencyIsoCode,WC_Claims__r.Account__r.WC_Maximum_Amount_For_UpliftOfSpareParts__c, 
                                                 WC_Claims__r.Account__r.WC_Uplift_For_Spare_Parts__c ,  
                                                 WC_Price_Sales_Area__r.CurrencyIsoCode,WC_Spare_Part__r.WC_Article_Group_Code__c
                                                 from WC_Claim_Repair_Data__c  
                                                 where WC_Claims__c=:cl1.Id and WC_Claimable__c=true];
        
        
            
            
        
        if (claimitem.size()>0){
            for (WC_Claim_Repair_Data__c clitem:claimitem){
                product2id.add(clitem.WC_Spare_Part__c);
                
                accountIDS=cl1.Account__r.id;
                uplift=(clitem.WC_Claims__r.Account__r.WC_Uplift_For_Spare_Parts__c!=null)? clitem.WC_Claims__r.Account__r.WC_Uplift_For_Spare_Parts__c:0;//check for this one 
                maxUpl=(clitem.WC_Claims__r.Account__r.WC_Maximum_Amount_For_UpliftOfSpareParts__c!=null)?clitem.WC_Claims__r.Account__r.WC_Maximum_Amount_For_UpliftOfSpareParts__c:0;
                quantity.put(clitem.id,clitem.WC_Quantity__c);//quantity can be different ?
                if (clitem.WC_Price_Sales_Area__r.CurrencyIsoCode==cl1.CurrencyIsoCode){
                    spint.put(clitem.id,clitem.WC_Internal_Price__c);
                    spxt.put(clitem.id,clitem.WC_External_Price__c);
                    
      
                }
                else {
                    spint.put(clitem.id,(clitem.WC_Internal_Price__c)*(convertCurforCRD(cl1,clitem.WC_Price_Sales_Area__r.CurrencyIsoCode)));
                    spxt.put(clitem.id,(clitem.WC_External_Price__c)*(convertCurforCRD(cl1,clitem.WC_Price_Sales_Area__r.CurrencyIsoCode)));
                    
                }
                
                  if (spm  <> null){
                for ( WC_DiscountMatrix__mdt discountmatrix:[select id ,WC_Discount__c from
                                                             WC_DiscountMatrix__mdt where
                                                             WC_Main_Article_Group__c=:clitem.WC_Spare_Part__r.WC_Main_Article_Group_Code__c and
                                                             WC_Article_Group__c=:clitem.WC_Spare_Part__r.WC_Article_Group_Code__c
                                                             and WC_SPM_Customer_Group__c=:spm
                                                             limit 1  ]){
                                                                 
                                                                 discount=discountmatrix.WC_Discount__c;
                                                             }
            }
            else{
                discount=0;
            }
                
            }
            
            //change the code 
            for (WC_Claim_Repair_Data__c crd :claimitem){
                if (spxt.containskey(crd.id) && discount>0 ){
                    subtotal=((spxt.get(crd.id))-(spxt.get(crd.id)*(discount/100)));
                }
                else {
                    subtotal=(spxt.get(crd.id));
                }
                if (uplift<> null){
                    
                    fcatp=subtotal*(uplift/100);
                }
                else {
                    fcatp=subtotal;
                }
                
                //if claimer.uplift is not blank/null then this else cat=subtotal
                
                if (maxUpl<> null  && maxUpl>0){
                    if(fcatp<maxUpl){
                    
                    famxt+=(subtotal+fcatp)*quantity.get(crd.id);
                    }
                    else{
                        famxt+=(subtotal+maxUpl)*quantity.get(crd.id);
                    }
                }
                else {
                    famxt+=(subtotal+fcatp)*quantity.get(crd.id);
                }
                amt.put('ext', famxt);
                if (spint.containskey(crd.id) && discount>0 ){
                    subt=((spint.get(crd.id))-(spint.get(crd.id)*(discount/100)));
                }
                else {
                    subt=(spint.get(crd.id));
                }
                
                if (uplift<> null){
                    fcatp=subt*(uplift/100);
                }
                else {
                    fcatp=subt;
                }
                //if claimer.uplift is not blank/null then this else cat=subtotal
                 if (maxUpl<> null  && maxUpl>0){
                if (fcatp<Maxupl){
                    famint+=(subt+fcatp)*quantity.get(crd.id);
                }
                     else{
                        famint+=(subt+maxUpl)*quantity.get(crd.id);
                    }
                 }
                else {
                    famint+=(subt+fcatp)*quantity.get(crd.id);
                }
                amt.put('int', famint);
                
            }
        }
        return amt;
    }
    
    
    public static decimal convertCurrency(WC_Claim__c cla) {
        Decimal cRate=0;
        List<WC_Currency_Conversion_Rates__mdt> curcon = [SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                                                          WHERE WC_From_Currency__c = :cla.CurrencyIsoCode and WC_To_Currency__c='EUR'];
        
        if (curcon.size()!=0 && cla.CurrencyIsoCode<>'EUR' ) {
            for (WC_Currency_Conversion_Rates__mdt cur:curcon){
                cRate = cur.WC_Currency_Rate__c / cur.WC_Quotation_Qer__c ;
            }
        }
        else {
            cRate=1;
        }
        return cRate;
    }
    
    public static string poExclusion(WC_Claim__c cla){
        string pox;
        datetime todate=Date.today();
        string dt=todate.format('yyyyMMdd');
        List< WC_Domain_Classification__mdt> cred=new List <WC_Domain_Classification__mdt>([select id,WC_Exclusion_Purchase_Order__c  
                                                                                            from WC_Domain_Classification__mdt
                                                                                            where DeveloperName=:cla.WC_Reimbursement_Domain__c and WC_Exclusion_Purchase_Order__c=true]);
        
        List<WC_Claimer_Configuration__c> ccc=new List<WC_Claimer_Configuration__c>([select id,WC_Exclusion_Purchase_Order__c from WC_Claimer_Configuration__c where 
                                                                                     WC_Account_Claimer__c=:cla.WC_ConfigSetting_Vendor__c and
                                                                                     WC_Country__c=:cla.WC_Claim_Country__c
                                                                                     and WC_Exclusion_Purchase_Order__c=true ]);
        
        List<Account> claimer=new List<account>([select id, WC_Exclusion_Purchase_Order__c from account where 
                                                 RecordType.name='Claimer' and id=: cla.Account__c
                                                 and WC_Exclusion_Purchase_Order__c=true  ]);
        
        if (cred.size()<> 0 || ccc.size()<> 0 || claimer.size()<> 0 ){
            pox='POX'+dt;
            
        }
        
        return pox;
    }
    
    public static map<string,decimal> additionalCostChargeType(wc_Claim__c cl1, string clcur)
    {
        map<string,decimal> amt=new map<string,decimal>();
        List<WC_Claim_Additional_Cost_Category__c> addcost=[select Id, WC_Claims__r.id,WC_Charging_Type__c,CurrencyIsoCode,
                                                            WC_Additional_Cost_Categories_Charges__c,
                                                            WC_Unit_Price__c, WC_Quantity__c from
                                                            WC_Claim_Additional_Cost_Category__c where WC_Claims__c =:cl1.id ];
        
        for (WC_Claim_Additional_Cost_Category__c cacc:addcost)
        {
            if (cacc.CurrencyIsoCode==clcur){
                if (cacc.WC_Charging_Type__c=='SC01'){
                    amt.put(pspu,cacc.WC_Additional_Cost_Categories_Charges__c);
                    
                }
                else if (cacc.WC_Charging_Type__c=='SC02'){
                    amt.put(tpu,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC03'){
                    amt.put(sppu,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC04'){
                    amt.put(pps,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC05'){
                    amt.put(tpv,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                
                else if (cacc.WC_Charging_Type__c=='SC06'){
                    amt.put(sppv,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC07'){
                    amt.put(opv,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                
                else if (cacc.WC_Charging_Type__c=='SC08'){
                    amt.put(opu,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                
                else if (cacc.WC_Charging_Type__c=='SC10'){
                    amt.put(tv,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC15'){
                    amt.put(al,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC19'){
                    amt.put(rpu,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC93'){
                    amt.put(ptc,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
                else if (cacc.WC_Charging_Type__c=='SC94'){
                    amt.put(hs,cacc.WC_Additional_Cost_Categories_Charges__c);
                }
            }
            else {
              
                if (cacc.WC_Charging_Type__c=='SC01'){
                    amt.put(pspu,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                    
                }
                else if (cacc.WC_Charging_Type__c=='SC02'){
                    amt.put(tpu,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC03'){
                    amt.put(sppu,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC04'){
                    amt.put(pps,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC05'){
                    amt.put(tpv,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                
                else if (cacc.WC_Charging_Type__c=='SC06'){
                    amt.put(sppv,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC07'){
                    amt.put(opv,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                
                else if (cacc.WC_Charging_Type__c=='SC08'){
                    amt.put(opu,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                
                else if (cacc.WC_Charging_Type__c=='SC10'){
                    amt.put(tv,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC15'){
                    amt.put(al,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC19'){
                    amt.put(rpu,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC93'){
                    amt.put(ptc,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }
                else if (cacc.WC_Charging_Type__c=='SC94'){
                    amt.put(hs,cacc.WC_Additional_Cost_Categories_Charges__c*convertCurforCRD(cl1,cacc.CurrencyIsoCode));
                }     
            }
        }
        
        
        return amt;
    }
    
    public static void updateclaimforrejection(id clid, string sapid, string classcode){
        datetime todate=Date.today();
        string dt=todate.format('yyyyMMdd');
        wc_claim__c cl=new wc_claim__c();
         
                cl.id=clid;
                cl.wc_Labour_charges_cur__c=0;
                cl.wc_Spare_Part_charges_cur__c=0;
                cl.wc_Home_Service_charges_cur__c=0;
                cl.wc_Small_Material_Charges_cur__c= 0 ;
                cl.wc_Handling_repair_charges_cur__c=0;
                cl.wc_Handling_Product_Exchange_charges_cur__c=0;
                cl.wc_Handling_Refund_Charges_cur__c=0;
                cl.wc_Handling_Collection_Point_charges_cur__c=0;
                cl.wc_Additional_Cost_Categories_Charges_cu__c= 0;
                cl.wc_Spare_Part_charges_CONQ__c=0;                 
                cl.WC_Spare_Part_charges__c=0;
                cl.WC_Home_Service_charges__c=0;
                cl.wc_Small_Material_Charges__c=0;
                cl.WC_Handling_Repair_Charges__c=0;
                cl.WC_Handling_Product_Exchange_Charges__c=0;
                cl.WC_Handling_Collection_Point_charges__c=0;
                cl.WC_Handling_Refund_Charges__c=0;
                cl.WC_Labour_Charges__c=0;
                cl.WC_Additional_Cost_Categories_Charges__c=0;
                cl.wc_FCP_plus_price_EUR__c=0;
                cl.WC_Total_Credit_Amount__c=0;  
                cl.WC_Amount_Addi_Labor__c= 0;
                cl.WC_Amount_Home_service__c=0 ;  
                cl.WC_Amount_Other_Per_Unit__c=0 ; 
                cl.WC_Amount_Other_Per_Value__c=0 ; 
                cl.WC_Amount_Pickup_service_per_unit__c=0 ; 
                cl.WC_Amount_Public_Transport_Consumer__c=0; 
                cl.WC_Amount_Refund_per_unit__c=0 ; 
                cl.WC_Pick_Up_Service_per_value__c=0 ; 
                cl.WC_Spare_Part_sundries_per_unit__c=0 ;   
                cl.WC_Spare_part_sundries_Per_Value__c=0 ; 
                cl.WC_Transport_per_Unit__c=0 ;   
                cl.WC_Transport_per_Value__c=0 ; 
                
                cl.WC_Addi_Labor_EUR__c=0;    
                cl.WC_Home_service_EUR__c=0;  
                cl.WC_NTF_Check_EUR__c=0;
                cl.WC_Amount_NTF_Check__c=0;
                cl.WC_Others_Per_Unit_EUR__c=0;      
                cl.WC_Others_Per_Value_EUR__c=0;
                cl.WC_Pick_Up_Service_per_value_EUR__c=0;  
                cl.WC_Pickup_service_per_unit_EUR__c=0;  
                cl.WC_Public_Transport_Consumer_EUR__c=0;  
                cl.WC_Refund_per_unit_EUR__c=0;  
                cl.WC_Spare_part_sundries_per_unit_EUR__c=0;  
                cl.WC_Transport_per_Unit_EUR__c=0;  
                
                cl.WC_Transport_per_Value_EUR__c=0;
                cl.WC_Spare_part_sundries_Per_Value_EUR__c=0;
                
                
                cl.wc_Total_Amount_cur__c=0;
                cl.wc_Total_Amount_CoNQ_cur__c=0;
                
                cl.WC_Total_Credit_Amount__c=0;
                cl.WC_Total_Credit_Amount_Cur__c=0;
                cl.WC_Handling_Voucher_Charges__c=0;
                cl.WC_Handling_Voucher_charges_EUR__c=0;
                cl.wc_FCP_plus_price_EUR__c=0;
                cl.WC_FCP_Plus_Price__c=0; 
    
         cl.WC_Customer_Business_Area__c=custBusinessArea(sapid,classcode);
        cl.WC_Total_Amount__c=0;
        cl.WC_Total_Amount_CoNQ__c=0;    
         
                cl.WC_PO_Exclusion__c='POZ'+dt;
               
   
            if (cl.WC_PO_Exclusion__c!=null){
                cl.WC_POExclusion__c=true;
            }
        if (cl.Id!=null){
            
            
            update cl;
        }            
        
    }
    
    
    public static decimal shiptoconvCurrency(string claCur, string shiptocur) {
        Decimal cRate=0;
        List<WC_Currency_Conversion_Rates__mdt> curcon = [SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,
                                                          WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                                                          WHERE WC_From_Currency__c = :claCur and WC_To_Currency__c=:shiptocur];
                
        if (curcon.size()!=0 ) {
            for (WC_Currency_Conversion_Rates__mdt cur:curcon){
                cRate = cur.WC_Currency_Rate__c / cur.WC_Quotation_Qer__c ;
            }
        }
   
        else {

            cRate=1;
        }
        return cRate;
    } 
    
    public static decimal convertCurforCRD(WC_Claim__c cla, string psacur) {
        Decimal cRate=0;
        List<WC_Currency_Conversion_Rates__mdt> curcon = [SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,
                                                          WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                                                          WHERE WC_From_Currency__c = :psacur and WC_To_Currency__c=:cla.CurrencyIsoCode];
        
        if (curcon.size()!=0) {
            for (WC_Currency_Conversion_Rates__mdt cur:curcon){
                cRate = cur.WC_Currency_Rate__c / cur.WC_Quotation_Qer__c ;
            }
        }
        else {
            WC_Currency_Conversion_Rates__mdt cur=[SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,
                                                   WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                                                   WHERE WC_From_Currency__c = :psacur and WC_To_Currency__c='EUR' limit 1];
            if(cur!=null){                                       
                cRate = cur.WC_Currency_Rate__c / cur.WC_Quotation_Qer__c ;
                cur=[SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,
                     WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                     WHERE WC_From_Currency__c = 'EUR' and WC_To_Currency__c=:cla.CurrencyIsoCode limit 1];                                              
                if(cur!=null){                                       
                    cRate =cRate*( cur.WC_Currency_Rate__c / cur.WC_Quotation_Qer__c );    
                }
            }
            
        }
    
        return cRate;
    }
    
    public static decimal convertCurforTotalCred(string psacur) {
        Decimal cRate=0;
        List<WC_Currency_Conversion_Rates__mdt> curcon = [SELECT WC_Currency_Rate__c,WC_From_Currency__c,WC_To_Currency__c,
                                                          WC_Quotation_Qer__c  FROM WC_Currency_Conversion_Rates__mdt 
                                                          WHERE WC_From_Currency__c = :psacur and WC_To_Currency__c=:'EUR'];
        
        if (curcon.size()!=0) {
            for (WC_Currency_Conversion_Rates__mdt cur:curcon){
                cRate = cur.WC_Currency_Rate__c / cur.WC_Quotation_Qer__c ;
            }
        }
        else {
            cRate=1;
        }
        return cRate;
    }
    
    public static string custBusinessArea(string sapid, string classcode){
        string businesarea;
        
      List<WC_Customer_Business_Area__c>cba=[  select id,WC_Business_Area__c  from WC_Customer_Business_Area__c where
                                             WC_Ship_To_SAP_ID__c=:sapid ];
        if (cba.size()!=0){
            for(WC_Customer_Business_Area__c cb:cba)
            businesarea=cb.WC_Business_Area__c;
        }
        else{
            for(WC_Customer_Classification_Code__mdt  ccd:[select id, WC_Business_Area__c from WC_Customer_Classification_Code__mdt 
                                                           where DeveloperName=:classcode])
            {
                businesarea=ccd.WC_Business_Area__c;
            }
        }
        
        return businesarea;
        
    }
    
    //added for US 3896649
    
    public static integer calculateDecimalPlace(string country){
        decimal value=0;
        WC_Country_Config__mdt countryConfig=[select id,WC_Currency_number_of_decimal__c from WC_Country_Config__mdt 
                                              where WC_Country_ISO_Code__c =:country];
        value=countryConfig.WC_Currency_number_of_decimal__c;
        
        return (integer)value;
    }
      //added for US 3896649 ends
      
    
     /**
      * @description : Method to get Sold to related details
      * @param : String claim Currency , dealer ship to id
      * @return : map<string, object>
    */
    public static map<String, Object> soldtoconvCurrency(string claCur, id dealerid) {
        Decimal cRate=1.0;
        string soldtoCur;
        string soldtoLan;
        string country;    
        Map<String, Object> result = new Map<String, Object>();
        Account acct=[SELECT id, WC_Customer_Name__r.WC_Sales_Area__r.name,
                      WC_Customer_Name__r.CurrencyIsoCode, WC_Customer_Name__r.id ,WC_Customer_Name__r.WC_Language__c,
                      WC_Ship_To_Partner__r.WC_Sales_Area__r.name ,WC_Customer_Name__r.WC_Home_Address__CountryCode__s
                      FROM account WHERE WC_Ship_To_Partner__c=:dealerid
                      AND RecordType.name='Claimer' and WC_Status__c ='Active'  LIMIT 1]??null;
        
        if(acct!=null){
            soldtoCur=acct.WC_Customer_Name__r.CurrencyIsoCode;
            soldtoLan= acct.WC_Customer_Name__r.WC_Language__c;
            country=acct.WC_Customer_Name__r.WC_Home_Address__CountryCode__s;
            
            if(soldtoCur!='EUR' ){
                cRate= shiptoconvCurrency(claCur,'EUR');
                cRate=cRate*(shiptoconvCurrency('EUR',soldtoCur));
            }
            else if (claCur<>'EUR'){
                cRate=shiptoconvCurrency(claCur,soldtoCur);
            }
            else {
                cRate=1.0;
            }   
            result.put('currency',soldtoCur);
            result.put('language',soldtoLan);
            result.put('rate',cRate);
            result.put('country',country);
        }
        return result; 
    }
}