/********************************************
@Project: Oral Health care
@Description: This class is getting called from vf page BP_Account_Maps_ListView
			  and this is used to call maps of account list view.
*********************************************************************/
public with sharing class BP_Map_ListView {
    
    private list<Account> Selected_Accounts;
    Public string Account_IDs;
    public Boolean OHC_Profile {get;set;} 
    
    public BP_Map_ListView(ApexPages.StandardSetController c)
    {
        
        Selected_Accounts = c.getSelected();
        Account_IDs = '';
        OHC_Profile = true;
        
        for(Account acc : Selected_Accounts )
        {
            Account_IDs += acc.Id + ',';    
            
        }
        Account_IDs = Account_IDs.removeEnd(',');  
        
    }
    
    /********************************************************************************
    Below method will throw a error message for profile other than bp admin, bp manager and
    bp sales agent that "You are not authorized to access this functionality…" 
    ***************************************************************************************/ 
    Public PageReference redirect_to_Maps()
    {
        
        Id profileID = userinfo.getProfileId();
        String profileName = [Select Id,Name from Profile where Id=:profileID].Name;
        String bp_Profiles = System.Label.BP_Maps_ListView_Button_Profiles;
        List<string> bp_Profile_List = bp_Profiles.split(',');
        Set<string> bp_Profile_Set = new Set<string>();
        bp_Profile_Set.addAll(bp_Profile_List);
        
        if(!BP_Profile_Set.contains(profileName))
        {
            
            OHC_Profile = false; 
        }
        
        if(!OHC_Profile) {
            
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR,System.Label.BP_Maps_ListView_Error));
            return null;	
        }
        
        String url = System.Label.BP_Maps_Base_Object + Account_IDs;
        
        PageReference maps = New PageReference (url);
        maps.setRedirect(true);
        return maps;
        
    }
}