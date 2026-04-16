/**
@Classname :       B2C_SaveAssetController 
@Description :     This class is written create Asset through a Visualforce Page. The standard functionality of creating Assets is overridden by custom functionality.
@Author:           Mousumi Parvin
@Last Modified:    06/05/2014
**/
public with sharing class B2C_SaveAssetController {
    public Asset asset {get;set;}
    
    public list<Product2> productLst=new list<Product2>();
    
    public B2C_SaveAssetController(ApexPages.StandardController controller){
        asset=new Asset();  
        asset.Product2Id = ApexPages.currentPage().getParameters().get('prd_id'); 
        asset.AccountId=  ApexPages.currentPage().getParameters().get('acc_id');
    }
    
    
    // Method Name : B2C_Save_Asset_Method
    // Description : Insert Asset with asset name- product name and created time.
    public PageReference B2C_Save_Asset_Method(){
        try{ 
            productLst= B2C_Product2DAO.getproductmodelnoLst(asset.Product2Id);
            if(!productLst.isEmpty()){
                for(Product2 prod: productLst){
                    asset.Name = prod.Name+' ['+system.now().format()+']';
                }
            }
            insert asset;
        }
        catch(Exception ex){
            system.debug('Exception Occurred ' + ex);
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.Error, ex.getMessage()));
            return null;
        }      
        PageReference pr=new PageReference('/'+asset.Id);
        pr.setRedirect(true);
        return pr; 
    }    
    

}