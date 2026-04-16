/**
@Classname :       B2C_Search_Hybris_Orders_Class
@Description :     This class is written to render data on Aura page for showing order details.
@Author:           Anjali Shukla
@Last Modified:    14/09/2017
*26/05/2021				Srijan Saurya 		    US#1362791 : Added 'public' before List<WrapperProdDetailsController> prodDetailsList{ get;set;} 'To make an Apex property readable outside the Apex class
*29/03/2022        		Srijan Saurya			US#1892902 : Added accEmailInSearch function to auto populate Account email
**/
global inherited sharing class B2C_Search_Hybris_Orders_Class { 
    @AuraEnabled
    public static List<WrapperOrderDetailsController> wrapDetail{get;set;}
    
    /**
@Description: Wrapper class for Order Overview details
@Author : Anjali Shukla
**/  
    
    public class WrapperDemoController{
        
        @AuraEnabled
        public String OrderNumber{get;set;}
        @AuraEnabled
        public String DatePlaced{get;set;}
        @AuraEnabled
        public String OrderStatus{get;set;}
        @AuraEnabled
        public Double OrderAmount{get;set;}
        @AuraEnabled
        public String Store{get;set;}
        @AuraEnabled
        public String Site{get;set;}
        
        public WrapperDemoController(String OANumber,String datePlcd,String OrdStat,Double OAAmount,String Str,String St){
            this.OrderNumber = OANumber;
            this.DatePlaced = datePlcd;
            this.OrderStatus = OrdStat;
            this.OrderAmount = OAAmount;
            this.Store = Str;
            this.Site = St;
        }   
    } 
    
    /**
@Description: Wrapper class for product list of an order
@Author : Anjali Shukla
**/  
    public class WrapperProdDetailsController{
        
        @AuraEnabled
        public String prodName{get;set;}
        @AuraEnabled
        public Integer quantity{get;set;}
        @AuraEnabled
        public String Status{get;set;}
        @AuraEnabled
        public String statusDate{get;set;}
        @AuraEnabled
        public String track{get;set;}
        @AuraEnabled
        public String trackUrl{get;set;}
        
        public WrapperProdDetailsController(String name,Integer quan,String st,String sDate, String tr, String urlTrack){
            this.prodName = name;
            this.quantity = quan;
            this.Status = st;
            this.track = tr;
            this.statusDate = sDate;
            this.trackUrl = urlTrack;
        }   
    } 
    
    /**
@Description: Wrapper class for order details
@Author : Anjali Shukla
**/
    public class WrapperOrderDetailsController{
        
        @AuraEnabled
        public String OrderNumber{get;set;}
        @AuraEnabled
        public String DatePlaced{get;set;}
        @AuraEnabled
        public String OrderStatus{get;set;}
        @AuraEnabled
        public String DelStatusNew{get;set;}
        
        @AuraEnabled
        public String Store{get;set;}
        @AuraEnabled
        public String Site{get;set;}
        @AuraEnabled
        public String OrderAmount{get;set;}
        @AuraEnabled
        public String OrderDiscount{get;set;}
        @AuraEnabled
        public String DelName{get;set;}
        @AuraEnabled
        public String DelAddress{get;set;}
        @AuraEnabled
        public String DelCode{get;set;}
        @AuraEnabled
        public String DelCity{get;set;}
        @AuraEnabled
        public String DelUUID{get;set;}
        @AuraEnabled
        public String DelPhone{get;set;}
        @AuraEnabled
        public String DelCountry{get;set;}
        @AuraEnabled
        public String DelMode{get;set;}
        @AuraEnabled
        public String DelState{get;set;}
        @AuraEnabled
        public String DelFirstName{get;set;}
        @AuraEnabled
        public String DelLastName{get;set;}
        @AuraEnabled
        public String uEmail{get;set;}
        @AuraEnabled
        public List<String> promotions{get;set;}
        @AuraEnabled
        public List<String> vouchers{get;set;}
        //US#1362791 : Added 'public' before List<WrapperProdDetailsController> prodDetailsList{ get;set;} 'To make an Apex property readable outside the Apex class
        @AuraEnabled
        public List<WrapperProdDetailsController> prodDetailsList{ get;set;}
        
        public WrapperOrderDetailsController(String OANumber,String datePlcd,String OrdStat,String Str,String St,
                                             String OAAmount, String disc, String name, String add, String pCode,
                                             String city, String uuid, String phn, String cnty, String status,String mode, String state, 
                                             String firstName, String lastName, String mail, List<String> prom, List<String> vch, 
                                             List<WrapperProdDetailsController> prods){
                                                 this.OrderNumber = OANumber;
                                                 this.DatePlaced = datePlcd;
                                                 this.OrderStatus = OrdStat;
                                                 this.OrderAmount = OAAmount;
                                                 this.DelStatusNew = status;
                                                 this.Store = Str;
                                                 this.Site = St;
                                                 this.OrderDiscount = disc;
                                                 this.DelName = name;
                                                 this.DelAddress = add;
                                                 this.DelCode = pCode;
                                                 this.DelCity = city;
                                                 this.DelUUID = uuid;
                                                 this.DelPhone = phn;
                                                 this.DelCountry = cnty;
                                                 this.DelState = state;
                                                 this.DelFirstName = firstName;
                                                 this.DelLastName = lastName;
                                                 this.uEmail = mail;
                                                 this.promotions = prom;
                                                 this.vouchers = vch;
                                                 this.prodDetailsList = prods;
                                                 this.DelMode = mode;
                                             }   
    } 
    
    public class caseExceptionWrapper{
        @AuraEnabled 
        public String cs;
        @AuraEnabled 
        public String exceptionMessage;
        
        public caseExceptionWrapper(String cs, String exceptionMessage){
            this.cs = cs;
            this.exceptionMessage = exceptionMessage;
        }
    }
    
    @AuraEnabled
    public Static Boolean checkEmail(String emailCheck){
        
        Boolean validEmail = true;
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher MyMatcher = MyPattern.matcher(emailCheck);
        
        if (!MyMatcher.matches()) 
            validEmail = false;
        return validEmail;
    }
    
    
    /**
@Description: Method to render values to Order overview table
@Param :   Email id
@return : list<WrapperDemoController>
@Author : Anjali Shukla
**/ 
    @AuraEnabled    
    public static list<WrapperDemoController> getOrderOverview(String enteredEmail){ 
        
        String placedDate;
        
        list<WrapperDemoController> wrapList =new list<WrapperDemoController>();
        B2C_HybrisServices ServiceClass = new B2C_HybrisServices(); 
        string temp = B2C_HybrisServices.authenticate();
        if(temp != null){
            B2C_HybrisOrderOverviewResponseHandler.B2C_HybrisOrderOverviewResponse orders = ServiceClass.getOrders(temp,enteredEmail);
            if(orders.Orders != null){
                
                for(integer i=0;i<orders.Orders.size();i++){
                    placedDate = orders.Orders[i].placed;
                    placedDate = placedDate.replace('T', ' ');
                    placedDate = placedDate.split('\\+')[0];
                    
                    
                    wrapList.add(new WrapperDemoController(orders.Orders[i].code, placedDate, orders.Orders[i].statusDisplay, orders.Orders[i].total.Value, orders.Orders[i].store, orders.Orders[i].site));
                
                }
            }
            else
                wrapList =null;
        }
        else
            wrapList = null;
        
        return wrapList;
        
    }
    
    
    
    /**
@Description: Method to render values to order details section
@Param :   order number
@return : List<WrapperOrderDetailsController>
@Author : Anjali Shukla
**/
    @AuraEnabled    
    public static List<WrapperOrderDetailsController> getOrderNumberOverview(String enteredOrder){ 
        
        List<String> orderPromotions = new List<String>();
        List<String> orderVouchers = new List<String>();
        String delJainrainId = null;
        String createdDate = null;
        String statusDate = null;
        String delState;
        String delFirstName;
        String delLastName;
        String delStatusNew;
        String mode = null;
        String delName;
        String priceWithTax = null;
        String discount;
        String delLine1 = null;
        String pCode = null;
        String delTown = null;
        String delPhone = null;
        String delCountry = null;
        String userUid = null;
        
        //@AuraEnabled
        /*List<WrapperOrderDetailsController>*/ wrapDetail =new List<WrapperOrderDetailsController>();
        List<WrapperProdDetailsController> prodList = new List<WrapperProdDetailsController>();
        //deatilsToAssociate = new WrapperCopyToSF ();
        
        B2C_HybrisServices ServiceClass = new B2C_HybrisServices(); 
        string temp = B2C_HybrisServices.authenticate();
        if(temp != null){
            
            B2C_HybrisOrderDetailsRes.B2C_HybrisOrderDetails details = ServiceClass.getOrderDetails(temp,enteredOrder);
            
            if(details != null){
                if(details.deliveryAddress != null){
                    delName = details.deliveryAddress.firstName+' '+details.deliveryAddress.lastName;
                    if(details.deliveryAddress.region == null)
                    {
                        delState = 'NA';
                    }else{
                        delState =  details.deliveryAddress.region.isocode;
                    }
                    
                    delFirstName = details.deliveryAddress.firstName;
                    delLastName = details.deliveryAddress.lastName;
                    delLine1 = details.deliveryAddress.line1;
                    pCode = details.deliveryAddress.postalCode;
                    delStatusNew = details.status;
                    delTown = details.deliveryAddress.town;
                    delPhone =  details.deliveryAddress.phone1;
                    if(details.deliveryAddress.country != null)
                        delCountry = details.deliveryAddress.country.isocode;
                }
                Boolean guest = details.guestCustomer;
                if(details.user != null) {
                    delJainrainId = details.user.janrainUUID;
                    userUid =  details.user.uid;
                    userUid = userUid.substring(userUid.lastIndexOf('|')+1); 
                }
                if(delJainrainId == null){
                    delJainrainId = 'NA'; 
                }
                if(details.totalPriceWithTax != null){
                    priceWithTax = details.totalPriceWithTax.formattedValue;
                }
                
                if(details.totalDiscounts != null){
                    discount = details.totalDiscounts.formattedValue;
                }
                
                if(details.appliedOrderPromotions != null){
                    for(integer i=0;i<details.appliedOrderPromotions.size();i++)
                    {
                        orderPromotions.add(details.appliedOrderPromotions[i].description);   
                    }
                }
                
                if(details.appliedVouchers != null){
                    for(integer i=0;i<details.appliedVouchers.size();i++)
                    {
                        orderVouchers.add(details.appliedVouchers[i].name);   
                    }
                }
                if(details.consignments != null){
                    for(integer i=0;i<details.consignments.size();i++)
                    {
                        //added if condition by nithin vemula to handle null pointer exception 
                        if(details.consignments[i].statusDate!=null){
                        statusDate = details.consignments[i].statusDate;
                        statusDate = statusDate.replace('T', ' ');
                        statusDate = statusDate.split('\\+')[0];
                        for(integer j=0;j<details.consignments[i].entries.size();j++){
                            prodList.add(new WrapperProdDetailsController(details.consignments[i].entries[j].orderEntry.product.code, details.consignments[i].entries[j].quantity, details.consignments[i].status, statusDate, details.consignments[i].trackingID, details.consignments[i].ordertrackUrl));
                            
                        	}
                    	}
                    }
                }
                
                if(details.unconsignedEntries != null){
                    for(integer i=0;i<details.unconsignedEntries.size();i++)
                    {
                        prodList.add(new WrapperProdDetailsController(details.unconsignedEntries[i].product.code, details.unconsignedEntries[i].quantity, null, null, null, null));
                        
                    }
                }
                
                if(details.created != null){ 
                    createdDate = details.created;
                    createdDate = createdDate.replace('T', ' '); 
                    createdDate = createdDate.split('\\+')[0];
                } 
                //added if condition by nithin vemula to handle null pointer exception 
                if(details.deliveryMode!=null){
                	mode = details.deliveryMode.name +' '+details.deliveryMode.description;
                }
                wrapDetail.add(new WrapperOrderDetailsController(details.code, createdDate, 
                                                                 details.statusDisplay, details.store, 
                                                                 details.site, priceWithTax, discount, 
                                                                 delName, delLine1, pCode, delTown, 
                                                                 delJainrainId, delPhone, delCountry,delStatusNew,
                                                                 mode, delState, delFirstName, delLastName,
                                                                 userUid, orderPromotions, orderVouchers, prodList));
                // deatilsToAssociate.orderNumber =details.code; 
            }
            else
                wrapDetail = null;
        }
        else
            wrapDetail = null;
        
        return wrapDetail;
        
    }
    
    
    @AuraEnabled    
    public static List<caseExceptionWrapper> associateCase (String caseId , string jsonOrderInfo, String prodCode){ 
        List<caseExceptionWrapper> ExcWrapper = new  List<caseExceptionWrapper>();
        String exc = null;
        User u = [SELECT id, Locale__c FROM User WHERE Id = :UserInfo.getUserId()];
        List<Locale__c> userLocale = [Select CCR_Language_Code__c from Locale__c where Name =:u.Locale__c];
        List<Product2> prodWithLocale = new List<Product2>();
        List<Product2> prodWithCountry = new List<Product2>();
        List<Account> a = new List<Account>();
        Case c = new Case();
        String uPhone = null;
        Boolean updateAccount = false;
        String uEmail = null;
        String uuid = null;
        try{
            List<WrapperOrderDetailsController> orderInfo = (List<WrapperOrderDetailsController>)JSON.deserialize(jsonOrderInfo,List<WrapperOrderDetailsController>.class);  
            if(caseid !=null && orderInfo != null && orderInfo.size()>0 ){
                c = [Select Id, Delivery_Address__c, Site__c, Store__c, Product__c From Case Where Id =:caseId Limit 1];
                
                c.Order_Number1__c = orderInfo[0].OrderNumber;
                /** US296914 - order status information coming from Hybris are visible to agents in XC **/
                c.Detailed_Order_Status__c = orderInfo[0].DelStatusNew;
                /** End **/
                if(orderInfo[0].DelAddress != null)
                    c.Delivery_Address__c = orderInfo[0].DelAddress;
                if(orderInfo[0].DelCity != null){
                    if(c.Delivery_Address__c != null)
                        c.Delivery_Address__c = c.Delivery_Address__c + ',';
                    c.Delivery_Address__c =c.Delivery_Address__c +  orderInfo[0].DelCity;
                }
               
                if(orderInfo[0].DelCountry != null){
                    if(c.Delivery_Address__c != null)
                        c.Delivery_Address__c = c.Delivery_Address__c + ',';
                    c.Delivery_Address__c =c.Delivery_Address__c +  orderInfo[0].DelCountry;
                }
                
                if(orderInfo[0].Site != null){
                    
                    c.Site__c = orderInfo[0].Site;
                }
                if(orderInfo[0].Store != null ){
                    c.Store__c = orderInfo[0].Store;
                }
                
                
                if(orderInfo[0].prodDetailsList != null && orderInfo[0].prodDetailsList.size()>0)
                {
                   
                    c.Tracking_Ids__c = '';
                    for(WrapperProdDetailsController prod : orderInfo[0].prodDetailsList){
                        if(c.Tracking_Ids__c != null && c.Tracking_Ids__c != '' && prod.track != null)
                            c.Tracking_Ids__c = c.Tracking_Ids__c + ', ';
                       if(prod.track != null)
                            c.Tracking_Ids__c = c.Tracking_Ids__c + prod.track;
                    } 
                }
                String fName =orderInfo[0].delFirstName ;
                String lName =orderInfo[0].delLastName ; 
                
                //Updated query by Nithin vemula as part of simplification Bug- 3064129 
                String sQuery = 'SELECT Id, PersonOtherCountry, personOtherCity, personOtherStreet, PersonMobilePhone, PersonEmail, UUID__c From Account WHERE ';

                if(orderInfo[0].DelUUID != null && orderInfo[0].DelUUID != 'NA'){
                    uuid = orderInfo[0].DelUUID;
                    sQuery += ' UUID__c = \'' + String.escapeSingleQuotes(uuid) + '\'' ;
                }                       

                if(orderInfo[0].uEmail != null){
                    uEmail = orderInfo[0].uEmail;
                    uEmail = uEmail.substring(uEmail.lastIndexOf('|')+1); 
                    if (uuid != null) {
                        sQuery += '  OR ';    
                    }
                    sQuery += ' PersonEmail = \'' + String.escapeSingleQuotes(uEmail) + '\'' ;
				}

                if(orderInfo[0].DelPhone != null ){
                    if (uEmail != null) {
                        sQuery += '  OR ';    
                    }
                    uPhone = orderInfo[0].DelPhone;
                    sQuery += ' PersonMobilePhone = \'' + String.escapeSingleQuotes(uPhone) + '\'';
                    sQuery += ' OR  PersonHomePhone = \'' + String.escapeSingleQuotes(uPhone) + '\'';
                    sQuery += ' OR  PersonOtherPhone = \'' + String.escapeSingleQuotes(uPhone) + '\'';
                    //sQuery += ' OR  Phone = \'' + String.escapeSingleQuotes(uPhone) + '\'';                    
				}
                                  
                sQuery += '  order by LastModifiedDate DESC Limit 1 ';								
				a = Database.query(sQuery);	
                
               	//added PersonEmail=: uEmail condition in where condition & replaced PersonHomePhone with PersonMobilePhone by Nithin Vemula on 21/02/2024
                //a = [SELECT Id, PersonOtherCountry, personOtherCity, personOtherStreet, PersonMobilePhone, PersonEmail, UUID__c From Account WHERE UUID__c =: uuid OR PersonEmail=: uEmail Limit 1];
                
                
                /* commented else part by nithin vemula as phone filter is not required for hybris order
                else{
                //replaced PersonHomePhone with PersonMobilePhone & removed 'firstName =: fName AND lastName =:lName' in where condition by Nithin Vemula on 21/02/2024
                a = [SELECT Id, PersonOtherCountry, personOtherCity, personOtherStreet, PersonMobilePhone, PersonEmail, UUID__c From Account WHERE (PersonEmail=: uEmail OR PersonMobilePhone=: uPhone OR PersonHomePhone=: uPhone)  limit 1];
                }*/
				
				//END : Code Optimization
                
               //Commented below code as we optimized below code as above: START
                  /*  if(orderInfo[0].DelUUID != null && orderInfo[0].DelUUID != 'NA'){
                        uuid = orderInfo[0].DelUUID;
                        a = [SELECT Id, PersonHomePhone, PersonEmail, UUID__c From Account WHERE UUID__c =: uuid Limit 1];
                    }
                    if(orderInfo[0].uEmail != null && a.size()<1){
                        
                        uEmail = orderInfo[0].uEmail;
                        uEmail = uEmail.substring(uEmail.lastIndexOf('|')+1); 
                        a = [SELECT Id, PersonHomePhone, PersonEmail, UUID__c From Account WHERE PersonEmail=: uEmail AND firstName =: fName AND lastName =:lName Limit 1];
                    }
                    if(orderInfo[0].DelPhone != null && a.size()<1){
                        uPhone = orderInfo[0].DelPhone;
                        a = [SELECT Id, PersonHomePhone, PersonEmail, UUID__c From Account WHERE PersonMobilePhone=: uPhone AND firstName =: fName AND lastName =:lName Limit 1];
                    }
                    if(orderInfo[0].DelPhone != null && a.size()<1){
                        uPhone = orderInfo[0].DelPhone;
                        a = [SELECT Id, PersonHomePhone, PersonEmail, UUID__c From Account WHERE PersonHomePhone=: uPhone AND firstName =: fName AND lastName =:lName Limit 1];
                    }*/
                 //Commented above code as we optized Above code code
                  
                    if(a!=null && a.size() > 0){
                        system.debug('Inside account Update'+a);
                        c.accountId = a[0].Id;
                        //replaced PersonHomePhone with PersonMobilePhone by Nithin Vemula on 21/02/2024
                        if(a[0].PersonMobilePhone == null || a[0].PersonMobilePhone ==''){
                            a[0].PersonMobilePhone = uPhone;
                            updateAccount = true;
                        }
                        if(a[0].PersonEmail == null || a[0].PersonEmail ==''){
                            a[0].PersonEmail = uEmail;
                            updateAccount = true;
                        }
                        if(a[0].UUID__c == null || a[0].UUID__c ==''){
                            a[0].UUID__c = uuid;
                            updateAccount = true;
                        }
                        //added by nithin
                        if(a[0].personOtherCity == null && orderInfo[0].DelCity != null){
                            a[0].personOtherCity = orderInfo[0].DelCity;
                            updateAccount = true;
                        }
                        if(a[0].personOtherStreet == null && orderInfo[0].DelAddress != null){
                            a[0].personOtherStreet = orderInfo[0].DelAddress;
                            updateAccount = true;
                        }
                        if(a[0].PersonOtherCountry == null && orderInfo[0].DelCountry != null){
                             Schema.DescribeFieldResult fieldResult = Account.PersonOtherCountrycode.getDescribe();
                        	List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                        	for( Schema.PicklistEntry f : ple){
                            if(f.getValue() == orderInfo[0].DelCountry){
                                a[0].PersonOtherCountry = f.getLabel();
                                updateAccount = true;
                                break; 
                            	}
                        	}
                            
                        }
                        //end of changes done by nithin
                        if(updateAccount == true)
                            update a[0];
                    	}
                	
                
                else{
                    Account acc = new Account();
                    acc.firstName = orderInfo[0].delFirstName;
                    acc.lastName = orderInfo[0].delLastName;
                    String cEmail = orderInfo[0].uEmail;
                    cEmail = cEmail.substring(cEmail.lastIndexOf('|')+1);
                    acc.PersonEmail= cEmail;
                    if(orderInfo[0].DelUUID!='NA' && orderInfo[0].DelUUID != null){
                    acc.UUID__c = orderInfo[0].DelUUID;}
                    acc.PersonMobilePhone = orderInfo[0].DelPhone;
                    if(orderInfo[0].DelAddress != null){
                        acc.personOtherStreet = orderInfo[0].DelAddress ;
                    }
                    if(orderInfo[0].DelCity != null){
                        acc.personOtherCity = orderInfo[0].DelCity;
                    }
                    
                    if(orderInfo[0].DelCountry != null){
                        Schema.DescribeFieldResult fieldResult = Account.PersonOtherCountrycode.getDescribe();
                        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
                        
                        for( Schema.PicklistEntry f : ple){
                            if(f.getValue() == orderInfo[0].DelCountry){
                               
                                acc.PersonOtherCountry = f.getLabel();
                                break; // added break for code optimization
                            }
                        } 
                    }
                   
                       insert acc;  
                   	   c.accountId = acc.Id;
                }
                
                
                if(prodCode != null || prodCode != ''){
                    List<Product2> prodList = [Select id, Name, ProductCode, Product_Country__c, Language__c from Product2 where Name=:prodCode AND isActive = true]; //Added isActive = true for code optimize of performance improvement
                    
                    
                    if(prodList != null && prodList.size()>0){
                        if(prodList.size() ==1)
                            c.Product__c = ProdList[0].id;
                        else{
                            for(product2 p : prodList){
                                if(userLocale != null && userLocale.size()>0){
                                    if(p.Language__c == userLocale[0].CCR_Language_Code__c)
                                        prodWithLocale.add(p);
                                }
                                if(p.Product_Country__c == orderInfo[0].DelCountry)
                                    prodWithCountry.add(p);
                            }
                            //modified below condition of if from  prodWithLocale.size()==1  to prodWithLocale.size() >0 and commented below if for code optimize for performance improvement 
                            if(prodWithLocale != null && prodWithLocale.size() >0){
                                c.Product__c = prodWithLocale[0].id;
                                
                            }
                            else if(prodWithCountry != null && prodWithCountry.size() >0){
                                c.Product__c = prodWithCountry[0].id;
                                
                            }
                            // commented below code under code optimization for performance improvement
                           /* if(prodWithLocale != null && prodWithLocale.size() >1){
                                c.Product__c = prodWithLocale[0].id;
                                
                            }
                            else if(prodWithCountry != null && prodWithCountry.size() > 1){
                                c.Product__c = prodWithCountry[0].id;
                                
                            }*/
                            else if( prodWithLocale.isEmpty() && prodWithCountry.isEmpty()) {
                                c.Product__c = prodList[0].id;
                                
                            }
                        }
                    }
                }
                 update c;
             
            }
        }
        catch(exception e){
            exc =  e.getMessage();
        }
       
        if(exc != null){
            exc = exc.substringAfter('first error:');
        }
        ExcWrapper.add(new caseExceptionWrapper(c.id, exc));
        
        return ExcWrapper;
    }
    /**
@Description: Method to auto populate account's email in search box
@Param :   case record id
@return : String
@Author : Srijan Saurya
**/
    @AuraEnabled    
    public static String accEmailInSearch(String recId){
        Account acc = [Select Id, PersonEmail, Email_Address__c, IsPersonAccount From Account Where Id IN (Select AccountId From Case Where Id =:recId) Limit 1];
        String accEmail ='';
        If(acc.IsPersonAccount == true){
            accEmail = acc.PersonEmail;
        }else{
            accEmail = acc.Email_Address__c; 
        }
        return accEmail;
    }
}