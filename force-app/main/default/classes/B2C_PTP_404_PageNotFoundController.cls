public class B2C_PTP_404_PageNotFoundController 
{    
    public String url_error;
    public B2C_PTP_404_PageNotFoundController()
    {        
        B2C_PTP_Community_URL__c cs=B2C_PTP_Community_URL__c.getInstance();
        url_error=  cs.B2C_PTP_Community_URL_Address__c;
    }   
    public pagereference redirect_error()
    {
        PageReference pr=new PageReference(url_error+'Error');
        pr.setRedirect(true);
        return pr;        
    }
}