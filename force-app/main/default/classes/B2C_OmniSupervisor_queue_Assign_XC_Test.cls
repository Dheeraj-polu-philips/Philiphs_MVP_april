@isTest
public class B2C_OmniSupervisor_queue_Assign_XC_Test
{
    @testsetup
     static void testOmniSupervisor()
    {
        Account accObj = B2C_TestDatafactoryClass.createAccount(true);
        Account accObj1 =[Select id,Name from Account where Id=:accObj.id];
        }
        
     @isTest
     static void testOmniSupervisor1()
     {
        B2C_OmniSupervisor_queue_Assign_XC  omniController = new B2C_OmniSupervisor_queue_Assign_XC();
        Test.startTest();
        
        omniController.getAccount();
        omniController.searchdata();
        Test.stopTest();
        }
    }