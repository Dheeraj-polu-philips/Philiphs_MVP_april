/*
* Description       								Date
* ---------------------------------------------------------------------------
* @author           Sameer Rath				29-07-2024
* @version          1.0						
* @Created By       Sameer Rath
* Modified By       Sanjay Jangid				29-07-2024
* ---------------------------------------------------------------------------
* 
*/

public without sharing class WC_Utilities {
    
    /* @Description : This method is used to calculate Production date from serial number.
     * @Param : serial Number as a string.
     * Return Type : Date will be return type.  
     */
    public static final string incorrectProdNo ='Incorrent production number'; 
    @AuraEnabled //added by Vinod Benwial on 12/08/24 //
    public static string getProductKey(string prodNo){

        integer prodKeylen = prodNo.length();
        for(WC_Prod_dt_Setting__mdt mdtRecord : [Select Id,WC_Evaluation_Key__c,WC_Length__c,
                                                 WC_Layout_ID__c,Label from WC_Prod_dt_Setting__mdt where WC_Length__c = :prodKeylen  Order By WC_Layout_ID__c]){  
            try{
               return JSON.serialize(new getProductionDateWrapper(checkStartAndEndIndex(prodNo,mdtRecord.WC_Evaluation_Key__c),mdtRecord.Label));
            }
            catch(Exception ex){
                System.debug(ex.getmessage());
            }
            
        }
        throw new IllegalArgumentException(incorrectProdNo);
    }
      
    //validate SAP Customer Number// Vinod Beniwal 
    public static String validateSAPCustomerNumber(String sAPCustomerNumber) {
        Integer diff = 10 - sAPCustomerNumber.length();
        return diff > 0 ? '0'.repeat(diff) + sAPCustomerNumber : sAPCustomerNumber;
    }
    
	 /* @Description : This method is used to calculate Production date with 'YYWW' evalaution Key format.
		* @Param :  YYWW date format as a string.
		* Return Type : Date will be return type.  
		*/
    
    public static date checkYW(string prodNo){ // if it's YYWW
        try{
            if(Integer.valueOf(prodNo.substring(2,4)) > 0 && Integer.valueOf(prodNo.substring(2,4)) <= 53){ 
                return deafultPurchaseDate(prodNo);
            }
            else{
                throw new IllegalArgumentException(incorrectProdNo);
            }
        }
        catch(Exception ex){
            throw new IllegalArgumentException(incorrectProdNo);
        }
    }
    
    /* @Description : This method is used to calculate first sunday date in a given week.
* @Param :  YYWW date format as a string.
* Return Type : Date will be return type.
*/
    
    public static date deafultPurchaseDate(string yyww){
        System.debug('Enter In deafultPurchaseDate '+yyww);
        try{
            if(yyww==null || yyww.length()!=4){
                throw new IllegalArgumentException('YYWW is incorrect');
            }
            integer year = 2000+integer.valueOf(yyww.substring(0,2));
            
            Date firstDayOfYear = Date.newInstance(year, 1, 1);
            integer remainder = math.mod(Date.newInstance(1900, 1, 7).daysBetween(firstDayOfYear), 7); 
            date firstSunday = firstDayOfYear.addDays(((remainder==0)? 0:(7-remainder)));
            Integer weekNumber = integer.valueOf(yyww.substring(2,4)); 
            if(weekNumber > 53){
                throw new IllegalArgumentException(incorrectProdNo);
            }
            firstSunday = firstSunday.addDays((weekNumber-1)*7);
            if(system.today() < firstSunday){
                throw new IllegalArgumentException(incorrectProdNo);
            }
            else{
                return firstSunday;
            }
        }catch(Exception ex){
            throw new IllegalArgumentException(incorrectProdNo);
        }
    }
    
    /* @Description : This method is used to calculate Production date with 'YYMMDD' evalaution Key format.
     * @Param :  YYMMDD date format as a string.
     * Return Type : Date will be return type.  
     */
    public static date checkYMD(string prodNo){ // if it's YYMMDD/ YYYYMMDD
        date proDt;
        try{ // if it's YYMMDD
            System.debug('prodNo---'+prodNo);
            date res =Date.valueOf(String.valueOf(Integer.valueOf(prodNo.substring(0,2))+2000)+'-'+prodNo.substring(2,4)+'-'+prodNo.substring(4,6));
            System.debug('res---'+res);
            proDt = Date.newInstance(Integer.valueOf(prodNo.substring(0,2))+2000,
                                     Integer.valueOf(prodNo.substring(2,4)),
                                     Integer.valueOf(prodNo.substring(4,6)));                          
            if(system.today() < res){
                throw new IllegalArgumentException(incorrectProdNo);
            }
            else{
                return proDt;
            }    
        }
        catch(Exception e){
            throw new IllegalArgumentException(incorrectProdNo);
        }
    }
    
    /* @Description : This method is used to date  from evalaution Key format.
     * @Param :  Evaluation Key and serialNo format as a string.
     * Return Type : Date with value as index position.
     */
    public static date checkStartAndEndIndex(String serialNo , string evaluationKey){
        System.debug('evaluationKey==='+evaluationKey);
        System.debug('serialNo==='+serialNo);

        
        date dtt;
        string yrStr;
        String mthStr;
        string dtStr;
        string wkstr;
        Map<String,String> monthToInt=new Map<String,String>{'jan'=>'01','feb'=>'02','mar'=>'03','apr'=>'04','may'=>'05',
                                                             'jun'=>'06','jul'=>'07','aug'=>'08','sep'=>'09','oct'=>'10','nov'=>'11','dec'=>'12'};
            
            
            if(evaluationKey.contains('Y')){
                yrStr = serialNo.substring(evaluationKey.indexOf('Y'),evaluationKey.indexOf('Y')+evaluationKey.countMatches('Y'));
            }
        if(evaluationKey.contains('M')){
            mthStr = serialNo.substring(evaluationKey.indexOf('M'),evaluationKey.indexOf('M')+evaluationKey.countMatches('M'));
            if(mthStr.length() == 3){
                mthStr = monthToInt.get(mthStr.toLowerCase());
            }
        }
        if(evaluationKey.contains('D')){
            dtStr = serialNo.substring(evaluationKey.indexOf('D'),evaluationKey.indexOf('D')+evaluationKey.countMatches('D'));
        }
        if(evaluationKey.contains('W')){
            wkstr = serialNo.substring(evaluationKey.indexOf('W'),evaluationKey.indexOf('W')+evaluationKey.countMatches('W'));
            
        }
        System.debug('yrStr---'+yrStr);
        System.debug('wkstr--'+wkstr);
        System.debug('dtStr--'+dtStr);
        System.debug('mthStr--'+mthStr);

        if(wkstr != null){
            //YWW,YYWW,YYYYWW,YYYWW
            
            if(yrStr.length()==1){
                try{
                    dtt=checkYW(string.ValueOf(System.today()).substring(2,3)+yrStr+wkstr);
                }catch(Exception ex){
                    dtt=checkYW(string.ValueOf(System.today().addYears(-10)).substring(2,3)+yrStr+wkstr);
                }
            }
            else if (yrStr.length()==2){
                System.debug('enrter in ystr'+yrStr);
                dtt=checkYW(yrStr+wkstr);
            }
            else if(yrStr.length()==4){
                dtt=checkYW(yrStr.substring(2,4)+wkstr);
            }
            else if(yrStr.length()==3){
                dtt=checkYW(yrStr.substring(1,3)+wkstr);
            }
        }
        else {
            if(dtStr != null && mthStr != null){
                if(yrStr.length()==1){
                    try{
                        dtt=checkYMD(string.ValueOf(System.today()).substring(2,3)+yrStr+mthStr+dtStr);
                    }catch(Exception ex){
                        dtt=checkYMD(string.ValueOf(System.today().addYears(-10)).substring(2,3)+yrStr+mthStr+dtStr);
                    }
                }
                else if (yrStr.length()==2){
                    System.debug('In length 2');
                    dtt=checkYMD(yrStr+mthStr+dtStr);
                }
                else if(yrStr.length()==4){
                    dtt=checkYMD(yrStr.substring(2,4)+mthStr+dtStr);
                }
                else if(yrStr.length()==3){
                    dtt=checkYMD(yrStr.substring(1,3)+mthStr+dtStr);
                }
               
            }
            else if(dtStr == null && mthStr != null){
                if(yrStr.length()==1){
                    try{
                        dtt=checkYMD(string.ValueOf(System.today()).substring(2,3)+yrStr+mthStr+
                                     string.valueOf(Date.daysInMonth(System.today().year(), Integer.valueOf(mthStr))));
                    }catch(Exception ex){
                        dtt=checkYMD(string.ValueOf(System.today().addYears(-10)).substring(2,3)+yrStr+mthStr+
                                     string.valueOf(Date.daysInMonth(System.today().addYears(-10).year(), Integer.valueOf(mthStr))));
                    }
                }
                else if (yrStr.length()==2){
                    dtt=checkYMD(yrStr+mthStr+string.valueOf(Date.daysInMonth(Integer.valueOf(string.ValueOf(System.today()).substring(0,2)+yrStr),
                                                                              Integer.valueOf(mthStr))));
                }
                else if(yrStr.length()==4){
                    dtt=checkYMD(yrStr.substring(2,4)+mthStr+string.valueOf(Date.daysInMonth(Integer.valueOf(yrStr), 
                                                                                             Integer.valueOf(mthStr))));
                }
                else if(yrStr.length()==3){
                    dtt=checkYMD(yrStr.substring(1,3)+mthStr+string.valueOf(Date.daysInMonth(Integer.valueOf(string.ValueOf(System.today()).substring(0,1)+yrStr),
                                                                                             Integer.valueOf(mthStr))));
                }
                
            }
            else if(dtStr == null && mthStr == null){
                if(yrStr.length()==1){
                    try{
                        dtt=checkYMD(string.ValueOf(System.today()).substring(2,3)+yrStr+'1231');
                    }catch(Exception ex){
                        dtt=checkYMD(string.ValueOf(System.today().addYears(-10)).substring(2,3)+yrStr+'1231');
                    }
                }
                else if (yrStr.length()==2){
                    dtt=checkYMD(yrStr+'1231');
                }
                else if(yrStr.length()==4){
                    dtt=checkYMD(yrStr.substring(2,4)+'1231');
                }
                else if(yrStr.length()==3){
                    dtt=checkYMD(yrStr.substring(1,3)+'1231');
                }
                
            }
            else{
                throw new IllegalArgumentException(incorrectProdNo);
            }
        }
        
        return dtt;
    }
    // wrapper for serial number
    public class getProductionDateWrapper{
        public date prodDate{get;set;}
        public string serialNo{get;set;}
        public getProductionDateWrapper(date prodDate,string serialNo){
            this.prodDate = prodDate;
            this.serialNo = serialNo;
        }
    }
   
}