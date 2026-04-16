/**
@Classname :       B2C_InboundSocialActivityTest
@Description :     This test class is written to cover B2C_InboundSocialActivity.
@Author:           Neha Garg
@Last Modified:    13/08/2014
**/
@isTest(SeeAllData=false)
public class  B2C_InboundSocialActivityTest{
    static TestMethod void createOpenActivityTest(){
        User userObj = new User();
        userObj = B2C_TestDataUtility.getUser();
        insert userObj ;
         System.runAs(userObj) {
            Case caseObj = new Case();
            caseObj = B2C_TestDataUtility.getCaseDataSocial();
            insert caseObj ;
            List<SocialPost> socialPostList = new List<SocialPost>();
            socialPostList = B2C_TestDataUtility.getSocialPost(caseObj.id);
            insert socialPostList ;
            B2C_InboundSocialActivity.createOpenActivity(socialPostList);
        }
    }
}