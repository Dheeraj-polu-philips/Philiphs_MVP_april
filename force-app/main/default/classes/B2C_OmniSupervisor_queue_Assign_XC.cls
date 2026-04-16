public class B2C_OmniSupervisor_queue_Assign_XC {
    // creating dummy apex property
    public Account acc {get;set;}
    
    // creating dummy method
    public String getAccount() {
        return null;
    }
    
    public B2C_OmniSupervisor_queue_Assign_XC()
    {
        // instantiate your dummy object
        acc = new Account();
    }
    
    public pagereference searchdata()
    {
        
        //you can fetch dummy lookup field vale here and process accordingly.
        System.debug('@@@@@@@@@@@'+acc.ownerid);
        return null;
    }
}