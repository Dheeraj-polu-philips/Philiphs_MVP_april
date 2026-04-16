/*===================================================================================
* Class :            B2C_CAPA_AbandonedChats_Batch 
* Author :          Rohit Saraogi
* Version :         1.0
* Description :     
* Created Date :    12-April-2022
* Iteration :       1
* Date Modified             Modified By             Description of the update
22nd July 2022           Rohit Saraogi        Story no - 2126002,Taken into Consideration the cases which has type LeaveVisitor and owner Automated Process
2nd Sept 2022              Neha W                 Story no -2203126, code optimization
14th Sept 2022              Neha W                 Story no -2226768, Non english country implementation

V2: 17-June-2024		Shrivatsa S		      SIMP-3118891-Match The Case Description with Wordset For Safety Keywords 

==================================================================================*/
global class B2C_CAPA_AbandonedChats_Batch implements Database.Batchable<sObject>,Schedulable, Database.stateful {
    global List<Case> NonSafetyCase  = new List<Case>();  //List Of NonSaftey Case
    
    global List<String> EmailTempNameList = new List<String>(); //List Of EmailTemplate 
    public static boolean BypassAbandonedChatEmail = false; 
    // Story - 2413858 Code added By Rohit Start
    global Map<ID,ID> ContactidbyAccid = new MAp<Id,ID>();//Map of Accountid and its Contactid for Email
    // Story - 2413858 Code added By Rohit End
    global Map<String,Safety_Word_By_Language__c> safetyWordLangMap = Safety_Word_By_Language__c.getAll();//Fetch All data from Custom Setting Safety_Word_By_Language__c
    global Map<String,Safety_Word_Language_By_Country__c> safetyWordCtyMap = Safety_Word_Language_By_Country__c.getAll();//Fetch All data from Custom Setting Safety_Word_Language_By_Country__c
    global String ownerId = [Select Id From User Where Name = 'Automated Process'].Id;
    global List<Safety_Word_By_Language__c> sfLangList = new List<Safety_Word_By_Language__c>([Select Id, Name, Word_Set_1__c, Word_Set_2__c, Word_Set_3__c,Word_Set_4__c,Word_Set_5__c, Word_Set_6__c, Word_Set_7__c, Word_Set_8__c,Word_Set_9__c,Word_Set_10__c, Word_Set_11__c, Word_Set_12__c, Word_Set_13__c, Word_Set_14__c, Word_Set_15__c from Safety_Word_By_Language__c]);
    global Database.QueryLocator start(Database.BatchableContext BC){
        //Fetching The List of All LiveChat Transcript , Related Caseid and its  relevant ChatButton Name
        integer Cday = Integer.valueof(Label.CAPA_Sysdate);
        Datetime SysDate = System.now()- Cday; 
        List<LiveChatTranscript> liveChatId = new List<LiveChatTranscript>([Select Id,CaseId,LiveChatButtonId,LiveChatButton.Developername 
                                                                            From LiveChatTranscript 
                                                                            Where Id IN (SELECT LiveChatTranscriptId 
                                                                                         FROM LiveChatTranscriptEvent 
                                                                                         Where (Type = 'ChasitorIdleTimeout' OR Type = 'ConnectionTimeout' OR Type = 'CancelNoAgent'OR Type = 'LeaveVisitor'  )AND SystemModstamp > :SysDate) 
                                                                            AND Case.IsClosed = false 
                                                                            AND Case.Origin = 'Chat' 
                                                                            AND Case.Status = 'new'
                                                                            Limit 50000]);
        
        Set<Id> caseId = new Set<Id>(); 
        For(LiveChatTranscript lct : liveChatId){
            caseId.add(lct.CaseId); 
        }        
        
        Set<Id> abandonCaseId = new Set<Id>();
        For(Case csc : [Select Id, Origin, CaseNumber, Status, OwnerId From Case Where Origin = 'Chat' AND OwnerId =: ownerId AND Status = 'New' AND Id IN : CaseId]){
            abandonCaseId.add(csc.Id);
        }        
        String query = 'Select Id, CaseId , LiveChatButtonId,LiveChatButton.Developername From LiveChatTranscript Where CaseId In : abandonCaseId';
        
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<LiveChatTranscript> liveChatId ){
        List<Case> PotentialSafetyCase  = new List<Case>();  //List Of Potential Saftey Case
        List<Case> CasewithoutAccount  = new List<Case>();  //List Of CasewithoutAccount
        List<Case> tempNonSafetyCase  = new List<Case>();
        
        List<String> LiveChatTranscriptIDList  = new list<String>();  //List of CaseID               
        For(LiveChatTranscript lct : liveChatId){
            LiveChatTranscriptIDList.add(lct.CaseId);
        }        
        
        //Making Saftyword Dictionary in Wordset and storing them Lang wise  
        String wordSet ='';
        Map<String,String> LangWordSetMap = new map<String,String>();
        For(Safety_Word_By_Language__c sfLang : sfLangList){
            // Null Check for word set
            if(!String.isEmpty(sfLang.Word_Set_1__c )){
                wordSet += sfLang.Word_Set_1__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_2__c )){
                wordSet += sfLang.Word_Set_2__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_3__c )){
                wordSet += sfLang.Word_Set_3__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_4__c )){
                wordSet += sfLang.Word_Set_4__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_5__c )){
                wordSet += sfLang.Word_Set_5__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_6__c )){
                wordSet += sfLang.Word_Set_6__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_7__c )){
                wordSet += sfLang.Word_Set_7__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_8__c )){
                wordSet += sfLang.Word_Set_8__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_9__c )){
                wordSet += sfLang.Word_Set_9__c +',';
            }
            if(!String.isEmpty(sfLang.Word_Set_10__c )){
                wordSet += sfLang.Word_Set_10__c;
            }
            if(!String.isEmpty(sfLang.Word_Set_11__c )){
                wordSet += sfLang.Word_Set_11__c;
            }
            if(!String.isEmpty(sfLang.Word_Set_12__c )){
                wordSet += sfLang.Word_Set_12__c;
            }
            if(!String.isEmpty(sfLang.Word_Set_13__c )){
                wordSet += sfLang.Word_Set_13__c;
            }
            if(!String.isEmpty(sfLang.Word_Set_14__c )){
                wordSet += sfLang.Word_Set_14__c;
            }
            if(!String.isEmpty(sfLang.Word_Set_15__c )){
                wordSet += sfLang.Word_Set_15__c;
            }
            wordSet = wordSet.removeEnd(',').toLowerCase();             
            LangWordSetMap.put(sfLang.Name,wordSet);
            wordSet = '';
        }

        Map<id,case> caseListMap = new map<id,case>([Select Id,caseCustomEmail__c, Origin,AccountId,ContactId, CaseNumber, Description, Status, OwnerId, ContactEmail,Country__c From Case Where Id IN :LiveChatTranscriptIDList]);                     
        Set<ID> accid = new Set<ID>();//It will fetch all Accountid from the cases		
        //Running For Loop on All the relevant LiveChatTranscript List fetched to identify Potential Safety n Non-Safety case
        For(LiveChatTranscript lct1 : liveChatId)    
        {
			
            String chatButtonName = lct1.LiveChatButton.Developername;//Fetching LiveChat Button Name
            
            Safety_Word_Language_By_Country__c CountryLang = safetyWordCtyMap.get(chatButtonName);//Check if the LiveChat Button is in Custom Setting
            //Skip If the process is not applicable for that particular LiveChat Button 
            If(CountryLang != Null){ 
                String tempLang;
                String Etemp1;
                String emailLanguage;
                //Safety_Word_Language_By_Country__c  CountryLang = safetyWordCtyMap.get(chatButtonName);
                tempLang = CountryLang.Languages__c;//Store The Lang  En, Gen
                Etemp1 = CountryLang.Email_Template__c;//Store the Email Temp Name
                emailLanguage = CountryLang.Email_Language__c; // Langauge of email template in which email should be sent
                
                String   wordSet1;
                for(string temLang : tempLang.split(',')){
                    wordSet1 +=   LangWordSetMap.get(temLang);
                } 
                

                // Story - 2413858 Code added By Rohit Start
                Case caseList = caseListMap.get(lct1.caseId);
                If (caseList.AccountId != Null){
				accid.add(caseList.AccountId);
                }
                // Story - 2413858 Code added By Rohit End
                //boolean flag = false;
                
                //Match The Case Description with Wordset For Safety Keywords
                /*For(String str : wordSetList1){ 
                    if(caseList.Description != Null && caseList.Description.length() > 0 && caseList.Description.containsIgnoreCase(str) && str!=''){
                        flag = true;
                        break;
                    } 
                }*/
                boolean flag = false;    
                List<String> wordSetList1 = wordSet1.split(',');                
                for(string ss :caseList.Description.split(' ')){
                    if(wordSetList1.contains(ss.toLowerCase())){
                        flag = true;
                        break;
                    }                                            
                }

				
                //SIMP- 3118891-Match The Case Description with Wordset For Safety Keywords
                if (!flag){                    
                	for(String strW : wordSetList1){
                     	Map<String,Boolean> multiWords = new Map<String, Boolean>();						
                     	List<String> wordList = strW.split('\\+'); 
                        flag = true;
                    	for(String word: wordList){                        	
                       		String caret = word.replace('^',' ');                                                               
                        	if(caseList.Description.containsIgnoreCase(caret)){
                                multiWords.put(caret,true);
                        	}
                        	else{
                            	multiWords.put(caret,false);
                        	}
                    	}
                    	List<Boolean> checkFlag = multiWords.values();
                    	if(checkFlag.contains(false)){
                        	flag = false;
                        }
                        else{
                            break;
                        }                    
                	} 
                }

                if(flag == true){
                    Case csc = new Case(Id = caseList.Id);
                    csc.Potential_Safety_Case__c = True;
                    // fill new field name of cust settinh
                    csc.Case_Domain__c = 'Abandoned Chat - Keyword'; 
                    csc.Case_Type__c = 'Abandoned Chat - Keyword';
                    csc.Case_Reason__c = 'Abandoned Chat - Keyword';
                    csc.Product__c = Label.Capa_Product;
                    
                    If (caseList.AccountId != Null){
						csc.Language_Of_Country__c = emailLanguage;
						csc.SuppliedEmail = caseList.caseCustomEmail__c;
                        csc.Status = 'Waiting For Consumer';
                        PotentialSafetyCase.add(csc); //Adding the case to Global List
                    }Else{
                        csc.No_Info_Account__c = True;
                        csc.Status ='Closed';
                        CasewithoutAccount.add(csc); //Adding Cases without Account to Global list
                    }
                }else{
                    Case csc1 = new Case(Id = caseList.Id);
                    csc1.Email_Template_Name__c = Etemp1; /////// use it
                    csc1.Case_Domain__c = 'Abandoned Chat';
                    csc1.Case_Type__c = 'Abandoned Chat';
                    csc1.Case_Reason__c = 'Abandoned Chat';
                    csc1.Product__c = Label.Capa_Product;                   
                    csc1.Status = 'Closed';
                    					
                    If (caseList.AccountId != Null){
                        //NonSafetyCase.add(csc1);//Adding the case to Global List
                        csc1.AccountId = caseList.AccountId;
						csc1.Language_Of_Country__c = emailLanguage;
						csc1.SuppliedEmail = caseList.caseCustomEmail__c;
                        tempNonSafetyCase.add(csc1);
                    }Else{
                        csc1.No_Info_Account__c = True;
                        CasewithoutAccount.add(csc1);
                    }
                    If(!EmailTempNameList.contains(csc1.Email_Template_Name__c) ){ 
                        EmailTempNameList.add(csc1.Email_Template_Name__c); //Adding the EmailTemp Name to List
                    }     
                }           
            }
        }
        // Story - 2413858 Code added By Rohit Start
		List<Contact> cons = [Select Id,AccountId From Contact where AccountId IN:accid];
		For(Contact c : cons){
			ContactidbyAccid.put(c.AccountId,c.ID);
		}
        // Story - 2413858 Code added By Rohit End
        List<Error_Log__c> errorList = new List<Error_Log__c>();
        BypassAbandonedChatEmail = True; //By-passing B2C_InvokeOutboundTask Trigger    
        try{
            List<Case> allCaseList = new List<Case>();
            if( PotentialSafetyCase.Size() > 0 ){
                allCaseList.addall(PotentialSafetyCase); 
            }
            if( tempNonSafetyCase.Size() > 0 ){
                allCaseList.addall(tempNonSafetyCase);
                NonSafetyCase.addall(tempNonSafetyCase);
            }
            if( CasewithoutAccount.Size() > 0 ){
                allCaseList.addall(CasewithoutAccount);
            }

            if(allCaseList.size() > 0){
                Database.SaveResult[] srList = Database.update(allCaseList, false);
                // Iterate through each returned result
                for (Database.SaveResult sr : srList) {
                    if (sr.isSuccess()) {
                        //System.debug('Successfully updated case========' + sr.getId());
                    }
                    else {
                        // Operation failed, so get all errors                
                        for(Database.Error err : sr.getErrors()) {
                            //System.debug(err.getStatusCode() + '======errormsg======' + err.getMessage());
                            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CAPA Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = err.getMessage());
                            errorList.add(errLogRec);
                        }
                    }
                }
            }
        }
        Catch(Exception e){
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CAPA Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
            errorList.add(errLogRec);
        }
        //system.debug('errorList==='+errorList);
        if(!errorList.isEmpty() && errorList.size()>0){
            insert errorList;
        }
    }
    
    global void finish(Database.BatchableContext bc){

        List<EmailTemplate> emailTemplateList = [Select Id,name,Subject,Description,HtmlValue,DeveloperName,Body 
                                                 from EmailTemplate 
                                                 where name IN: EmailTempNameList];
        Map<String,EmailTemplate> EmailtempIdMap = new map<String,EmailTemplate>();
        For(EmailTemplate et :emailTemplateList)
        {
            EmailtempIdMap.put(et.name,et);
        }
        
        List<Messaging.SingleEmailMessage> EmailList = new List<Messaging.SingleEmailMessage>();
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address =: Label.Capa_Email];//Get the Sender address Id
        For(Case NSCase : NonSafetyCase)
        {
            If (EmailtempIdMap.Containskey(NSCase.Email_Template_Name__c)){
                
                //Send Email For All Non-safety Case
                Messaging.SingleEmailMessage message = new  Messaging.SingleEmailMessage();
                If(ContactidbyAccid.Containskey(NSCase.AccountId)){
				message.setTargetObjectId(ContactidbyAccid.get(NSCase.AccountId));
                }Else{
                    message.setTargetObjectId(Label.ContactId);
                }
                message.setOrgWideEmailAddressId(owea.get(0).Id);//Sender Address 
                //message.setSenderDisplayName(Label.Capa_Email);
                message.setUseSignature(false); 
                message.setBccSender(false); 
                message.setSaveAsActivity(true); 
                EmailTemplate emailTemplate =  EmailtempIdMap.get(NSCase.Email_Template_Name__c);
                Message.setTemplateID(emailTemplate.Id); 
                Message.setWhatId(NSCase.Id); //This is important for the merge fields in template to work
                Message.toAddresses = new String[] {NSCase.SuppliedEmail};
                    EmailList.add(Message);//Creating a list to send Email        
                
            } }  
        
        BypassAbandonedChatEmail = True; //By-passing B2C_InvokeOutboundTask Trigger
        
        Try{
            Messaging.SendEmailResult[] results = Messaging.sendEmail(EmailList);//Sending Email to the List       
        }
        Catch(Exception e){
            Error_Log__c errLogRec = new Error_Log__c(Source__c = 'CAPA Error', Message_Body__c = 'Errors List', Error_Status__c = 'New', Error_Description__c = e.getMessage()+' '+e.getStackTraceString());
            insert errLogRec;
        }
    }
    global integer cBatchSize = Integer.valueof(Label.CAPA_Batch_Size);
    global void execute (SchedulableContext scMain){
        B2C_CAPA_AbandonedChats_Batch bc = new B2C_CAPA_AbandonedChats_Batch();
        database.executeBatch(bc,cBatchSize);       
    }
}