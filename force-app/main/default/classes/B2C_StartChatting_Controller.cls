/**@last modified Shanvi  (US4045098) ATHR Apex issues*/

public without sharing class B2C_StartChatting_Controller{

public string chatId {get;set;}
public string country {get;set;}
public string buttonimg {get;set;}
public string DeploymentCode {get;set;}
public string OrgID {get;set;}
public B2C_StartChatting_Controller()
{
    buttonimg = 'liveagent_button_online_';
    country = ApexPages.currentPage().getParameters().get('country');
    System.debug('*****'+country);
      Map<String,B2C_ChatButtonToCountryCode__c> countryCodes = B2C_ChatButtonToCountryCode__c.getAll();
    
    LiveChatButton button = [SELECT Id FROM LiveChatButton WHERE DeveloperName =: countryCodes.get(country).ChatButtonName__c];
    //LiveChatButton button = [SELECT Id FROM LiveChatButton WHERE DeveloperName = 'Care_UnitedKingdom_General'];
    chatId =  String.valueOf(button.Id).substring(0, 15);
    buttonimg = buttonimg + chatId;
    System.debug('&&&&&&&&&&'+chatId);
    
    OrgID = String.valueOf(UserInfo.getOrganizationId()).substring(0, 15);

    
    LiveChatDeployment Dep = [SELECT Id FROM LiveChatDeployment where developerName = 'Philips_Customer_Care'];
    DeploymentCode =  String.valueOf(Dep.Id).substring(0, 15);
    
    
}

}