/*
Developer Name: Nishant Wavhal
Class Name:B2B2C_ByPassClass
Description: Class Used for ByPassing Triggers,Validation,Workflow,Specific Line during Bulk Data Update using Hierarchy Custom Setting
*/

public class B2B2C_ByPassClass{


public B2C_PTP_ByPassSetting__c checkBypass()
{
B2C_PTP_ByPassSetting__c b1 = B2C_PTP_ByPassSetting__c.getValues(UserInfo.getProfileId());
B2C_PTP_ByPassSetting__c b2 = B2C_PTP_ByPassSetting__c.getValues(UserInfo.getUserId());
B2C_PTP_ByPassSetting__c b3 = B2C_PTP_ByPassSetting__c.getOrgDefaults();

B2C_PTP_ByPassSetting__c b4 = new B2C_PTP_ByPassSetting__c(Trigger_Bypass__c=false,Workflow_ByPass__c=false,Validation_Bypass__c=false,Specific_Line_ByPass__c=false);

if(b1!=null)
{
 System.Debug('|------Inside User Profile------|');
 System.Debug('Profile Setting '+b1);

    if(!b4.Trigger_Bypass__c && b1.Trigger_Bypass__c)
        b4.Trigger_Bypass__c=true;
     if(!b4.Workflow_ByPass__c&& b1.Workflow_ByPass__c)
        b4.Workflow_ByPass__c=true;
     if(!b4.Validation_Bypass__c && b1.Validation_Bypass__c)
        b4.Validation_Bypass__c=true;
     if(!b4.Specific_Line_ByPass__c && b1.Specific_Line_ByPass__c)
        b4.Specific_Line_ByPass__c=true;  
}

if(b2!=null)
{
System.Debug('|------Inside User Info------|');
System.Debug('User Setting '+b2);

    if(!b4.Trigger_Bypass__c && b2.Trigger_Bypass__c)
        b4.Trigger_Bypass__c=true;
     if(!b4.Workflow_ByPass__c && b2.Workflow_ByPass__c)
        b4.Workflow_ByPass__c=true;
     if(!b4.Validation_Bypass__c && b2.Validation_Bypass__c)
        b4.Validation_Bypass__c=true;
     if(!b4.Specific_Line_ByPass__c && b2.Specific_Line_ByPass__c)
        b4.Specific_Line_ByPass__c=true;
    
}

if(b3!=null)
{
    System.Debug('|------Inside Org Info------|');
     System.Debug('Org Setting '+b3);

    if(!b4.Trigger_Bypass__c && b3.Trigger_Bypass__c)
        b4.Trigger_Bypass__c=true;
     if(!b4.Workflow_ByPass__c && b3.Workflow_ByPass__c)
        b4.Workflow_ByPass__c=true;
     if(!b4.Validation_Bypass__c && b3.Validation_Bypass__c)
        b4.Validation_Bypass__c=true;
     if(!b4.Specific_Line_ByPass__c && b3.Specific_Line_ByPass__c)
        b4.Specific_Line_ByPass__c=true;
    
}
System.Debug(b4);
return b4;
}
}