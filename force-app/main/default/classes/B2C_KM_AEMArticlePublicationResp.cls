/**
@Classname :       B2C_KM_AEMArticlePublicationResp 
@Description :     This class is for handling and initiating body of response from AEM API for publication tracker.
@Author:           Sujit Nirkhe
@Modified : 22/01/2020 - Created
**/
public class B2C_KM_AEMArticlePublicationResp {

    public class Articles {
        public String articleId;
        public String status;
        public String locale;
        public String publishedDate;
        public Data data;
    }

    public Data data;
    public Boolean success;
    public String failureReason;
    public class Data {
        public List<Articles> articles;
    }

    
    public static B2C_KM_AEMArticlePublicationResp parse(String json) {
        return (B2C_KM_AEMArticlePublicationResp) System.JSON.deserialize(json, B2C_KM_AEMArticlePublicationResp.class);
    }
}