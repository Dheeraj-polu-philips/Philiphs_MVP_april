/**
@Classname :       B2C_KM_AEMArticlePublicationResp_Test
@Description :     This class is Test class for B2C_KM_AEMArticlePublicationResp.
@Author:           Sujit Nirkhe
@Modified : 22/01/2020 - Created
**/
@IsTest
public class B2C_KM_AEMArticlePublicationResp_Test {
    
    static testMethod void testParsePositive() {
        String json = '{\"data\":{\"articles\":[{\"articleId\":\"XC000014495\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-19T02:06:49.253+01:00\"},{\"articleId\":\"XC000002909\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:47:19.510+01:00\"},{\"articleId\":\"XC000004116\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-19T02:06:49.259+01:00\"},{\"articleId\":\"XC000001235\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T02:03:08.379+01:00\"},{\"articleId\":\"XC000001245\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:59:31.987+01:00\"},{\"articleId\":\"XC000013131\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-19T01:42:48.030+01:00\"},{\"articleId\":\"XC000012196\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:47:19.515+01:00\"},{\"articleId\":\"XC000004047\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T17:58:11.164+01:00\"},{\"articleId\":\"XC000004049\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T17:42:35.456+01:00\"},{\"articleId\":\"XC000004050\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T17:46:59.603+01:00\"},{\"articleId\":\"XC000002102\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:44:31.911+01:00\"},{\"articleId\":\"XC000004033\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T17:46:59.608+01:00\"},{\"articleId\":\"XC000004031\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T17:48:09.489+01:00\"},{\"articleId\":\"XC000013146\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:44:31.916+01:00\"},{\"articleId\":\"XC000017306\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:44:31.899+01:00\"},{\"articleId\":\"XC000017671\",\"status\":\"APPROVED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-19T02:02:58.489+01:00\"},{\"articleId\":\"XC000018782\",\"status\":\"DELETED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:59:31.993+01:00\"},{\"articleId\":\"XC000018783\",\"status\":\"DELETED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T02:03:08.384+01:00\"},{\"articleId\":\"XC000018763\",\"status\":\"DELETED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:44:31.905+01:00\"},{\"articleId\":\"XC000018760\",\"status\":\"DELETED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:59:31.998+01:00\"},{\"articleId\":\"XC000018764\",\"status\":\"DELETED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T01:59:32.003+01:00\"},{\"articleId\":\"XC000005412\",\"status\":\"DELETED\",\"locale\":\"en_US\",\"publishedDate\":\"2019-12-18T02:03:08.389+01:00\"}]},\"success\":true}';
        B2C_KM_AEMArticlePublicationResp obj = B2C_KM_AEMArticlePublicationResp.parse(json);
        System.assert(obj != null);
    }
    static testMethod void testParseFail() {
        String json = '{\"data\":{\"articles\":[]},\"success\":false,\"failureReason\":\"No Published Articles.\"}';
        B2C_KM_AEMArticlePublicationResp obj = B2C_KM_AEMArticlePublicationResp.parse(json);
        System.assert(obj != null);
    }
}