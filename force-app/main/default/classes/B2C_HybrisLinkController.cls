public class B2C_HybrisLinkController {
    ApexPages.StandardSetController mycon; 
    public B2C_HybrisLinkController(ApexPages.StandardSetController controller) {
        mycon = controller;
    }
    public PageReference appNameMethod() {
        //String cmpUrl = 'https://dev.admin.shop.philips.com/samlsinglesignon/saml/backoffice/';  
        //'https://www.admin.shop.philips.com/backoffice/login.zul';
        String cmpUrl = System.Label.B2C_HybrisLinkUrl; 
        PageReference pageRef1 = new PageReference(cmpUrl);
        return pageRef1;
    }
}