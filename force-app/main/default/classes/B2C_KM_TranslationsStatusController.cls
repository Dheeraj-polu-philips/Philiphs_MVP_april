/*
* author:		Piyush Sharma
* class:		B2C_KM_TranslationsStatusController
* created on:	25 July 2022
* description:	We are checking the translation status of latest SDL project for an article on detail page.
*/
public class B2C_KM_TranslationsStatusController {
    @AuraEnabled
    public static List<List<String>> getTranslationStatus(String recId) {
        List<List<String>> thByLanguageString = new List<List<String>>();
        Set<Id> translationKavIds = new Set<Id>();
        Set<String> setLocales = new Set<String>();
        Map<string, String> mapOfLang = new Map<String, String>();
        
        List<Knowledge_Article__kav> Kav = [SELECT Id, KnowledgeArticleId, PublishStatus
                                            FROM Knowledge_Article__kav
                                            WHERE Id = :recId
                                            LIMIT 1
                                           ];
        if(Kav != null && (Kav[0].PublishStatus == 'Archived' || Kav[0].PublishStatus == 'Draft' )) {
            return null;
        }
        
        List<Knowledge_Article__kav> listKav = [SELECT Id, KnowledgeArticleId, IsMasterLanguage
                                                FROM Knowledge_Article__kav
                                                WHERE KnowledgeArticleId =: kav[0].KnowledgeArticleId
                                               ];
        if(!listKav.isEmpty()) {
            for(Knowledge_Article__kav kv: listKav) {
                if(kv.IsMasterLanguage == false) {
                    translationKavIds.add(kv.Id);
                }
            }
        }
        if(translationKavIds.isEmpty()) {
            return null;
        }
        List<SDL_TMS__Translation_History__c> STTH = [SELECT SDL_TMS__Project__c
                                                      FROM SDL_TMS__Translation_History__c
                                                      WHERE SDL_TMS__Record_Id__c = :translationKavIds
                                                      Order By CreatedDate DESC
                                                      LIMIT 1
                                                     ];
        if(STTH.isEmpty()) { 
            return null;
        }
        
        List<SDL_TMS__Translation_History__c> listSTTH = [SELECT SDL_TMS__Target_Language__c,
                                                          SDL_TMS__Status__c, SDL_TMS__ArticleName__c,
                                                          SDL_TMS__Project__r.SDL_TMS__Downloaded__c, SDL_TMS__Project__r.SDL_TMS__Status__c
                                                          FROM SDL_TMS__Translation_History__c 
                                                          Where SDL_TMS__Project__c = :STTH[0].SDL_TMS__Project__c];
        if(listSTTH.isEmpty()) {
            return null;
        }
        
        if(!listSTTH.isEmpty() && ((listSTTH[0].SDL_TMS__Project__r.SDL_TMS__Downloaded__c) || (listSTTH[0].SDL_TMS__Project__r.SDL_TMS__Status__c == 'Completed')) ) {
            return null;
        }
        
        for(SDL_TMS__Translation_History__c sth : listSTTH) {
            if(sth.SDL_TMS__Target_Language__c.length() == 2) {
                setLocales.add(sth.SDL_TMS__Target_Language__c);
            } else {
                String lang = sth.SDL_TMS__Target_Language__c;
                List<String> langParts = lang.split('-');
                setLocales.add(langParts[0].toLowercase());
            }
            
        }
        List<Locale__c> listLocale = [SELECT Id, Name, Language__c, Language_Name__c, Translated_Language__c
                                      FROM Locale__c Limit 100 ];
        
        for(Locale__c lc : listLocale) {
            mapOfLang.put(lc.Language__c, lc.Language_Name__c);
        }
        mapOfLang.put('zh-cn','Chinese-Traditional');
        mapOfLang.put('zh-hk','Chinese');
        mapOfLang.put('zh-tw','Chinese-Simplified');
        mapOfLang.put('pt-br','Portuguese-Brazil');
        mapOfLang.put('he','Hebrew');
        for(SDL_TMS__Translation_History__c th : listSTTH) {
            if(th.SDL_TMS__Target_Language__c.length() == 2) {
                List<String> listTh = new List<string>();
                listTh.add(mapOfLang.get(th.SDL_TMS__Target_Language__c.toLowercase()));
                listTh.add(th.SDL_TMS__Status__c);
                thByLanguageString.add(listTh);
            }  else {
                String lang = th.SDL_TMS__Target_Language__c;
                List<String> langParts = lang.split('-');
                List<String> listTh = new List<string>();
                listTh.add(mapOfLang.get(langParts[0].toLowercase()));
                listTh.add(th.SDL_TMS__Status__c);
                thByLanguageString.add(listTh);
            }
        }
        return thByLanguageString;
    }
}