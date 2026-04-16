@isTest
public class B2B2C_ByPassClassTestClass{
    
@isTest
static void test1()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2); 
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}
}

@isTest
static void test2()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
 B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
    B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2); 
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}
}

@isTest
static void test3()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2);  
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}

}

@isTest
static void test4()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
        B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2);  
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}
}

@isTest
static void test5()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2);  
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}
}

@isTest
static void test6()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2);  
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}
}
@isTest
static void test7()
{
    UserRole urole =B2C_UtilityClass.getUserRole();
    User u =B2C_UtilityClass.getUserRecordSystemAdmin(urole);
    insert u;
    
    Id pid=[SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
    B2C_PTP_ByPassSetting__c bw = new B2C_PTP_ByPassSetting__c(SetupOwnerId=u.id,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    B2C_PTP_ByPassSetting__c bw1 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=pid,Trigger_Bypass__c=false,
            Workflow_ByPass__c=false,
            Validation_Bypass__c=false,
            Specific_Line_ByPass__c=false);
            
    B2C_PTP_ByPassSetting__c bw2 = new B2C_PTP_ByPassSetting__c(SetupOwnerId=Userinfo.getOrganizationId(),Trigger_Bypass__c=true,
            Workflow_ByPass__c=true,
            Validation_Bypass__c=true,
            Specific_Line_ByPass__c=true);
            
    List<B2C_PTP_ByPassSetting__c> bpassList = new List<B2C_PTP_ByPassSetting__c>();
        bpassList.add(bw);
        bpassList.add(bw1); 
        bpassList.add(bw2);  
    insert bpassList;
System.runAs(u) {
B2B2C_ByPassClass b= new B2B2C_ByPassClass();
 B2C_PTP_ByPassSetting__c bp=b.checkBypass();

}
}
}