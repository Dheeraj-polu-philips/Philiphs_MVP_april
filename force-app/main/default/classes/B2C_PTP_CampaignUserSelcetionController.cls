public class B2C_PTP_CampaignUserSelcetionController{
    
        public SelectOption[] allPTPUsers { get; set; }
        public SelectOption[] selectedPTPUsers { get; set; }
        public SelectOption[] leftOptions { get; set; }
        public SelectOption[] rightOptions { get; set; }
        public Date regStartDate { get; set; }
        public Date regEndDate { get; set; }
        public Boolean partcipatedBefore { get; set; }
        public Boolean currentlyParticipating{ get; set; }
        public string searchText { get; set; }
        public Boolean checkPTStatus { get; set; }
        Public boolean lightningFlag{get;set;}
        Public List<campaignUserWrapper> LstCampaignUser{get;set;}
        Public  String testId { get; set; }
        Product_Test_Campaign_User__c newCU;
        public B2C_PTP_CampaignUserSelcetionController() {
            checkPTStatus = false;
            selectedPTPUsers = new List<SelectOption>();
            testId = apexpages.currentpage().getparameters().get('id');
            Product_Test__c pro = [SELECT Name,Status__c , Id,Locale__r.Loacle_ID__c FROM Product_Test__c where Id=: testId];
            List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' Limit 100];    
            List<Product_Test_Campaign_User__c> invitedUsers= [SELECT PTP_Registered_User__r.FirstName,PTP_Registered_User__r.LastName,Status__c,Email__c FROM Product_Test_Campaign_User__c where Send_Email__c =: true and Product_Test__c =: testId];    
            selectedUser(accs,invitedUsers);
             if(pro.Status__c == 'Enlistment open - Invite testers'){
            checkPTStatus = true;
            }
            else if(pro.Status__c == 'Closed - Published' || pro.Status__c == 'Closed - Archived'){//Closed - Published

             ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'You can not invite testers as Product test status is closed' ));
            }
            else{            // if(pro.Status__c == 'Draft'){//Closed - Published

             ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'please move the Product test status to "Enlistment open - Invite testers" to send invites' ));
            }
            
            lightningFlag = [select id,UserPreferencesLightningExperiencePreferred from user  where id = :userinfo.getUserId()].UserPreferencesLightningExperiencePreferred;
       }
        Public class campaignUserWrapper
        {
          Public Product_Test_Campaign_User__c cUser{get;set;}
          Public String Name {get;set;}
          
          Public campaignUserWrapper(Product_Test_Campaign_User__c cUseralias)
          {
           this.cUser=cUseralias;
           this.Name=cUseralias.PTP_Registered_User__r.FirstName +' '+cUseralias.PTP_Registered_User__r.LastName;
           
          }
        }
        
        private void setOptions(SelectOption[] options, String value) {
            options.clear();
            String[] parts = value.split('&');
            for (Integer i=0; i<parts.size()/2; i++) {
                options.add(new SelectOption(EncodingUtil.urlDecode(parts[i*2], 'UTF-8'), 
                  EncodingUtil.urlDecode(parts[(i*2)+1], 'UTF-8')));
            }
        }
        
        public String leftOptionsHidden { get; set {
               leftOptionsHidden = value;
               setOptions(leftOptions, value);
            }
        }
        
        public String rightOptionsHidden { get; set {
               rightOptionsHidden = value;
               setOptions(rightOptions, value);
            }
        }
        
        public PageReference saveUserSelection() {
            List<Product_Test_Campaign_User__c> createCampaignUser = new List<Product_Test_Campaign_User__c>();
            for ( SelectOption crtCU : selectedPTPUsers) {
                system.debug('usernkn' + crtCU.getValue());
                newCU = new Product_Test_Campaign_User__c();
                newCU.PTP_Registered_User__c = crtCU.getValue();
                newCU.Product_Test__c = testId;
                newCU.Status__c = 'Pending Confirmation';
                newCU.Send_Email__c = true;
                createCampaignUser.add(newCU);
            }
            Insert createCampaignUser;
            Pagereference ref = new Pagereference('/apex/B2C_PTP_CampaignUserSelection?Id='+testId);
            ref.setRedirect(true);                            
            return ref;  
        }
        
        public PageReference reduceUserResult() {
             system.debug('searchText' + searchText );
             system.debug('regStartDate ' + regStartDate);
             system.debug('regEndDate' + regEndDate);
             system.debug('partcipatedBefore' + partcipatedBefore );
             system.debug('currentlyParticipating' + currentlyParticipating);
             Boolean error;
             Product_Test__c pro = [SELECT Name, Id,Locale__r.Loacle_ID__c FROM Product_Test__c where Id=: testId];
             List<Product_Test_Campaign_User__c> invitedUsers= [SELECT PTP_Registered_User__r.FirstName,PTP_Registered_User__r.LastName,Status__c,Email__c FROM Product_Test_Campaign_User__c where Send_Email__c =: true and Product_Test__c =: testId];    
             if(searchText != '')
             {  
                if(partcipatedBefore == true && currentlyParticipating == true && (regStartDate  != null && regEndDate != null))
                {
                    if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND In_Active_Tests__c=: currentlyParticipating AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    }
                }
                else if(partcipatedBefore == true && currentlyParticipating == false && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == false && currentlyParticipating == true && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND In_Active_Tests__c=: currentlyParticipating Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);            
                 }
                else if(partcipatedBefore == false && currentlyParticipating == false && (regStartDate  != null && regEndDate != null))
                {
                       if(regEndDate < regStartDate  ){ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    } 
                }
                else if(partcipatedBefore == true && currentlyParticipating == true && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND In_Active_Tests__c=: currentlyParticipating AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == false && currentlyParticipating == true && (regStartDate  != null && regEndDate != null))
                {    
                     if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND In_Active_Tests__c=: currentlyParticipating Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    }
                }
                else if(partcipatedBefore == true && currentlyParticipating == false && (regStartDate  != null && regEndDate != null))
                {
                     if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    }
                }
                else
                {
                    List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText)];
                    error = reduceAvailableUser(accs,invitedUsers);
                }
            }
            else
            {   
                if(partcipatedBefore == true && currentlyParticipating == true && (regStartDate  != null && regEndDate != null))
                {
                    if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND In_Active_Tests__c=: currentlyParticipating AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    }
                }
                else if(partcipatedBefore == true && currentlyParticipating == false && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == false && currentlyParticipating == true && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND In_Active_Tests__c=: currentlyParticipating Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);            
                 }
                else if(partcipatedBefore == false && currentlyParticipating == false && (regStartDate  != null && regEndDate != null))
                {
                       if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    } 
                }
                else if(partcipatedBefore == true && currentlyParticipating == true && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND In_Active_Tests__c=: currentlyParticipating AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == false && currentlyParticipating == true && (regStartDate  != null && regEndDate != null))
                {    
                     if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND In_Active_Tests__c=: currentlyParticipating Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    }
                }
                else if(partcipatedBefore == true && currentlyParticipating == false && (regStartDate  != null && regEndDate != null))
                {
                     if(regEndDate < regStartDate  ){
                       ApexPages.addMessage(new ApexPages.Message( ApexPages.SEVERITY.ERROR , 'End Date can not be less than the Start Date.' )); 
                    }
                    else
                    {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND Participated_before__c =: partcipatedBefore Limit 100];    
                        error = reduceAvailableUser(accs,invitedUsers);
                    }
                }
                else
                {
                    List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' Limit 100];
                    error = reduceAvailableUser(accs,invitedUsers);
                }
            }
            if(error == true)
            {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error,'No User Found.. Please refine your Filter/Search Criteria'));
            }
            return null;
        }
        
        public PageReference removeFilter() {
             regStartDate = null;
             regEndDate =  null;
             partcipatedBefore = false;
             currentlyParticipating = false;
             Product_Test__c pro = [SELECT Name, Id,Locale__r.Loacle_ID__c FROM Product_Test__c where Id=: testId];
             List<Product_Test_Campaign_User__c> invitedUsers= [SELECT PTP_Registered_User__r.FirstName,PTP_Registered_User__r.LastName,Status__c,Email__c FROM Product_Test_Campaign_User__c where Send_Email__c =: true and Product_Test__c =: testId];    
            if(searchText != '')
            {  
                    List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND (Name LIKE :('%' + searchText + '%') OR PersonEmail =: searchText) Limit 100];    
                    selectedUser(accs,invitedUsers);
                    
            }
            else
            {  
                    List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' Limit 100];
                    selectedUser(accs,invitedUsers);
            }
           
            return null;
        }
        
      public PageReference clearSearchResults() {
                searchText = '';
                Product_Test__c pro = [SELECT Name, Id,Locale__r.Loacle_ID__c FROM Product_Test__c where Id=: testId];
                List<Product_Test_Campaign_User__c> invitedUsers= [SELECT PTP_Registered_User__r.FirstName,PTP_Registered_User__r.LastName,Status__c,Email__c FROM Product_Test_Campaign_User__c where Send_Email__c =: true and Product_Test__c =: testId];    
                if(partcipatedBefore == true && currentlyParticipating == true && (regStartDate  != null && regEndDate != null))
                {
                     List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND In_Active_Tests__c=: currentlyParticipating AND Participated_before__c =: partcipatedBefore Limit 100];    
                        selectedUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == true && currentlyParticipating == false && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND Participated_before__c =: partcipatedBefore Limit 100];    
                        selectedUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == false && currentlyParticipating == true && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND In_Active_Tests__c=: currentlyParticipating Limit 100];    
                        selectedUser(accs,invitedUsers);         
                 }
                else if(partcipatedBefore == false && currentlyParticipating == false && (regStartDate  != null && regEndDate != null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate Limit 100];    
                        selectedUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == true && currentlyParticipating == true && (regStartDate  == null && regEndDate == null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND In_Active_Tests__c=: currentlyParticipating AND Participated_before__c =: partcipatedBefore Limit 100];    
                        selectedUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == false && currentlyParticipating == true && (regStartDate  != null && regEndDate != null))
                {    
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND In_Active_Tests__c=: currentlyParticipating Limit 100];    
                        selectedUser(accs,invitedUsers);
                }
                else if(partcipatedBefore == true && currentlyParticipating == false && (regStartDate  != null && regEndDate != null))
                {
                        List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' AND CreatedDate >=: regStartDate and CreatedDate <=: regEndDate AND Participated_before__c =: partcipatedBefore Limit 100];    
                        selectedUser(accs,invitedUsers);
                }
                else
                {
                    List<Account> accs= [SELECT Name,PersonEmail,Id FROM Account where Locale__c =: pro.Locale__r.Loacle_ID__c AND PTP_Blacklisted__c =: false AND (Permission_Granted__c =: 'Opt In') AND UUID__c !=: '' Limit 100];
                    selectedUser(accs,invitedUsers);
                }
         return null;
         }
       
         public void selectedUser(List<Account> accs, List<Product_Test_Campaign_User__c> invitedUsers)
         {
         if( allPTPUsers == null)
         {
         allPTPUsers = new List<SelectOption>();
         }
         else
         {
         allPTPUsers.Clear();
         }
         LstCampaignUser= new List<campaignUserWrapper>();
         for(Product_Test_Campaign_User__c cualias : invitedUsers)
                    {    
                         LstCampaignUser.add(new campaignUserWrapper(cualias));
                         for (Integer i = accs.size() - 1; i >= 0 ; --i) {
                            if (accs.get(i).get('id') == cualias.get('PTP_Registered_User__c')) {
                            accs.remove(i);
                            }
                        }
                    }
                for (Account cu : accs) {
                allPTPUsers.add(new SelectOption(cu.Id, cu.Name));
                }
         }
         
         public Boolean reduceAvailableUser(List<Account> accs, List<Product_Test_Campaign_User__c> invitedUsers)
         {
            Boolean showError;
            if( allPTPUsers == null)
            {
            allPTPUsers = new List<SelectOption>();
            }
            else
            {
            allPTPUsers.Clear();
            }
            LstCampaignUser= new List<campaignUserWrapper>();
            for(Product_Test_Campaign_User__c cualias : invitedUsers)
                    {    
                         LstCampaignUser.add(new campaignUserWrapper(cualias));
                         for (Integer i = accs.size() - 1; i >= 0 ; --i) {
                            if (accs.get(i).get('id') == cualias.get('PTP_Registered_User__c')) {
                            accs.remove(i);
                            }
                        }
                    }
               
            if(accs.size() > 0)
            {
                 for (Account cu : accs) {
                allPTPUsers.add(new SelectOption(cu.Id, cu.Name));
                }
            }
            else
            {
            showError = true;
            }
            return showError;
         }
     }