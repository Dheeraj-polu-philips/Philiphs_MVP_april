/**  Класс TriggerHelperD содержит основные методы для
*    работы DFG-решения
*    Class contains methods for DFG solution 
*    Test class for this class is Test_TriggerHelperD
*/
/** Modification Log ===================================================================================================
   Date                       Author                           Modification description 
04 July 2019        Rahul Gupta          US-295738 - SR Number Issue/Adding Null check
23 Aug  2019        Ravi Kant                                   Line No 463- Adding check for future method
15 May 2025         Shanvi Kayal                                Sonar fixes made(US3730876)
**/
global inherited sharing class TriggerHelperD {
    public static integer runCounter = 0;
    public static Boolean isFirstRun = true;
    public static final String SIGN_LOCALIZATION = 'SignLocalization = ';
    public static final String EXCEPTION_STR404 = '!!!Exception str204!!! ';
/*  Проверка для включения объекта работы с DFG
*   Check settings for Objects
*/  
    public static boolean checkDFGForObject(String objName){
        return  ObjectSettings__c.getValues(objName).Active__c;
    }

/*  Возвращаем поля для передачи в DFG
*   List<String> - Fields for DFG
*/    

    public static String[] getObjectFieldsT(String objName){
        return  ObjectSettings__c.getValues(objName).FieldName__c.replaceAll(' ','').split(',');
    }
    
//ПРОВЕРКА:ВСТАВКА И ОБНОВЛЕНИЕ ЗАПИСИ / Check for INSERT and Update-----------------------------------------
/*  
*   Производим проверку по вставке данных в SF
*   checkToken(List<sObject> objectList, String objName, String FieldName)
*   параметры: вх. лист объектов, имя объекта, имя поля сессия Id
*
*
*/    
    public static void checkToken(List<sObject> objectList,  String objName, Map<Id,sObject> triggerOldMap){ 
      system.debug('in checkToken');
      
      Boolean isTokenization;          // Признак нужна ли токенизация
      Boolean isLocalize;              // Если имеется локализацияы
      Boolean isUserProperty;          // Если cвойство на Ответственном 
      Boolean changeNOTRFcountry = false;         // Страна РФ была изменена/убрана  (v 1.18)


      String nameForLocalization;
      
      
              
      String  signLocalization;        // Именование страны на Пользователе
    
      Boolean checkToken;              // Если нужно выдавать сообщение об ошибке
      String nameForTransaction;       // Имя поля TransactionId
      String localizationLabel;        // метка страны (для checkPersonalRFBefore)
      /* Missing SR Number : Snehal Raut : if loop assignment without {}, line number 60, if only one statement is intended to execute within if ..then need to put null check for 61, 62 to avoid insertion exception*/  
      TokenizationSettings__c ts = TokenizationSettings__c.getValues('Param');
      if(ts.isTokenization__c != null) isTokenization = ts.isTokenization__c;
      isUserProperty = ts.isUserProperty__c;
      isLocalize = ts.isLocalize__c;
      if(signLocalization == null  && ts.signLocalization__c != null) signLocalization = ts.signLocalization__c.toLowerCase();
 
      if (objName == 'Account'){ 
          if(ts.nameForLocalizationAccount__c != null) nameForLocalization = ts.nameForLocalizationAccount__c.toLowerCase();
      } else if (objName == 'Contact'){ 
          if(ts.nameForLocalization__c != null)  nameForLocalization = ts.nameForLocalization__c.toLowerCase();
      } else if (objName == 'Lead' && ts.nameForLocalizationLead__c != null){
          nameForLocalization = ts.nameForLocalizationLead__c.toLowerCase();
      }
         
      if (isUserProperty != null && isUserProperty)    
          localizationLabel = signLocalization;          //если смотрим на локализацию на пользователе
      else 
          localizationLabel = nameForLocalization;        //если смотрим на локализацию на объекте
   
      system.debug('nameForLocalization = ' + nameForLocalization);  
      Set<String> fieldForLocalizationSet = HelperD.initLocalizationFields(objName, ts);
      system.debug('73 set = ' + fieldForLocalizationSet);
 
      checkToken = ts.checkToken__c;  
      nameForTransaction = ts.nameForTransaction__c;

      Boolean flag = false;
      if(triggerOldMap == null) {  // если в первый раз 
         flag = true;
      }
      else{                        // на update
       /* Missing SR Number : Snehal Raut : nested for loop*/
         for(sObject obj: objectList){
            for(String strF:getObjectFieldsT(objName)){
            
                //добавляем проверку на смену страны с RUS на другую
                changeNOTRFcountry = checkNotRFAfter(obj,fieldForLocalizationSet,nameForLocalization, triggerOldMap.get(obj.Id)); 
                
                if(obj.get(strF)!=triggerOldMap.get(obj.Id).get(strF)  || 
                   checkPersonalRFBefore(obj,fieldForLocalizationSet,localizationLabel, triggerOldMap.get(obj.Id)) || 
                   changeNOTRFcountry && isFirstRun){
                    
                        flag = true;
                        isFirstRun = false;
                        
                                 
                }
            }
         }
      }

      system.debug('localizationLabel = ' + localizationLabel);
      system.debug('nameForTransaction  = ' + nameForTransaction );
      system.debug('flag = ' + flag);
      system.debug(SIGN_LOCALIZATION + signLocalization);
      system.debug('changeNOTRFcountry  = ' + changeNOTRFcountry );
              
      if(flag && checkDFGForObject(objName)){
        
            system.debug('STR 65');  
                system.debug('STR 68');
                // и делать проверку на отображение ошибки
                if(checkToken && !getObjectFieldsT(objName).isEmpty()){
                    
                        system.debug('STR 72');
                        for(sObject obj: objectList){                           
                            for(String strF:getObjectFieldsT(objName)){       
                                system.debug('STR 76');
                                //если есть локализация
                                if(isLocalize){     
                                    system.debug('STR 79 ' + isUserProperty + ';fieldForLocalizationSet: ' + fieldForLocalizationSet);
                                    boolean isPersonal = checkEmptyPersonal(obj,fieldForLocalizationSet);
                                    boolean isPersonalRF = checkPersonalRF(obj,fieldForLocalizationSet,localizationLabel);
                                    
                                    system.debug('isPersonal = ' + isPersonal);
                                    system.debug('isPersonalRF = ' + isPersonalRF );
                                 
                                    //если cвойство на Ответственном                              
                                    if(isUserProperty == true){
                                        if(isPersonal){
                                          // Если нужно токенизировать
                                          if(isTokenization){
                                            system.debug('isTokenization ');
                                             if(!HelperD.checkToken((String.ValueOf(obj.get(strF)))) && isPersonalRF ){
                                               system.debug('STR 87 error' + HelperD.checkToken((String.ValueOf(obj.get(strF)))) + ' ; ' + obj.get(strF));
                                               obj.addError(Label.DFG_Plugin_Error, true);
                                             }
                                             
                                             //если сменили страну без плагина (данные не де-токенизировались)
                                             if (changeNOTRFcountry){
                                                  String token = String.ValueOf(obj.get(strF));
                                                  if (token.right(1) == '$'){
                                                      system.debug('str 454, add error (change country without plugin');
                                                      obj.addError(Label.DFG_Plugin_Error, true);
                                                  }
                                              }
                                                
                                          } else{
                                             if( obj.get(nameForTransaction) == null && isPersonalRF){
                                               system.debug('STR 91 error');
                                               obj.addError(Label.DFG_Plugin_Error, true);
                                             }    
                                          }
                                        }
                                    } 
                                    else{//если cвойство на записи ПД  

                                        system.debug('STR 123 ' + obj.get(strF));

                                        if (obj.get(strF) != null && isPersonal){
                                            system.debug('STR 99: isPersonal = ' + isPersonal + ' ; ' + HelperD.checkToken((String.ValueOf(obj.get(strF)))));
                                            system.debug('isPersonalRF = ' + isPersonalRF);
                                            system.debug('obj.get(strF) = ' + obj.get(strF));
                                            system.debug('isTokenization ' + isTokenization);

                                            if(isTokenization){ // Если нужно токенизировать
                                               if(!HelperD.checkToken((String.ValueOf(obj.get(strF)))) && isPersonalRF){
                                                 system.debug('STR 103');
                                                 obj.addError(Label.DFG_Plugin_Error, true);
                                               } 
                                               //если сменили страну без плагина (данные не де-токенизировались)
                                                system.debug('str 160 ') ;
                                                if (changeNOTRFcountry){
                                                    String token = String.ValueOf(obj.get(strF));
                                                    if (token.right(1) == '$'){
                                                        system.debug('str 454, add error (change country without plugin');
                                                        obj.addError(Label.DFG_Plugin_Error, true);
                                                    }
                                                } 
                                            } else{
                                                 system.debug('STR 106 ; ' + objName + ' ; ' + nameForLocalization);
                                               if( (obj.get(nameForTransaction) == null) && isPersonalRF ){
                                                 system.debug('STR 108 error');
                                                 obj.addError(Label.DFG_Plugin_Error, true);
                                               }    
                                            } 
                                         }                                        
                                    }
                                }else{ // если локализации нет

                                   if(isTokenization){ // Если нужно токенизировать
                                     if(!HelperD.checkToken((String.ValueOf(obj.get(strF))))){
                                        system.debug('STR 117');
                                        obj.addError(Label.DFG_Plugin_Error, true);
                                     }  
                                   } else{
                                     if( obj.get(nameForTransaction) == null ){
                                       system.debug('STR 123');
                                       obj.addError(Label.DFG_Plugin_Error, true);
                                     }      
                                 }                                     
                                }
                            }
                            
                        }
                                       
              }
        
     } 
    }   

    //проверка смены страны с пустой либо не-РФ на РФ
   
    public static Boolean checkPersonalRFBefore(Sobject obj, Set<String> fields, String signLocalization, Sobject pastObj){
    system.debug('in checkPersonalRFBefore');
        boolean result = false;
        system.debug(SIGN_LOCALIZATION + signLocalization);
       
        if (fields != null && signLocalization != null && pastObj != null) {
          for(String f: fields){
            try{
                if (String.valueof(obj.get(f))!= null && 
                    signLocalization.containsignorecase(String.valueof(obj.get(f))) && //если сейчас страна RUS
                    (String.valueof(pastObj.get(f))== null ||
                     (String.valueOf(pastObj.get(f)) != null &&  
                      !signLocalization.containsignorecase(String.valueof(pastObj.get(f)))))){ //если в прошлом объекте страны не было либо страна была не RUS
                          result = true;
                      }
            }catch(Exception ex){
              system.debug(EXCEPTION_STR404 + ex);
            }
            }
        } 
        
        system.debug('before out checkPersonalRFBefore, result = ' + result);
        return result;
  }
  
    //проверяем смену страны с РФ на иностранную
  //todo объединить с checkPersonalRFBefore
  public static Boolean checkNotRFAfter(Sobject obj, Set<String> fields, String signLocalization, Sobject pastObj){
    system.debug('in checkNotRFAfter');
        boolean result = false;
        system.debug(SIGN_LOCALIZATION + signLocalization);
        
        //23.12.2015 если сменили RU на одной стране, а другую (остальные) оставили
        List<Boolean> labels = new List<Boolean>();
       
        if (fields != null && signLocalization != null && pastObj != null) {
          for(String f: fields){
            boolean wasEdited; //23.12.2015 
            try{
                  if (pastObj.get(f) != null && obj.get(f) != null){ 
                      system.debug('String.valueof(obj.get(f)).toLowerCase() = ' + String.valueof(obj.get(f)).toLowerCase());
                         if (  signLocalization.containsignorecase(String.valueof(pastObj.get(f)))){ //если в прошлом страна была RUS
                             wasEdited = false;
                             if (!signLocalization.containsignorecase(String.valueof(obj.get(f)))){ //если сейчас страну делают не RUS
                                  result = true;
                                  wasEdited = true; 
                              }
                          } else if ( !signLocalization.containsignorecase(String.valueof(pastObj.get(f)))){ //если в прошлом страна была не-RUS
                             wasEdited = true;
                             if (signLocalization.containsignorecase(String.valueof(obj.get(f)))){ //а сейчас страну делают RUS
                                  wasEdited = false; 
                              }
                          }
                  } else if (pastObj.get(f) != null && obj.get(f) == null){                //если старая страна была, а сейчас её убрали
                      if (signLocalization.containsignorecase(String.valueof(pastObj.get(f)))){//если старая страна была RU
                          result = true;
                          wasEdited = true;
                      }
                  } else if (pastObj.get(f) == null && obj.get(f) != null && signLocalization.containsignorecase(String.valueof(obj.get(f)))){                //если страны не было, а сейчас её выбрали
                      //и новая страна RU 
                          wasEdited = false;
                      
                  } 
              }catch(Exception ex){
                  system.debug(EXCEPTION_STR404 + ex);
              }
                
             system.debug('field : ' + f + ' wasEdited: ' + wasEdited);
             if (wasEdited != null) labels.add(wasEdited);
             
            }
        }     
        
        //23.12.2015
        for(Boolean wasEdited: labels){
            if (!wasEdited)
                result = false;
        }
        
        system.debug('before out checkNotRFAfter, result = ' + result);
        return result;
  }

  public static Boolean checkBoolean (Sobject obj, Set<String> fields){
        boolean result = false;
        if (fields != null) {
            for(String f: fields){
                   try{
                       if ( obj.get(f) == true  )
                           result = true;
                   }catch(Exception ex){
                       system.debug(EXCEPTION_STR404 + ex);
                   }
            }
        }
        system.debug('checkBoolean = ' + result);
        return result;
    }
 
  public static boolean checkEmptyPersonal(Sobject obj, Set<String> fields){
    boolean result = false;
      if (fields != null) {
        for(String f: fields){
          system.debug('field: ' + f);
          try{
            if (String.valueof(obj.get(f)) != null){
              result = true;
            }
          }catch(Exception ex){
            system.debug('!!!Exception str189!!! ' + ex);
          }
        }
      }
    return result;
  }
    
  public static Boolean checkPersonalRF(Sobject obj, Set<String> fields, String signLocalization){
    boolean result = false;
    system.debug(SIGN_LOCALIZATION + signLocalization);
    if (fields != null && signLocalization != null) {
      for(String f: fields){
        try{
          if (String.valueof(obj.get(f))!= null ){
              system.debug('String.valueof(obj.get(f)).toLowerCase() = ' + String.valueof(obj.get(f)).toLowerCase());
                 if (  signLocalization.containsignorecase(String.valueof(obj.get(f))))
                      result = true;
          }
        }catch(Exception ex){
          system.debug(EXCEPTION_STR404 + ex);
        }
        }
      }
    return result;
  } 


//COMMIT----------------------------------------------------------------------------------- 

    public static void checkCommit(List<sObject> objectList){   // очищаем поля
        TokenizationSettings__c ts = TokenizationSettings__c.getValues('Param');
        String nameForTransaction;        // Имя поля TransactionId
        nameForTransaction = ts.nameForTransaction__c;
        
        for(sObject obj:objectList){
            if(obj.get(nameForTransaction)!=null){
               HelperD.ContacMap = String.ValueOf(obj.get(nameForTransaction));
                obj.put(nameForTransaction, null);
            }
        }
    }
 

    public static void checkCommit2(List<sObject> objectList,String objName,Map<Id, SObject> triggerOldMap ){
        system.debug('in checkCommit2');
        
        Set<ID> setId = new set<Id>();
        Map<Id,String> mapIdTranzId = new  Map<Id,String>();  
        Boolean bool1 = false;
        Boolean bool2 = false;
        Boolean flag = false;
        
        Boolean ch = false;
        if(triggerOldMap == null) flag = true ;
        if(triggerOldMap != null) ch = true ;
        system.debug('STR 161');

       
        //US-295738 - SR Number Issue/Optimizing (Commenting above part and rewriting after optimization)
        if(ch && !flag){
            for(sObject obj: objectList){
                for(String strF:getObjectFieldsT(objName)){
                    if(obj.get(strF)!=triggerOldMap.get(obj.Id).get(strF)){
                        system.debug('STR 175 ' + obj.get(strF) + '__' + triggerOldMap.get(obj.Id).get(strF));
                        flag = true;                  
                    }
                    if (flag) break;  
                }
                if (flag) break;
            }
        } 
        Boolean isTokenization = false;          // Признак нужна ли токенизация
        if(flag){
            system.debug('STR 163');
            Boolean chek = false;
            if(HelperD.ContacMap !=null){
                system.debug('STR 166');
                chek = true;
            }
            if(chek){   
                system.debug('STR 170');
                if(!test.isRunningTest()){
                    system.debug('STR 172');                    
                    TokenizationSettings__c ts = TokenizationSettings__c.getValues('Param');
                    isTokenization = ts.isTokenization__c;
                }
            }
        }
        if(!test.isRunningTest()){
            for(sObject obj: objectList){
                setId.add(obj.Id);
                mapIdTranzId.put(obj.Id, HelperD.ContacMap);
            }
            
            if(isTokenization) bool1 = true;
            else bool2= true;
        }
        
        if(bool1 & flag){
            HelperD.saveCommitAll(null, null, null, objName, setId, mapIdTranzId);  
            system.debug('str 213');
        }      
        if(bool2 & flag & !System.isFuture()){
            HelperD.saveCommitNotToknAll(null, null, null, objName, setId, mapIdTranzId);
            system.debug('str 214'); 
        }
    }
    
//Convert-----------------------------------------------------------------------------------     
   public static void convertationForLead(List<Lead> triggerNew, Map<Id,Lead> triggerOldMap){
       // lead_to_contact
       
        Boolean bool1 = false;
        Set<String> leadSelectSetId = new Set<String>();
        Map<String,String> convertMapId= new Map<String,String>();
       
        Boolean isTokenization;          // Признак нужна ли токенизация//
        Boolean isLocalize;              // Если имеется локализация//
        String  fieldForLocalization;  // Поле по которому происходит определение принадлежности записи к ПД//
        Boolean isUserProperty;          // Если cвойство на Ответственном //
        
        String  signLocalization;         // Именование страны на Пользователе//
        
        String transformName;        
      
        String nameForTransaction;        // Имя поля TransactionId//
        
        TokenizationSettings__c ts = TokenizationSettings__c.getValues('Param');
        isTokenization = ts.isTokenization__c;
        isUserProperty = ts.isUserProperty__c;
        Set<String> fieldForLocalizationSet = HelperD.initLocalizationFields('Lead',ts);
        fieldForLocalization= ts.fieldForLocalization__c;
        isLocalize = ts.isLocalize__c;
        signLocalization = ts.signLocalization__c;
        transformName =  ts.transformName__c;
        
        nameForTransaction = ts.nameForTransaction__c;
        String nameForLocalization ;
        
        if(ts.nameForLocalizationLead__c != null)  
                nameForLocalization = ts.nameForLocalizationLead__c.toLowerCase(); 
        
      system.debug('nameForLocalization = ' + nameForLocalization);  
               
       SET<Id> leadSetId = new SET<Id>(); 
       Boolean check = false;
       system.debug('str 226 ');
       for(Lead le: triggerNew){
            system.debug('str 228 ');
            if(le.ConvertedContactId!=null && (triggerOldMap.get(le.Id)).ConvertedContactId==null){
              system.debug('str 230 '); 
              if(isLocalize){
                system.debug('str 232 ');
                if(isUserProperty == true){ 
                    system.debug('str 234 ');  
                      if (checkPersonalRF(le,fieldForLocalizationSet,nameForLocalization)){
                      leadSetId.add(le.ConvertedContactId);
                      check = true; 
                    }
                }else{
                    system.debug('str 240 ');  
                    if(checkEmptyPersonal(le,fieldForLocalizationSet)){
                      leadSetId.add(le.ConvertedContactId);
                      check = true; 
                    }
                }
              }  
            }           
       }
       if(check){
          system.debug('str 250 ');
          List<Contact> contList = [select id, LastName, FirstName  from contact where id IN: leadSetId];
          MAP<id, Contact> contMap = new MAP<id, Contact>();
          if(!contList.isEmpty()){
            system.debug('str 254 ');
             for(Contact con:contList){
                contMap.put(con.Id, con);
             }
             for(Lead le: triggerNew){
                if((contMap.keySet()).contains(le.ConvertedContactId)){
                    system.debug('str 260 ');
                    leadSelectSetId.add(le.Id);
                    convertMapId.put(le.Id, le.ConvertedContactId);
                    bool1 = true;
                }
             }
             if(bool1) HelperD.transformStandAll(leadSelectSetId, null, convertMapId, transformName);
          }          
       }       
   } 
   
 //------------------------------------------------------------------------------------------------      
   
}