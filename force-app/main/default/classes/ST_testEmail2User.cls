@istest 
public class  ST_testEmail2User{
public static testMethod void testschedule(){
    String cronExpr = '0 0 0 15 3 ? *';
    Test.startTest();
    ST_Email2UserSC usr = new ST_Email2UserSC();
    String jobId = System.schedule('myJobTestJobName', cronExpr, usr);
    usr.execute(null);
    Test.stopTest();
}
}