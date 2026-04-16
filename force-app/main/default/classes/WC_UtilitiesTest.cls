/*
* Description   -  Test Class for WC_Utilities    Date
* ---------------------------------------------------------------------------
* @author           Sameer Rath				    01-08-2024
* @version          1.0						
* @Created By       Sanjay Jangid
* Modified By       Sanjay Jangid				01-08-2024
* ---------------------------------------------------------------------------
* 
*/

@isTest
public class WC_UtilitiesTest {
    public static final string incorrectProdNo ='Incorrent production number'; 
    @isTest static void getProductDateTest(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='20230623';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.getProductKey(serialNumber);
            Test.StopTest();
        }
    }
    @isTest static void getProductDateTest2(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='XXXXXXX';
            System.assertEquals(serialNumber!=null, true);
            try {
                WC_Utilities.getProductKey(serialNumber);
            } catch (IllegalArgumentException e) {
                system.assert(e.getMessage().contains(incorrectProdNo));
            }
            
            Test.StopTest();
        }
    }
    @isTest static void test_method_one(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='20230623';
            String evaluationKey='YYYYMMDD';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_two(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2023-06-23';
            String evaluationKey='YYYY-MM-DD';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_three(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='23-06-23';
            String evaluationKey='YY-MM-DD';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_four(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='23062234';
            String evaluationKey='YYWWXXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_five(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='3232234';
            String evaluationKey='YWWXXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_six(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='3052234';
            String evaluationKey='YMMXXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }    
    }
    @isTest static void test_method_seven(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2305223';
            String evaluationKey='YYMMXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_eight(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='23mar223';
            String evaluationKey='YYMMMXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_9(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='12311223';
            String evaluationKey='YYYMMXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_10(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='202311223';
            String evaluationKey='YYYYMMXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_11(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='202311223';
            String evaluationKey='YYYYWWXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_12(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='22311223';
            String evaluationKey='YYYWWXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_13(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2310223';
            String evaluationKey='YYWWXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_14(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2022223';
            String evaluationKey='YYYYXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_15(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='021223';
            String evaluationKey='YYYXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_16(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='21223';
            String evaluationKey='YYXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_17(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2223';
            String evaluationKey='YXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_19(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='21223SDF';
            String evaluationKey='YMMDDXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_20(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='210223SDF';
            String evaluationKey='YYMMDDXXX';
            System.assertEquals(serialNumber!=null, true);
            WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            Test.StopTest();
        }
    }
    @isTest static void test_method_21(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Date aserrtDate = date.newInstance(2021, 02, 23);
            Test.StartTest();
            String serialNumber='1210223SDF';
            String evaluationKey='YYYMMDDXXX';
            System.assertEquals(serialNumber!=null, true);
            date resultDate=WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            System.assertEquals(resultDate, aserrtDate);
            Test.StopTest();
        }
    }
    @isTest static void test_method_22(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2354223';
            String evaluationKey='YYWWXXX';
            System.assertEquals(serialNumber!=null, true);
            try {
                WC_Utilities.checkStartAndEndIndex(serialNumber,evaluationKey);
            } catch (IllegalArgumentException e) {
                system.assert(e.getMessage().contains(incorrectProdNo));
            }
            Test.StopTest();
        }
    }
    
    @isTest static void test_method_23(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='23542';
            System.assertEquals(serialNumber!=null, true);
            try {
                WC_Utilities.deafultPurchaseDate(serialNumber);
            } catch (IllegalArgumentException e) {
                system.assert(e.getMessage().contains(incorrectProdNo));
            }
            Test.StopTest();
        }
    }
    @isTest static void test_method_24(){
        user testuser=[Select Id, Name from user where Id=:UserInfo.getUserID()];
        System.runAs(testuser){
            Test.StartTest();
            String serialNumber='2354';
            System.assertEquals(serialNumber!=null, true);
            try {
                WC_Utilities.deafultPurchaseDate(serialNumber);
            } catch (IllegalArgumentException e) {
                system.assert(e.getMessage().contains(incorrectProdNo));
            }
            Test.StopTest();
        }
    }
}