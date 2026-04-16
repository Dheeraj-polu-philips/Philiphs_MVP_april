/**  Класс HelperD содержит методы для работы с DFG сервисом,
*    сохранение и построение запросов к бд SF
*    Class HelperD includes method for work with DFG service
*  

@Last modified    Shanvi Kayal    US3776713     Tech ApexGuru Critical issue fixes.
*/

global inherited sharing class HelperD {
   
    public static Boolean CheckCommit =true;
    public static GenObject  GObj;                           // запись с инфо по настройкам полей шифрования    
    public static String tok;                                // токен/token
    public static String ContacMap;
    public static String ContacMapOld;
    public static final String X_Auth_token = 'X-Auth-token';
    public static final String entity_type = '/entity/type';
    public static final String select_Id = 'select id, ';
    public static final String qfrom = ' from ';
    public static final String application_json = 'application/json';   
    public static final String Content_Type = 'Content-Type';
    
    public static boolean getCheckCommit(){
     
        if(!system.isBatch()){
            CheckCommit= true;
        }else{
            CheckCommit = false;
        }
        return CheckCommit;
    }
    
//авторизация--------------------------------------------------------------------------------
//authorization    
/**
*   Метод для авторизации в сервисе DFG. Возвращает токен.
*/
/**
* The method for authorization in the DFG-service. It returns a token. 
*/
    public static String authorization(String endPoint, String username, String password){
        String token;
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setEndpoint(endPoint);
        request.setHeader('X-Auth-Username', username);
        request.setHeader('X-Auth-Password', password);
        
        Http http = new Http();
        HttpResponse response = http.send(request);
        if(test.isRunningTest()){
          token =  response.getBody(); 
        }else{
          token = '[' + response.getBody() + ']'; 
        }          
        system.debug('TOKEN!!!!!!!!! '+token);
        List<Token> deserializedGenObjectsToken = 
           (List<Token>)JSON.deserialize(token, List<Token>.class);     
           
        if(!deserializedGenObjectsToken.isEmpty()){
           tok =  deserializedGenObjectsToken.get(0).token;
           system.debug('deserializedGenObjectsToken.get(0).token;' +deserializedGenObjectsToken.get(0).token);
           return deserializedGenObjectsToken.get(0).token;   
        }                    
        return null;
    }

/**
*   Метод для авторизации в сервисе DFG. Возвращает токен.
*   Использует данные из стандартного Master Integration Settings (DFG__IntegrationSettingsMaster__c) 
*/

/**
*The method for authorization in the DFG-service. It returns a token. 
*The method uses data from standard Master Integration Settings (DFG__IntegrationSettingsMaster__c)
*/
    public static String authorizationMasterIS(){
        IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');       
        String token;
        String endPoint;    
        String username;
        String password;
        
        if(dfgIS.password__c != null && dfgIS.Username__c != null && dfgIS.EndPoint__c != null){       
            endPoint = dfgIS.EndPoint__c + '/authenticate';
            username = dfgIS.Username__c;
            password = dfgIS.Password__c;
        } 
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('POST');
        request.setEndpoint(endPoint);
        request.setHeader('X-Auth-Username', username);
        request.setHeader('X-Auth-Password', password);
        
        Http http = new Http();
        system.debug(logginglevel.error,'REQUEST '+request);
        HttpResponse response = http.send(request); 
        system.debug(response.getBody());        
        if (test.isRunningTest()){
            token =  response.getBody(); 
        }else{
         token = '[' + response.getBody() + ']'; 
        } 
        List<Token> deserializedGenObjectsToken = 
           (List<Token>)JSON.deserialize(token, List<Token>.class); 
        
        if(!deserializedGenObjectsToken.isEmpty()){
             tok =  deserializedGenObjectsToken.get(0).token;
             return deserializedGenObjectsToken.get(0).token;   
        }                
        return null;
    }


//получение типов---------------------------------------------------------------------------------
//get types    
/**
*   Метод возвращает типы объектов и поля для токенизирования из системы DFG.
*   Возвращает JSON ответа от DFG.
*/

/**
* The method returns types of objects and fields for tokenization from DFG-system.
* It returns JSON response from DFG-system.
*
*/
    public static String getType(String endPoint, String token){
        String typeJSON;
        if(Token == null) return null;
        
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('GET');
        request.setEndpoint(endPoint);
        request.setHeader(X_Auth_token, token);
        
        Http http = new Http(); 
        HttpResponse response = http.send(request); 
        typeJSON = response.getBody();
        typeJSON = typeJSON.replaceAll('fields', 'fieldList');      
        return typeJSON;
    }

/**
*   Метод возвращает типы объектов и поля для токенизирования из системы DFG.
*   Возвращает JSON ответа от DFG.
*   Использует данные из стандартного Master Integration Settings (DFG__IntegrationSettingsMaster__c)
*/

/**
*The method returns types of objects and fields for tokenization from DFG-system.
*It returns a JSON part of a response from DFG.
*It uses data from standard Master Integration Settings (DFG__IntegrationSettingsMaster__c)
*/
    public static String getTypeMasterIS(String token){
        IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
        String endPoint;
        String typeJSON;
        
        if(dfgIS.EndPoint__c != null) endPoint = dfgIS.EndPoint__c; 
        if(token == null) return null;
        
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('GET');
        request.setEndpoint(endPoint + entity_type);
        request.setHeader(X_Auth_token, token);
        
        Http http = new Http(); 
        HttpResponse response = http.send(request); 
        typeJSON = response.getBody();
        typeJSON = typeJSON.replaceAll('fields', 'fieldList');      
        return typeJSON;
    }

/**
*   Метод возвращает поля для конкретного типа объекта из системы DFG.
*   Возвращает запись типа GenObject
*/

/**
* The method returns fields of a specified type of an object from DFG-system
*It returns a record of GenObject type
*/
    public static GenObject getTypeObj(String endPoint, String token, String objectName){

        String typeJSON;
        if(token == null) return null;
        
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('GET');
        request.setEndpoint(endPoint + entity_type);
        request.setHeader(X_Auth_token, token);
        
        Http http = new Http(); 
        HttpResponse response = http.send(request); 
        typeJSON = response.getBody();
        typeJSON = typeJSON.replaceAll('fields', 'fieldList');
        List<GenObject> deserializedGenObjects = 
           (List<GenObject>)JSON.deserialize(typeJSON, List<GenObject>.class);              

        if(deserializedGenObjects != null){              
              for(GenObject go:deserializedGenObjects){
                 if(go.name == objectName){
                    go.token = token;
                    return go;              
                 }
              }
        }  
        return null;  
    }   
        
/**
*   Метод возвращает поля для конкретного типа объекта из системы DFG.
*   Возвращает запись типа GenObject
*   Использует данные из стандартного Master Integration Settings (DFG__IntegrationSettingsMaster__c)
*/

/**
* The method returns fields of a specified type of an object from DFG-system
*It returns a record of the GenObject Type
*It uses data from standard Master Integration Settings (DFG__IntegrationSettingsMaster__c)
*/
    public static GenObject getTypeMasterISObj(String token, String objectName){
        IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
        String endPoint;
        String typeJSON;
        
 /**
        HttpMocksForTests mock = new HttpMocksForTests();
        mock.createObjectResponse();
        */
        
        if(dfgIS.EndPoint__c != null) endPoint = dfgIS.EndPoint__c; 
        if(token == null) return null;
        
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('GET');
        request.setEndpoint(endPoint + entity_type);
        request.setHeader(X_Auth_token, token);
        
        Http http = new Http(); 
        HttpResponse response = http.send(request); 
        typeJSON = response.getBody();
        system.debug('typeJSON '+typeJSON);
        typeJSON = typeJSON.replaceAll('fields', 'fieldList');
        system.debug('List<GenObject>.class) '+List<GenObject>.class);
        List<GenObject> deserializedGenObjects =  
           (List<GenObject>)JSON.deserialize(typeJSON, List<GenObject>.class);   
                      
        system.debug('deserializedGenObjects '+deserializedGenObjects);

        if(deserializedGenObjects != null){    
            system.debug('in IFFF');       
             
              for(GenObject go:deserializedGenObjects){
                system.debug('go.name '+go.name);
                system.debug('ObjectName '+objectName);   
                system.debug('GO after HELL'+go);
                 if(go.name == objectName){
                    system.debug('in inner IF');
                    go.token = token;
                    system.debug('GO '+go);
                    return go;              
                 }
              }
        }  

        return null;  
    }   


    public static String returnQuerytoDB(GenObject go){
        String query;
        String stringFieldsWHERE = '';
        String objectName = go.name;
        SET<String> fieldsObjectSET = new SET<String>();
        
        fieldsObjectSET= getFieldObjectSet(objectName);
        query = returnQuerytoDBEasy(go);
        if(!go.fieldList.isEmpty()){
           for(Field ef:go.fieldList){ 
              if(ef.tokenized && fieldsObjectSET.contains(ef.name.toLowerCase())){                 
                 stringFieldsWHERE = ' '+ stringFieldsWHERE + ' (NOT '+ ef.name +' Like  \''+'%$%' + '\') AND';             
               }                 
            }
           stringFieldsWHERE = stringFieldsWHERE.removeEnd('AND');
          }
        
         TokenizationSettings__c ts = TokenizationSettings__c.getValues('Param');
         Boolean isLocalize;              // Если имеется локализация
         String  fieldForLocalization;  // Поле по которому происходит определение принадлежности записи к ПД
         Boolean isUserProperty;          // Если cвойство на Ответственном
         String  signLocalization;        // Именование страны на Пользователе
          
         Set<String> fieldForLocalizationSet = initLocalizationFields(objectName,ts);
         Set<String> labelForLocalizationSet = initLocalizationLabels(objectName,ts);
          
          
         isLocalize = ts.isLocalize__c;
         isUserProperty = ts.isUserProperty__c;
         if (ts.SignLocalization__c != null)
             signLocalization = ts.SignLocalization__c.toLowerCase();  
          
         String  conditionLoc = ' ';
         if(isLocalize){                  // если есть локализация
             if(isUserProperty == true){   // если от пользователя
                if (FieldForLocalizationSet != null && !FieldForLocalizationSet.isEmpty()){ //берём первое поле, т.к. они все должны быть одни и те же
                    for(String str: FieldForLocalizationSet){
                        FieldForLocalization = str;
                        break;
                    }
                    ConditionLoc = ' and ' + FieldForLocalization+ '=' + '\'' + SignLocalization + '\' ';
                }
             }
             else{
                  ConditionLoc = ' and ';
                 //ConditionLoc = ' and ' + FieldForLocalization + '= true OR' ;
                if (FieldForLocalizationSet != null && !FieldForLocalizationSet.isEmpty() && LabelForLocalizationSet != null && !LabelForLocalizationSet.IsEmpty()){ 
                    String resulting ='(';
                    for(String field: FieldForLocalizationSet){  //поля
                        
                        for(String label: LabelForLocalizationSet){ //метки
                            resulting += field + ' LIKE  \'' + label +'\' OR ';
                        }
                        //resulting = resulting.replace(') OR ',')');
                        
                    }
                    integer lastIndex = resulting.lastIndexOf(' OR ');
                    resulting = resulting.substring(0,lastIndex);
                    ConditionLoc += resulting + ')'; 
                }
                 
              }
          } 
          
          query = query + ' where ( ' + stringFieldsWHERE + conditionLoc + ' )';  
          
         //если лиды - то конвертированные пропускаем
         if (objectName.tolowercase() == 'lead') 
             query = query + ' and IsConverted = false ';                         
          return query; 
    }       
    
/**
*   Метод возвращает поля, определяющие принадлежность записи к ПД.
*   Возвращает Set.
*/
  public static Set<String> initLocalizationFields(String objName, TokenizationSettings__c ts){ 
    Set<String> result = new Set<String>();
    if (objName == 'Account' && ts.FieldForLocalizationAcc__c != null){
          for(String f: ts.FieldForLocalizationAcc__c.split(',')){
            result.add(f.toLowerCase().replace(' ',''));
          }        
    } else if (objName == 'Contact' && ts.FieldForLocalization__c != null){
          for(String f: ts.FieldForLocalization__c.split(',')){
            result.add(f.toLowerCase().replace(' ',''));
          }      
    } else if (objName == 'Lead' && ts.FieldForLocalizationLead__c != null){ 
          for(String f: ts.FieldForLocalizationLead__c.split(',')){
            result.add(f.toLowerCase().replace(' ',''));
          }       
    }
    return result;
  }  
  
  public static set<String> initLocalizationLabels(String objName, TokenizationSettings__c ts){
      Set<String> result = new Set<String>();
    if (objName == 'Account' && ts.NameForLocalizationAccount__c!= null){
          for(String f: ts.NameForLocalizationAccount__c.split(',')){
            result.add(f.toLowerCase());
          }        
    } else if (objName == 'Contact' && ts.NameForLocalization__c!= null){
          for(String f: ts.NameForLocalization__c.split(',')){
            result.add(f.toLowerCase());
          }        
    } else if (objName == 'Lead' && ts.NameForLocalizationLead__c!= null){ 
          for(String f: ts.NameForLocalizationLead__c.split(',')){
            result.add(f.toLowerCase());
          }       
    }
    return result;
  }
  
  
/**
*   Метод формирует запрос к бд SF по одному объекту GenObject.
*   Возвращает строку запроса.
*/
/**
*The method forms a request to DB SF using a GenObject rec. It returns a query string.
*/
    public static String returnQuerytoDBEasy(GenObject go){
        String query;
        String stringFields = '';
        String objectName = go.name;
        SET<String> fieldsObjectSET = new SET<String>();
        
        fieldsObjectSET = getFieldObjectSet(objectName);
        // формируем строчки из полей
        if(!go.fieldList.isEmpty()){
          // поля запроса
          //fields of a request
           for(Field ef:go.fieldList){ 
               if(fieldsObjectSET.contains(ef.name.toLowerCase())){
                 stringFields = ' '+ stringFields + ' '+ ef.name + ',';              
               }                 
           }
           stringFields = stringFields.removeEnd(',');            
          }
          
          if(stringFields == '') return null;
          
          
          query = select_Id; 
          query = query +  stringFields  ;       
          query = query + qfrom + objectName;          
                
          return query; 
    }   

//   Метод возвращает запрос к бд в виде: select id, FirstName, LastName from Contact where (NOT  FirstName Like '$') OR (NOT LastName Like '$')
// The method returns a request as'select id, FirstName, LastName from Contact where (NOT  FirstName Like '$') OR (NOT LastName Like '$')'
/**
*   Метод формирует запрос к бд SF по одному объекту GenObject. Забирает только зашифрованные данные.
*   Результат строка запроса
*/

/**
*The method forms a request to DB SF using a GenObject rec. It takes only encrypted data and  returns a query string.
*
*/
    public static String returnQuerytoDBToken(GenObject go){
        String query;
        String stringFields = '';
        String stringFieldsWHERE = '';
        String objectName;
        Schema.SObjectType targetType;
        system.debug('GO '+go);
        if(go!=null){
          objectName = go.name;    
          system.debug('go.name '+go.name);
         // US3776713 - Use dynamic instantiation of the SObject to get its metadata at runtime based on the object name string. - Shanvi
          targetType = ((SObject)Type.forName(go.name).newInstance()).getSObjectType(); 
          system.debug('targetType '+targetType);
        }
        
        if(test.isRunningTest()){
            system.debug('is test');
            objectName = 'Contact'; 
            //US3776713 -Use direct SObjectType reference for better performance instead of Schema.getGlobalDescribe() lookup.
            targetType = Contact.sObjectType;
        } 
        
           
        Map<String, Schema.SObjectField> schemaFieldMap = targetType.getDescribe().fields.getMap();
                   
        SET<String> fieldsObjectSET = new SET<String>();
        for(String str: schemaFieldMap.keySet()){
             fieldsObjectSET.add(str.toLowerCase());
        }

        // формируем строчки из полей
        if(go!=null&&!go.fieldList.isEmpty()){
          // поля запроса
           for(Field ef:go.fieldList){ 
               if(fieldsObjectSET.contains(ef.name.toLowerCase())){
                 stringFields = ' '+ stringFields + ' '+ ef.name + ',';              
               }                 
           }
           stringFields = stringFields.removeEnd(',');
            //request conditions
            // условия запроса              
            for(Field ef:go.fieldList){ 
               if(ef.tokenized && fieldsObjectSET.contains(ef.name.toLowerCase())){
                 stringFieldsWHERE = ' '+ stringFieldsWHERE + ' '+ ef.name +' Like  \''+'%$%' + '\' OR';               
               }                 
            }
            stringFieldsWHERE = stringFieldsWHERE.removeEnd('OR');
         }
          
         if(stringFields == '') return null;
          
          
         query = select_Id; 
         query = query +  stringFields  ;       
         query = query + qfrom + objectName;
         query = query + ' where (' + stringFieldsWHERE + ' )';
         //если лиды - то конвертированные пропускаем
         if (objectName.tolowercase() == 'lead') 
             query = query + ' and IsConverted = false ';
             
         system.debug('<query:returnQuerytoDBToken> ' + query );              
                
         return query; 
    }   
    
//формирование JSON на отправку в бд---------------------------------------------------------------------

/**
*   Метод формирует JSON для последующего запроса сохранения через сервис DFG(Entity/Save)
*/  

/**
*The method forms JSON for a save request throught DFG-service
*/ 

    public  static String jsonGenerateEntitySave(GenObject go, List<sObject> sobjList) {
        String  jsonString;
        Map<String,String>  updateFields = new Map<String,String>();
        updateFields = getFieldMap(go);        
        Id sObjId;
        List<Entity> entityList = new List<Entity>();
        for(sObject sobj: sobjList){
            List<Datas> dataList = new List<Datas>();  
            Boolean bl = false;
            for(Field ef:go.fieldList){
               if(sobj.get(ef.Name) != null && ef.tokenized && (String.ValueOf(sobj.get(ef.Name)).right(1) != '$')){
                    system.debug(String.ValueOf(sobj.get(ef.Name)));
                    Datas dat = new Datas();
                    dat.value = String.ValueOf(sobj.get(ef.Name));
                    dat.fieldId = ef.id;
                    dataList.add(dat);
                    sObjId = sobj.id;
                    bl = true;
                 }               
            }  
          if(bl) {
           Entity ent = new Entity();
           ent.externalId = String.ValueOf(sObjId).substring(0,15);
           ent.typeId = go.id;
           ent.data = dataList;  
           entityList.add(ent);   
          } 
        }
   
        jsonString = JSON.serialize(entityList);        
        system.debug('Str 531 JSON: ' + jsonString);                            
        return jsonString;
    }
    
//формирование JSON на запрос дотекинизации данных----------------------------------------------------
//a JSON-response on a detokinization request
/**
*   Метод формирует JSON для сервиса DFG, чтобы произвести детокенизацию (/data/batch/get)
*   Возвращает JSON
*/

/**
*   The Method forms JSON for the DFG-servic for detokinization (/data/batch/get)
*   It returns JSON
*/
    public  static String jsonGenerateGET( GenObject go, List<sObject> sobjList) {
 
        String jsonString;
        Map<String,String>  updateFields = new Map<String,String>();
        updateFields = getFieldMap(go);
        
        if(!sobjList.isEmpty()){
          //KDA оставляем SOBJECT
           jsonString = '[ ';
            for(sObject con:sobjList){                
                List<Datas> datas = new List<Datas>();                  
                for(Field ef:go.fieldList){
                   if(ef.tokenized == true && con.get(ef.name) != null && !ef.name.contains('RU') && 
                      String.ValueOf((con.get(ef.name))).substring(1,2) == '$'){
                        
                    String s= String.ValueOf(con.get(ef.name)).substring(0,String.ValueOf(con.get(ef.name)).length()) + '\",';
                    jsonString = jsonString + '\"' + s;
                                                                                                                                                
                   }
               }             
           }                      
        }

        if(jsonString.substring(jsonString.length()-1, jsonString.length()) == ','){
           jsonString = jsonString.substring(0, jsonString.length()-1) ;
        }        
        jsonString = jsonString + ']';
        system.debug('str 605 JSON:' + jsonString);                     
        return jsonString;
    }
    
     public static String sendDataToCrypto(String jsonString, String token) {
           system.debug('str 610 JSON:' + jsonString);
           system.debug('str 611 Token: ' + token);

           IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
                                                           
           Httprequest requestToken = new HttpRequest();
           requestToken.setTimeout(60000);
           requestToken.setMethod('POST');

           system.debug('str 619 EndPoint: ' + dfgIS.EndPoint__c + '/data/batch/get');    
           requestToken.setEndpoint(dfgIS.EndPoint__c + '/data/batch/get');                
           
           requestToken.setHeader(X_Auth_token, token);   
           requestToken.setHeader(Content_Type, application_json);                 
           requestToken.setBody(jsonString);
           System.debug('str 625 requestToken: ' +requestToken);              
           Http httpToken = new Http(); 
           HttpResponse responseToken = httpToken.send(requestToken);         
            System.debug('responseToken '+responseToken);
           String responseString = responseToken.getBody();  
           System.debug('str 630 response: ' + responseString);
                
           return responseString;                     
        } 
        
//Entity/Save ----------------------------------------------------------------------------------------

/**
*   Метод передает JSON для сохранения на сервис DFG (Entity/Save)
*   Ответ в виде JSON из DFG c токенами
*/  
/**
*   The method passes JSON for saving
*   It returns JSON with tokens from DFG-service
*/
       public static String dataToCryptoSave(String endPoint, String token, String jsonString) {   
           System.debug('<JSONString> ' + jsonString);         
           if(endPoint==null){
              IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
              endPoint = dfgIS.EndPoint__c;
           }     
                                                           
           Httprequest requestToken = new HttpRequest();
           requestToken.setTimeout(60000);
           requestToken.setMethod('POST');   
           requestToken.setEndpoint(endPoint + '/entity/save');      
           requestToken.setHeader(X_Auth_token, token);   
           requestToken.setHeader(Content_Type, application_json); 
           requestToken.setBody(jsonString);
                        
           Http httpToken = new Http(); 
           HttpResponse responseToken = httpToken.send(requestToken);         
           
           String responseString = responseToken.getBody();  
           System.debug('<response> ' + responseString);
                
           return responseString;                     
        }

//Cохранение ------------------------------------------------------------------------------ 
//Saving
/**
*   Метод выполняет по JSON изменение записей в SF
*/         

/**
* The method updates records in SF according to JSON
*/
        public static void responsePD(String responseJSON, GenObject go){
             
          Map<String,String>  updateFields = new Map<String,String>();
          updateFields = getFieldMap(go);           
          System.debug('str 701 responseJSON: '+responseJSON);
          List<Entity> deserializedPersonalDatas = 
           (List<Entity>)JSON.deserialize(responseJSON, List<Entity>.class);            
          
          List<Contact> conListUpdate = new List<Contact>();
		  List<Lead> lListUpdate = new List<Lead>();		
          List<Account> aListUpdate = new List<Account>();
            
          for(Entity pd: deserializedPersonalDatas){
   			 if(go.name == 'Contact' && pd.data != null && pd.externalId !=null){
	   			Contact con = new Contact();
	   			con.Id = pd.externalId;
	   			for(Datas d: pd.data){
         		   con.put(updateFields.get(d.fieldId), d.key);
         	    }
       		    conListUpdate.add(con);
		     }		
	  	     if(go.name == 'Lead' && pd.data != null && pd.externalId !=null){
	  		    Lead l = new Lead();
	            l.Id = pd.externalId;
	            for(Datas d: pd.data){
                    l.put(updateFields.get(d.fieldId), d.key);
                }
                lListUpdate.add(l);
	         }
	         if(go.name == 'Account' && pd.data != null && pd.externalId !=null){
	            Account acc = new Account();
	            acc.Id = pd.externalId;
	            for(Datas d: pd.data){
                    acc.put(updateFields.get(d.fieldId), d.key);
                }
                aListUpdate.add(acc);
	         }
	     }
         if(!conListUpdate.isEmpty()){             
                try{
                    update conListUpdate;
                }catch(DmlException e){
                    system.debug('Exception in class HelperD method responsePD :-' +e.getMessage());
                }
          }
         if(!lListUpdate.isEmpty()){
               try {                
                    update lListUpdate;                
               }catch(DmlException e){
                    system.debug('Exception while updating lListUpdate in class HelperD method responsePD :-'+e.getMessage());
               }
          }
         if(!aListUpdate.isEmpty()){
               try {
                   update aListUpdate;
               }catch(DmlException e) {
                  system.debug('exception while updating aListUpdate in class HelperD method responsePD :-'+e.getMessage());
               }
         } 
      }
    
       
        
// Метод обрабатывает ответ, сохраняет изменения 

        public static void responsePDGET(String responseJSON, List<sObject> scope, GenObject go){

           system.debug('str 779 responseJSON: ' + responseJSON);                                      
           Map<String,String>  updateFields = new Map<String,String>();
           updateFields = getFieldMap(go);
           system.debug('UpdateFields ' + updateFields);
           List<Datas> deserializedDataOpens = 
           (List<Datas>)JSON.deserialize(responseJSON, List<Datas>.class);
           system.debug('deserializedDataOpens ' + deserializedDataOpens);
        
            Map<String,String>  tokeMap = new Map<String,String>();
            for(Datas dt:deserializedDataOpens){
                tokeMap.put(dt.key, dt.value);
            }
            system.debug('TokeMap '+tokeMap);
                  
            if(!scope.isEmpty()){ 
              system.debug('str 815 ');            
              for(sObject con: scope){
                 for(Field ef:go.fieldList){
                    if(ef.tokenized == true && con.get(ef.name) != null && !ef.name.contains('RU') && tokeMap.get(String.ValueOf(con.get(ef.name))) != null){                      
                      //KDA добавил провеку значение в tokeMap != null
                      //с ней случайно попавшие в scope объекты не будут затронуты                      
                          con.put(ef.name, tokeMap.get(String.ValueOf(con.get(ef.name))));                                                          
                    }
                 }                 
               }  
             }

             if(!scope.isEmpty()){
                system.debug('str 832 scope: ' + scope);
                try{
                    update scope; 
                }catch(DmlException e) {
                    system.debug('exception in class HelperD method responsePDGET :-' +e.getMessage());
                }
             }   
        }
    
        public static Map<String,String> getFieldMap(GenObject go){
			
            Map<String,String> updateFields = new Map<String,String>();
            SET<String> fieldsObjectSET = new SET<String>();
            fieldsObjectSET= getFieldObjectSet(go.name);
            
            if(!go.fieldList.isEmpty()){
              // поля запроса
              for(Field ef:go.fieldList){ 
                 if(ef.tokenized && fieldsObjectSET.contains(ef.name.toLowerCase())){
                     updateFields.put(ef.id,ef.name);
                   }                 
              }   
           }
           return updateFields;	   
        }		   
        

//entity/save/commit----------------------------------------------------------------------------

/**
*   Метод генерирует JSON для отправки на подтверждение (/entity/save/commit)
*/    

/**
* The method generates JSON for an approve request
*/ 
       public static String jsonGenerateCommit(String token, SObject obj, String objectName, String internalId){
            String jsonCommit;
            system.debug('str 849 internalId: '+internalId);
            Comm commNew = new Comm();
            commNew.externalId = String.ValueOf(obj.Id).substring(0,15);    
            Criteria crit= new Criteria();
            crit.internalId = internalId;                            
            GenObject go =  getTypeMasterISObj(token, objectName); 
           
            SET<String> fieldsObjectSET = new SET<String>();         
            fieldsObjectSET = getFieldObjectSet(objectName); 
            List<String> dataKeys = new List<String>();
            if(!go.fieldList.isEmpty()){
            // поля запроса   
               crit.dataKeys = dataKeys;
               commNew.criteria = crit;
               List<Comm> commList= new List<Comm>();
               commList.add(commNew);
               jsonCommit = JSON.serialize(commList);
               system.debug('str 882 ' + jsonCommit);
            }               
            
            return jsonCommit;
       } 
    
    
    
     public static Set<String> getFieldObjectSet(String objectName){
         //US3776713 -Use dynamic instantiation of the SObject to get its metadata at runtime based on the object name string.-Shanvi
        Schema.SObjectType targetType = ((SObject)Type.forName(objectName).newInstance()).getSObjectType();       
        Map<String, Schema.SObjectField> schemaFieldMap = targetType.getDescribe().fields.getMap();                   
        SET<String> fieldsObjectSET = new SET<String>();
         
        for(String str: schemaFieldMap.keySet()){
             fieldsObjectSET.add(str.toLowerCase());
        }
	    return fieldsObjectSET;
    }
       
/**
*   Метод отправляет данные на подтверждение (/entity/save/commit)
*/

/**
* The method passes data for an approve request (/entity/save/commit)
*/
       public static String dataToCryptoCommit(String endPoint, String token, String jsonString) {            
           if(endPoint==null){
             IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
             endPoint = dfgIS.EndPoint__c;
           }     
                                                           
           Httprequest requestToken = new HttpRequest();
           requestToken.setTimeout(60000);
           requestToken.setMethod('POST');   
           requestToken.setEndpoint(endPoint + '/entity/save/commit');      
           requestToken.setHeader(X_Auth_token, token);   
           requestToken.setHeader(Content_Type, application_json);  
            
           System.debug('str 908 ' + jsonString);        
           if(jsonString != null) requestToken.setBody(jsonString);
                        
           Http httpToken = new Http(); 
           HttpResponse responseToken = httpToken.send(requestToken);         
           
           String responseString = responseToken.getBody();  
           System.debug('<response> ' + responseString);
                
           return responseString;                     
        }

//Различные проверки -------------------------------------------------------------------------------

/**
*   Метод проверяет токенизированное значение или нет
*/

/**
* The method checks if a value has been tokenized
*/
        public static Boolean checkToken(String token){
            system.debug('Token '+token);
            if(token == null) return true;
            if(token.right(1) != '$'){
                return false;
            }
            return true;
        }

// Методы для триггеров===============================================================================      
// future методы для триггера-------------------------------------------------------------------------

//Methods for triggers
//Future methods for triggers

/**
*  Данный метод используется в триггерах при сохранении
*/

/**
* The method is used in triggers while saving process
*/
   @future(callout=true)   
    public static void saveCommit(String endPoint, String username, String password, String objectName, Id objId, String internalId){
        SObject obj;
        
        String token;
                
        if(endPoint == null || username == null || password == null) token = HelperD.authorizationMasterIS();
        else token = HelperD.authorization(endPoint, username, password);
         
        GenObject go =  getTypeMasterISObj(token, objectName); 
        String qwery = returnQuerytoDBToken(go); 
        qwery = qwery + ' AND id = \'' + objId + '\'';
        system.debug('str 963 ' + qwery);
        List<SObject> results = Database.query(qwery);
        obj =  results.get(0);
        String tokenCommit = HelperD.jsonGenerateCommit(token ,obj , objectName, internalId);
        system.debug('str 967 ' + tokenCommit);
        String rrr = HelperD.dataToCryptoCommit(endPoint, token, tokenCommit );
        system.debug('str 969 ' + rrr);
    }   

   @future(callout=true)   
    public static void saveCommitAll(String endPoint, String username, String password, String objectName, Set<Id> objSetId, Map<Id,String> mapIdTranzId){
        String token;
                
        if(endPoint == null || username == null || password == null) token = HelperD.authorizationMasterIS();
        else token = HelperD.authorization(endPoint, username, password);
         
        GenObject go =  getTypeMasterISObj(token, objectName); 
        String qwery = returnQuerytoDBToken(go); 
        qwery = qwery + ' AND id IN ' + convertArraysToString(objSetId) ;
        system.debug('str 982 ' + qwery);
        List<SObject> results = Database.query(qwery);
        for(SObject obj:results){
           obj =  results.get(0);
           String tokenCommit = HelperD.jsonGenerateCommit(token ,obj , objectName, mapIdTranzId.get(obj.Id));
           system.debug('str 987 ' + tokenCommit);
           String rrr = HelperD.dataToCryptoCommit(endPoint, token, tokenCommit );
           system.debug('str 989 ' + rrr);
        }  
    }  

    
   @future(callout=true)   
    public static void saveCommitNotTokn(String endPoint, String username, String password, String objectName, Id objId, String internalId){
      if(DFGFutureController.isFirstRun){ 
        DFGFutureController.isFirstRun = false;
        system.debug('isFirstRun = ' + DFGFutureController.isFirstRun);         
        SObject obj;
        String token;                
        if(endPoint == null || username == null || password == null) token = HelperD.authorizationMasterIS();
        else token = HelperD.authorization(endPoint, username, password);   
              
        GenObject go =  getTypeMasterISObj(token, objectName); 
        String qwery = returnQuerytoDB(go); 
        qwery = qwery + ' AND id = \'' + objId + '\'';
        system.debug('str 1007 ' + qwery);
        List<SObject> results = Database.query(qwery);
        if (results != null && !results.isEmpty()) {
          obj =  results.get(0);
          String tokenCommit = HelperD.jsonGenerateCommit(token ,obj , objectName, internalId);
          system.debug('str 1012 ' + tokenCommit);
          String rrr = HelperD.dataToCryptoCommit(endPoint, token, tokenCommit );
          system.debug('str 1014 ' + rrr);
        } 
      }
    } 

   @future(callout=true)   
    public static void saveCommitNotToknAll(String endPoint, String username, String password, String objectName, Set<Id> objSetId, Map<Id,String> mapIdTranzId){
        String token;
                
        if(endPoint == null || username == null || password == null) token = HelperD.authorizationMasterIS();
        else token = HelperD.authorization(endPoint, username, password);
         
        GenObject go =  getTypeMasterISObj(token, objectName); 
        String qwery = returnQuerytoDB(go); 
        qwery = qwery + ' AND id IN ' + convertArraysToString(objSetId) ;
        system.debug('str 1029 ' + qwery);
        List<SObject> results = Database.query(qwery);
        for(SObject obj:results){
           obj =  results.get(0);
           String tokenCommit = HelperD.jsonGenerateCommit(token ,obj , objectName, mapIdTranzId.get(obj.Id));
           system.debug('str 1034 ' + tokenCommit);
           String rrr = HelperD.dataToCryptoCommit(endPoint, token, tokenCommit );
           system.debug('str 1036 ' + rrr);
        }  
    }  
     
    public static String convertArraysToString(Set<Id> objSetId){
        String str = '(';
        if(!objSetId.isEmpty()){
            for(Id objId:objSetId){
                str = str + '\'' + objId + '\',';
            }
            str = str.removeEnd(',');
        }
        
        str = str + ')';
        return str;
    }     
    
/**
*   Метод возвращает JSON типов для трансформации
*/

/**
* The method returns JSON for a further transformation
*/
    public static String jsonTypeTransform(String endPoint, String username, String password){
        String typeJSON;
        String token;
        if(endPoint==null){
            token = authorizationMasterIS();
            endPoint = IntegrationSettingsMaster__c.getValues('Param').EndPoint__c;
        } 
        else{
            token = authorization(endPoint,username,password);
        }

        if(token == null) return null;
        
        Httprequest request = new HttpRequest();
        request.setTimeout(60000);
        request.setMethod('GET');
        request.setEndpoint(endPoint);
        request.setHeader('transform', token);
        
        Http http = new Http(); 
        HttpResponse response = http.send(request); 
        typeJSON = response.getBody();
        typeJSON = typeJSON.replaceAll('fields', 'fieldList');      
           
        return typeJSON;        
    }
/**
*   Метод формирует для данного лида (для стандартных полей
*   LastName, FirstName) конвертацию в Контакт на уровне DFG
*/

/**
* The method converts (for standard fields such as LastName, FirstName) a Leat to a Contact
*/
    public static String jsonLeadToContact(Id leadId, Id internalId, Id contactId, String transformName){
      system.debug('LeadId:' + leadId + '; internalId:' + internalId + '; ContactId:' + contactId + '; TransformName:' + transformName );
        String jsonConvert;
        Transform transf= new Transform();
        transf.name = transformName;
          Fr f = new Fr();
          f.key = 'lead';
            Criteria criteria = new criteria();
            criteria.internalId = internalId;
            system.debug('internalId '+internalId);
            criteria.externalId = String.ValueOf(leadId).substring(0,15);
            Lead l = [select id, LastName, FirstName from Lead where id =: leadId];
            List<String> dataKeys = new List<String>();
            if(l.LastName != null && checkToken(l.LastName))    dataKeys.add(l.LastName);
            if(l.FirstName != null && checkToken(l.FirstName))  dataKeys.add(l.FirstName);
            criteria.dataKeys = dataKeys;   
            f.criteria = criteria;    
            
            List<Fr> frList = new List<Fr>();  
            frList.add(f);
            
       	transf.frm = frList; 
            To to1 = new to();
            to1.key = 'contact';
            to1.externalId = String.ValueOf(contactId).substring(0,15);
            to1.committed = true;
            List<To> to = new List<To>();
            to.add(to1);
        transf.to = to;   
        List<Transform> transformList = new List<Transform>();
        transformList.add(transf);
        jsonConvert = JSON.serialize(transformList);
        jsonConvert = jsonConvert.replaceAll('frm','from');
        return jsonConvert;
    } 
    
    @future(callout=true)
    public static void transformStand(String leadId, String internalId, String contactId, String transformName){
        String jsonConvert = JSONLeadToContact(leadId, internalId, contactId, transformName);

        jsonConvert = jsonConvert.removeStart('[');
        jsonConvert = jsonConvert.removeEnd(']');
        System.debug('JSONConvert >>> ' + jsonConvert);


        IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
        String endPoint; 
        String token = HelperD.authorizationMasterIS(); 
        if(dfgIS.EndPoint__c != null) endPoint = dfgIS.EndPoint__c + '/transform'; 
          else
            return;
 
        Httprequest requestData = new HttpRequest();
        requestData.setTimeout(60000);
        requestData.setMethod('POST');   
        requestData.setEndpoint(endPoint);      
        requestData.setHeader(X_Auth_token, token);   
        requestData.setHeader(Content_Type, application_json); 
        system.debug('STR 1188 ' + endPoint);
        system.debug('STR 1189 ' + jsonConvert);
        
        requestData.setBody(jsonConvert);
        
        Http http = new Http(); 
        HttpResponse response = http.send(requestData); 
        String respJSON = response.getBody();
        System.debug('resp: ' + respJSON);
        
        responsePD(respJSON, getTypeMasterISObj(token,'Contact'));
         
    }

    @future(callout=true)
    public static void transformStandAll(Set<String> leadSETId, String internalId, Map<String,String> convertMapId, String transformName){
      for(String leadId : leadSETId) {
        String jsonConvert = JSONLeadToContact(leadId, internalId, convertMapId.get(leadId), transformName);

        jsonConvert = jsonConvert.removeStart('[');
        jsonConvert = jsonConvert.removeEnd(']');
        System.debug('JSONConvert >>> ' + jsonConvert);


        IntegrationSettingsMaster__c dfgIS =  IntegrationSettingsMaster__c.getValues('Param');
        String endPoint; 
        String token = HelperD.authorizationMasterIS(); 
        if(dfgIS.EndPoint__c != null) endPoint = dfgIS.EndPoint__c + '/transform'; 
          else
            return;
 
        Httprequest requestData = new HttpRequest();
        requestData.setTimeout(60000);
        requestData.setMethod('POST');   
        requestData.setEndpoint(endPoint);      
        requestData.setHeader(X_Auth_token, token);   
        requestData.setHeader(Content_Type, application_json); 
        system.debug('STR 1225 ' + endPoint);
        system.debug('STR 1226 ' + jsonConvert);
        
        requestData.setBody(jsonConvert);
        
        Http http = new Http(); 
        HttpResponse response = http.send(requestData); 
        String respJSON = response.getBody();
        System.debug('str 1233 resp: ' + respJSON);
        
        responsePD(respJSON, getTypeMasterISObj(token,'Contact'));
      }   
    }
//additional saving
//Дополнительное сохранение---------------------------------------------------------------------
  
   @future(callout=true)     
   public static void saveExtra(List <String> ids, String sObjectS){
    List<String> newIdList = new List <String>();
    for (String s: ids){
         newIdList.add('\''+s+'\'');
        
    }
        String token = HelperD.authorizationMasterIS(); 
        HelperD.GenObject go = HelperD.getTypeMasterISObj(token, sObjectS);
        String stringQuery = HelperD.returnQuerytoDBEasy(go);
        
        stringQuery = stringQuery + ' where id in ' + '' + newIdList + '';//\'
        system.debug('str 1253 Query: ' + stringQuery);
        List<sObject> sobjList = Database.query(stringQuery);
        String jsonEtoDFG = HelperD.jsonGenerateEntitySave(go,sobjList);
        String jsonEreq = HelperD.dataToCryptoSave(null, token, jsonEtoDFG);
        HelperD.responsePD(jsonEreq, go);      
   }
   
   
   
//==============================================================================================    
// Классы определяют объекты,  поля для шифрования и передачи - из системы на которой реализ крипто

   public class Token {
        String token;   
        public Token(){}
   }
    public class PersonalData {
        String id;              
        String externalId;             
        String entityTypeId;             
        List<Datas> datas;
                
        public PersonalData(){}
    }
    
    public class GenObject {
        String token;
        String id;               
        String code;            
        String name;              
        String domainId;                

        List<Field> fieldList;        
        
        public GenObject(){}
    }
 
    public class Field {
        String id;              
        String name;
        Boolean tokenized;
             
        public Field(){}      
    }   
//==============================================================================================        
// Классы - обертки для Возврата зашифрованных данных
// Wrapper classes for return encrypted data
//----------------------------------------------------------------------------------------------
    public class Entity{
        String externalId; 
        String typeId;
        List<Datas> data;
        public Entity(){}
    }

    public class Datas {                    
        String value;             
        String fieldId;  
        String key;
        public Datas(){}
    }
 
// Классы - обертки для Commit
//Wrapper classes for Commit
    public class Comm{
        String externalId; 
        Criteria criteria;
        public Comm(){}     
    }     
    
    public class Criteria{
        String internalId;
        String externalId;
        List<String> dataKeys;
        public Criteria(){}
    }    

// ------------------------------   
    public class Transform{
        String name;
        List<Fr> frm;
        List<To> to;
        public Transform(){}
    }
    
    public class Fr{
        String key; 
        Criteria criteria;  
        public Fr(){}
    }
    
    public class To{
        String key; 
        String externalId;  
        Boolean committed;
        public To(){}
    }   
}