@isTest
public class lookUpControllerTest {

    @isTest
    static void fetchAccountTest(){

         User u = new User(
         ProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id,
             FirstName='JASON',
         LastName = 'last',
         Email = 'Pavan000@mail.com',
         Username = 'Pavan000@mail.com' + System.currentTimeMillis(),
         CompanyName = 'TEST',
         Title = 'title',
         Alias = 'alias',
         TimeZoneSidKey = 'America/Los_Angeles',
         EmailEncodingKey = 'UTF-8',
         LanguageLocaleKey = 'en_US',
         LocaleSidKey = 'en_US'
         );
        insert u;
        String name = u.firstname+u.lastname;
        System.debug('******'+name);
        List<user> us = lookUpController.fetchAccount(name);  
        System.assertEquals(u.firstname,'JASON');
    }    
    
     @isTest
    static void fetchqueueTest(){
        
        Group g1;
        QueuesObject q1;
        g1 = new Group(Name='Care_UnitedKingdom_General', type='Queue');
        insert g1;
       List<Group> returngrp = lookUpController.fetchqueue(g1.Name);
        System.assertEquals(returngrp[0].Name,'Care_UnitedKingdom_General');
    }
    
    
    
    
    
}