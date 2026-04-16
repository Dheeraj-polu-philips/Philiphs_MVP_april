/*===================================================================================
* Class :          	B2C_CAPA_AbandonedChats_Batch_Readonly 
* Author :          Rohit Saraogi
* Version :         1.0
* Description :     
* Created Date :    12-April-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
  22nd July 2022           Rohit Saraogi          Taken into Consideration the cases which has type LeaveVisitor and owner Automated Process
==================================================================================*/
global class B2C_CAPA_AbandonedChats_Batch_Readonly implements Database.Batchable<sObject>,Schedulable, Database.stateful {
    
    global List<Case> PotentialSafetyCase  = new List<Case>();  //List Of Potential Saftey Case
    global List<Case> NonSafetyCase  = new List<Case>();  //List Of NonSaftey Case
    global List<Case> CasewithoutAccount  = new List<Case>();  //List Of CasewithoutAccount
    global List<String> EmailTempNameList = new List<String>(); //List Of EmailTemplate
    public static boolean BypassAbandonedChatEmail = false;
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        //Fetching The List of All LiveChat Transcript , Related Caseid and its  relevant ChatButton Name
        integer Cday = Integer.valueof(Label.CAPA_Sysdate);
        Datetime SysDate = System.now()- Cday;
        System.debug('SysDate'+SysDate);        
        List<LiveChatTranscript> liveChatId = new List<LiveChatTranscript>([Select Id,CaseId,LiveChatButtonId,LiveChatButton.Developername From LiveChatTranscript Where Id IN (SELECT LiveChatTranscriptId FROM LiveChatTranscriptEvent Where (Type = 'ChasitorIdleTimeout' OR Type = 'ConnectionTimeout' OR Type = 'CancelNoAgent'OR Type = 'LeaveVisitor') AND SystemModstamp > :SysDate ) AND Case.IsClosed = false AND Case.Origin = 'Chat' AND Case.Status = 'new' Limit 5000]);
        Set<Id> caseId = new Set<Id>();
        For(LiveChatTranscript lct : liveChatId){
            caseId.add(lct.CaseId);
        }        
        System.debug('caseIdsss'+caseId);
        
        String ownerId = [Select Id From User Where Name = 'Automated Process'].Id;
        
        Set<Id> abandonCaseId = new Set<Id>();
        For(Case csc : [Select Id, Origin, CaseNumber, Status, OwnerId From Case Where Origin = 'Chat' AND OwnerId =: ownerId AND Status = 'New' AND Id IN : CaseId]){
            abandonCaseId.add(csc.Id);
        }
        System.debug('abandonCaseId'+abandonCaseId);
        
        String query = 'Select Id, CaseId , LiveChatButtonId,LiveChatButton.Developername From LiveChatTranscript Where CaseId In : abandonCaseId';
        system.debug(query+' :-Query executed ');
        
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<LiveChatTranscript> liveChatId){
        system.debug(liveChatId +':-List inside execute method');
        
        List<String> LiveChatTranscriptIDList  = new list<String>();  //List of CaseID 
        List<LiveChatTranscript> LiveChatTranscriptList  = new list<LiveChatTranscript>(); //List of LiveChat Transcript 
        Map<id,LiveChatTranscript> chatButtonMap = new map<id,LiveChatTranscript>();  //Map of LiveChat Transcript ID and its object                   
        For(LiveChatTranscript lct : liveChatId){
            LiveChatTranscriptList.add(lct);
            LiveChatTranscriptIDList.add(lct.CaseId);
            chatButtonMap.put(lct.Id,lct);
        }        
        System.debug('LiveChatTranscriptList'+LiveChatTranscriptList);
        
        Map<String,Safety_Word_By_Language__c> safetyWordLangMap = Safety_Word_By_Language__c.getAll();//Fetch All data from Custom Setting Safety_Word_By_Language__c
        Map<String,Safety_Word_Language_By_Country__c> safetyWordCtyMap = Safety_Word_Language_By_Country__c.getAll();//Fetch All data from Custom Setting Safety_Word_Language_By_Country__c

        //Making Saftyword Dictionary in Wordset and storing them Lang wise 
        String wordSet ='';
        Map<String,String> LangWordSetMap = new map<String,String>();
        For(Safety_Word_By_Language__c sfLang : [Select Id, Name, Word_Set_1__c, Word_Set_2__c, Word_Set_3__c,Word_Set_4__c,Word_Set_5__c, Word_Set_6__c, Word_Set_7__c, Word_Set_8__c,Word_Set_9__c,Word_Set_10__c, Word_Set_11__c, Word_Set_12__c, Word_Set_13__c, Word_Set_14__c, Word_Set_15__c from Safety_Word_By_Language__c]){
            wordSet += sfLang.Word_Set_1__c +','+ sfLang.Word_Set_2__c +','+ sfLang.Word_Set_3__c +','+ sfLang.Word_Set_4__c +','+ sfLang.Word_Set_5__c;
            wordSet += ','+sfLang.Word_Set_6__c +','+ sfLang.Word_Set_7__c +','+ sfLang.Word_Set_8__c +','+ sfLang.Word_Set_9__c +','+ sfLang.Word_Set_10__c;
            wordSet += ','+ sfLang.Word_Set_11__c +','+ sfLang.Word_Set_12__c +','+ sfLang.Word_Set_13__c +','+ sfLang.Word_Set_14__c +','+ sfLang.Word_Set_15__c;
            LangWordSetMap.put(sfLang.Name,wordSet);
            wordSet = '';
        }
        
        //Fetching the Lang from the LiveChat Button name and its relevant Email Template
        Map<String,Safety_Word_Language_By_Country__c> CountryWordSetMap = new map<String,Safety_Word_Language_By_Country__c>();
        For(Safety_Word_Language_By_Country__c sfty : [Select Id, Name, Languages__c, Email_Template__c from Safety_Word_Language_By_Country__c Limit 50000]){
            CountryWordSetMap.put(sfty.Name,sfty);
        }
               
      	Map<id,case> caseListMap = new map<id,case>([Select Id,caseCustomEmail__c, Origin,AccountId,ContactId, CaseNumber, Description, Status, OwnerId, ContactEmail,Country__c From Case Where Id IN :LiveChatTranscriptIDList]);                     
        
        //Running For Loop on All the relevant LiveChatTranscript List fetched to identify Potential Safety n Non-Safety case
        For(LiveChatTranscript lct1 : LiveChatTranscriptList)    
        {
            String chatButtonName = chatButtonMap.get(lct1.id).LiveChatButton.Developername;//Fetching LiveChat Button Name
            system.debug(chatButtonName +'chatButtonName');
        
        
        Safety_Word_Language_By_Country__c safetyWordLangCount = safetyWordCtyMap.get(chatButtonName);//Check if the LiveChat Button is in Custom Setting
        system.debug(safetyWordLangCount +'safetyWordLangCount');
            
        //Skip If the process is not applicable for that particular LiveChat Button 
        If(safetyWordLangCount != Null){
            String tempLang;
            String Etemp1;
           	Safety_Word_Language_By_Country__c  CountryLang = CountryWordSetMap.get(chatButtonName);
         	tempLang = CountryLang.Languages__c;//Store The Lang
            Etemp1 = CountryLang.Email_Template__c;//Store the Email Temp Name
            system.debug(CountryLang.Email_Template__c+' :-Email_Template__c ');
            system.debug(CountryLang.Languages__c+' :-Lang  ');
                                 
            Set<String> langSet = new Set<String>(tempLang.split(','));
            System.debug('langSet'+langSet);
            String   wordSet1 =   LangWordSetMap.get(tempLang);
            List<String> wordSetList1 = wordSet1.split(',');
            
            //String caseDescription = 'ajbajfbasjbakjsbfjbasfjba; #@%#%#%#% kjnsfjasknfkjbkjnsaf jjnjnsjfnajnfajnsjfnaj burflsankflansflkansflkanslknasflknalksnflaknflkanflkansklfnalksfnalknflkanslkfnaslknfalnflanflnlkann burflsankflansflkansflkanslknasflknalksnflaknflkanflkansklfnalksfnalknflkanslkfnaslknfalnflanflnlkann burflsankflansflkansflkanslknasflknalksnflaknflkanflkansklfnalksfnalknflkanslkfnaslknfalnflanflnlkann burflsankflansflkansflkanslknasflknalksnflaknflkanflkansklfnalksfnalknflkanslkfnaslknfalnflanflnlkann brennenokok';
           	Case caseList = caseListMap.get(lct1.caseId);
            Integer flag = 0;
            
            //Match The Case Description with Wordset For Safety Keywords
            For(String str : wordSetList1){
                    System.debug('str'+str);
                    if(caseList.Description.containsIgnoreCase(str)){
                        flag ++;
                        System.debug('flag'+flag);
                        break;
                    }
            } 
                if(flag > 0){
                    Case csc = new Case();
                    csc.Id = caseList.Id;
                    csc.Potential_Safety_Case__c = True;
                  /*  csc.SuppliedEmail = caseList.caseCustomEmail__c;
                    csc.Case_Domain__c = 'abandoned chat – keyword';
                    csc.Case_Type__c = 'abandoned chat – keyword';
                    csc.Case_Reason__c = 'abandoned chat – keyword';
                    csc.Product__c = Label.Capa_Product; */
                    If (caseList.AccountId != Null){
                    // csc.Status = 'Waiting For Consumer';
                    PotentialSafetyCase.add(csc); //Adding the case to Global List
                    }Else{
                   // csc.No_Info_Account__c = True;
                   // csc.Status ='Closed';
                    CasewithoutAccount.add(csc);//Adding Cases without Account to Global list
                    }
                }else{
                    Case csc1 = new Case();
                    csc1.Id = caseList.Id;
                 /*   csc1.Email_Template_Name__c = Etemp1;
                    csc1.SuppliedEmail = caseList.caseCustomEmail__c;
                    csc1.Case_Domain__c = 'abandoned chat';
                    csc1.Case_Type__c = 'abandoned chat';
                    csc1.Case_Reason__c = 'abandoned chat';
                    csc1.Product__c = Label.Capa_Product;
                    csc1.Status = 'Closed'; */
                    System.debug('Closed the case');
                    If (caseList.AccountId != Null){
                    NonSafetyCase.add(csc1);//Adding the case to Global List
                    }Else{
                    csc1.No_Info_Account__c = True;
                    CasewithoutAccount.add(csc1);
                    }     
            }           
          }
        }
          BypassAbandonedChatEmail = True; //By-passing B2C_InvokeOutboundTask Trigger
          System.debug('BypassAbandonedChatEmail   -' + BypassAbandonedChatEmail);
        Try{
          Database.update(PotentialSafetyCase);
          Database.update(NonSafetyCase);
          Database.update(CasewithoutAccount);
          System.debug('Global list Updated');
        }
        Catch(Exception e){
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CAPA Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage());
            insert errLogRec;
        }
      }
    
    global void finish(Database.BatchableContext bc){
        }
    global integer cBatchSize = Integer.valueof(Label.CAPA_Batch_Size);
	global void execute (SchedulableContext scMain){
    B2C_CAPA_AbandonedChats_Batch bc = new B2C_CAPA_AbandonedChats_Batch();
    database.executeBatch(bc,cBatchSize);       
    }
}