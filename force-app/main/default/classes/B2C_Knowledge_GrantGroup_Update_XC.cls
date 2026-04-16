/****************************************************************************************
* Create By     :   Cognizant
* Create Date   :   12-April-2019
* Description   :   Class to update grant group 
* Modification Log:
*   -------------------------------------------------------------------------------------
*   * Developer           Date          Description
*   *-----------------------------------------------------------------------------------
*   * Sai Harish          12-April-2019       Created  
*   * Piyush Sharma		  14-May-2021		  Modified (US-1301005 - KM:: Generic Approach for any BL migration(Sagem to Screeneo))
*****************************************************************************************/

public class B2C_Knowledge_GrantGroup_Update_XC {
    //Invicable method, which is being called from Process builder, as soon as article record updates/creates
    @InvocableMethod(label='B2C_Knowledge_GrantGroup_Update_XC' description='Method to update Data Category Grant Group with custom column Grant Group')
    public static void updateGrantGroup(List<Id> kMA)
    {
        // US-1301005 - B2C_KM_BLMigrationGeneric class used to migration of Grant Group, to stop Proces builder code written below line.	
        if(B2C_KM_BLMigrationGeneric.isBLMigration){	
            return;	
        }
        //caling future method to insert/delete date category records
        updateGrantGroupList(kMA);
    }
    //future class to insert/delete data category records
    @future
    public static void updateGrantGroupList(List<Id> kMA)
    {
        User userprof = [Select Id,Country,profile.name,Name from User where Id=:Userinfo.getUserId()];
        system.debug('kMA***'+kMA);
        List<Knowledge_Article__DataCategorySelection> kADCSLst = new List<Knowledge_Article__DataCategorySelection>();
        
        //logic to prepare create data category list for ACG Content Specialist                     
        for(Knowledge_Article__kav kak: [SELECT ID,Grant_Group__c FROM Knowledge_Article__kav 
                                         WHERE Id IN: kMA])
        {
            if(kak.Grant_Group__c != null && !(kak.Grant_Group__c).equalsIgnoreCase('Philips')
               && userprof.profile.Name != 'BL Content Specialist')
            {
                Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
                kADCS.ParentId = kak.Id;
                kADCS.DataCategoryGroupName = 'Grant_Group';
                //converting label into api name 
                String grantGroup = kak.Grant_Group__c.replace(' ','_');
                kADCS.DataCategoryName = grantGroup;
                
                kADCSLst.add(kADCS);
            }
        }
        
        // For BL Profile users
        String currentUserRoleName;
        Id currentUserRoleId = UserInfo.getUserRoleId();
        if (currentUserRoleId != null) {
            // Single SOQL outside loop
            UserRole ur = [
                SELECT DeveloperName
                FROM UserRole
                WHERE Id = :currentUserRoleId
                LIMIT 1
            ];
            currentUserRoleName = ur.DeveloperName;
        }
        
        // 2) Prepare exclusions (case-insensitive)
        Set<String> excludedGrantGroupsLc = new Set<String>{ 'philips', 'philips acg' };
            
            // 3) Query all target Knowledge Articles in one go, then loop
            for (Knowledge_Article__kav kak : [
                SELECT Id, Grant_Group__c
                FROM Knowledge_Article__kav
                WHERE Id IN :kMA
            ]) {
                String grantGroup = kak.Grant_Group__c;
                
                if (grantGroup == null) continue;
                
                // Normalize (trim + case-insensitive check for exclusions)
                String grantGroupTrimmed = grantGroup.trim();
                if (excludedGrantGroupsLc.contains(grantGroupTrimmed.toLowerCase())) {
                    continue;
                }
                
                // Convert label to API-like value (your original logic)
                String grantGroupApi = grantGroupTrimmed.replace(' ', '_');
                
                // Check current user's role against the grant group
                if (currentUserRoleName != null && currentUserRoleName == grantGroupApi) {
                    Knowledge_Article__DataCategorySelection kADCS = new Knowledge_Article__DataCategorySelection();
                    kADCS.ParentId = kak.Id;
                    kADCS.DataCategoryGroupName = 'Grant_Group';
                    kADCS.DataCategoryName = grantGroupApi;
                    
                    kADCSLst.add(kADCS);
                }
            }
        //for PH profiles
        for(Knowledge_Article__kav kak1: [SELECT ID,Grant_Group__c FROM Knowledge_Article__kav 
                                          WHERE Id IN: kMA ])
        {
            if(kak1.Grant_Group__c != null && (kak1.Grant_Group__c).equalsIgnoreCase('Philips'))
            {
                Knowledge_Article__DataCategorySelection kADCS1 = new Knowledge_Article__DataCategorySelection();
                kADCS1.ParentId = kak1.Id;
                kADCS1.DataCategoryGroupName = 'Grant_Group';
                kADCS1.DataCategoryName = 'Philips_PH';
                
                kADCSLst.add(kADCS1);
            }
        }
        
        
        
        List<Knowledge_Article__DataCategorySelection> delRecords = new List<Knowledge_Article__DataCategorySelection>();
        //logic to prepare delete records
        for(Knowledge_Article__DataCategorySelection dks: [SELECT id,DataCategoryGroupName FROM Knowledge_Article__DataCategorySelection 
                                                           WHERE ParentId in: kMA])
        {
            //checking for the data category group. 
            if(dks.DataCategoryGroupName == 'Grant_Group')
            {
                delRecords.add(dks);
            }
        }
        //system.debug('dks**'+delRecords);
        //logic to insert/delete records based on size
        try
        {
            if(delRecords.size()>0)
            {
                database.DeleteResult[] rrr = database.delete(delRecords);
            }        
            
            if(kADCSLst.size()>0)
            {
                database.SaveResult[] res = database.insert(kADCSLst);
            }
        }
        catch(exception e)
        {
            system.debug('error'+e);
        }
    }
}