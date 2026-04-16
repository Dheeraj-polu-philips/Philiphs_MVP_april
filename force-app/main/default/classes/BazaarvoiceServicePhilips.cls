public class BazaarvoiceServicePhilips {
    public BV2__Bazaarvoice_Setting__c setting {get; set;}  
    public BazaarvoiceServicePhilips(BV2__Bazaarvoice_Setting__c bs)
    {
        setting=bs;
    }
    
    public Integer getAllContentByFilter(BazaarvoiceTypesPhilips.Filters filter) {
       return getResource('reviews', constructEndpointFromFilter('reviews', filter));       
    }
    
    private Integer getResource(String resource, String endpoint) 
    {
        HttpResponse response = invokeBazaarvoice(endpoint);
        if(response!=null && response.getStatusCode()==200 && response.getBody()!=null) 
        {
            String responseStr = response.getBody();  
            return processGetReviews(responseStr, endpoint);
        }
        return 0;
    }
    
    public Integer processGetReviews(String responseStr, String endpoint)
    {
        Map<String, Object> fullJson = (Map<String, Object>)JSON.deserializeUntyped(responseStr);
        List<Object> reviewsJson = (List<Object>)fullJson.get('Results');
        Map<String, BV2__Interaction__c> reviewsMap = new Map<String, BV2__Interaction__c>();
        if (reviewsJson != null)
        {
            for (Object review : reviewsJson)
            {
                BV2__Interaction__c parsedReview = parseReview((Map<String, Object>)review); 
                reviewsMap.put(parsedReview.Name, parsedReview);
            }
        }
        List<BV2__Interaction__c> toBeUpdated = new List<BV2__Interaction__c>();
        List<BV2__Interaction__c> ins = [select Name, BV2__Moderation_Status__c from BV2__Interaction__c where Name =:reviewsMap.keySet()];
        for(BV2__Interaction__c bv : ins)
        {
            if(bv.BV2__Moderation_Status__c != reviewsMap.get(bv.Name).BV2__Moderation_Status__c)  
            {
                bv.BV2__Moderation_Status__c = reviewsMap.get(bv.Name).BV2__Moderation_Status__c;
                toBeUpdated.add(bv);
            }
        }
        update toBeUpdated;
        return reviewsMap.values().size(); 
    }
    
    public BV2__Interaction__c parseReview(Map<String, Object> review) 
    {
        BV2__Interaction__c newReview = new BV2__Interaction__c();        
        newReview = parseInteraction(newReview, review);        
        return newReview;
    }
    
    public BV2__Interaction__c parseInteraction(BV2__Interaction__c interaction, Map<String, Object> interactionFields) {
        if (Schema.sObjectType.BV2__Interaction__c.fields.BV2__Bazaarvoice_Setting__c.isCreateable() && Schema.sObjectType.BV2__Interaction__c.fields.BV2__Bazaarvoice_Setting__c.isUpdateable())            
        { 
            interaction.BV2__Bazaarvoice_Setting__c = setting.Id;
        }
        if (Schema.sObjectType.BV2__Interaction__c.fields.Name.isCreateable() && Schema.sObjectType.BV2__Interaction__c.fields.Name.isUpdateable())            
        {
            interaction.Name = (String)interactionFields.get('Id');
        }
        if (Schema.sObjectType.BV2__Interaction__c.fields.BV2__Moderation_Status__c.isCreateable() && Schema.sObjectType.BV2__Interaction__c.fields.BV2__Moderation_Status__c.isUpdateable())            
        {
            interaction.BV2__Moderation_Status__c = (String)interactionFields.get('ModerationStatus');
        }
        return interaction;
    }
    
    public virtual HttpResponse invokeBazaarvoice(String endpoint) 
    {
        HttpRequest  req = new HttpRequest();   
        HttpResponse response = null;
        req.setHeader('Accept','application/json');
        req.setHeader('Content-Type','application/x-www-form-urlencoded');         
        req.setHeader('Content-Length','0');            
        req.setEndpoint(endpoint);                
        if (endpoint.contains('submit')) req.setMethod('POST');
        else req.setMethod('GET');                
        req.setTimeout(60000); // timeout in milliseconds
        response = new http().send(req);
        return response;
    }
    
    private String constructEndpointFromFilter(String resource, BazaarvoiceTypesPhilips.Filters filter)
    {
        String ep = setting.BV2__Hostname__c;
        ep += '/data/' + resource + '.json?apiversion=5.5&';
        ep += 'passkey=' + setting.BV2__PassKey__c + '&';
        if (filter.ids != null && filter.ids.size() > 0)
        {
            String idStr = '';
            for(String objId : filter.ids)
            {
                idStr += objId + ',';
            }
            idStr = idStr.substring(0,idStr.length()-1);
            ep += 'Filter=Id:' + idStr + '&';
        }
        if (filter.pageSize != null) 
            ep += 'Limit=' + filter.pageSize + '&'; 
        if (filter.offset != null) 
            ep += 'Offset=' + filter.offset + '&';
        else if (filter.pageNumber != null && filter.pageSize != null)
        {            
            ep += 'Offset=' + (filter.pageSize * filter.pageNumber) + '&';
        }
   
        if (filter.startTimeSec != null)
        {                                          
            ep += 'Filter=LastModificationTime:gte:' + (filter.startTimeSec/1000) + '&';
            system.debug('filter.startTime : '+filter.startTimeSec);
        }
        if (filter.endTimeSec != null)
            ep += 'Filter=LastModificationTime:lte:' + (filter.endTimeSec/ 1000) + '&';        
 
        if (resource.equals('reviews')) 
        {
            ep += 'Include=Products,Categories,Authors&';        
            if (setting != null)
            { 
                system.debug('***** Rating Value: '+setting.BV2__Rating__c);
                if(setting.BV2__Rating__c!='All Contents')
                {
                     String RatingValue = setting.BV2__Rating__c.substring(0,1);
                     system.debug('***** Rating Value after parsing: '+RatingValue);
                     ep += 'Filter=Rating:lte:'+ RatingValue +'&'; 
                }
                else
                {
                    ep += 'Filter=Rating:lte:'+5+'&';
                }                
             }
        }
       
        if (setting != null && resource.equals('reviews'))
        {
            system.debug('********Moderation status filter application');
            ep += 'Filter=ModerationStatus:APPROVED,REJECTED,SUBMITTED,REMOVEDBYCLIENT&';
            system.debug('<MO>'+setting.BV2__Moderation_Status__c);
            system.debug('***** Moderation Status Value:' + setting.BV2__Moderation_Status__c);
            
            String localeCodesSel = '';
            String [] localeCodesLst;
            system.debug('setting.Locale_Filter_Data_Import__c ---'+setting.BV2__Locale_Filter_Data_Import__c);
            if(setting.BV2__Locale_Filter_Data_Import__c != null)
            {
                localeCodesSel = setting.BV2__Locale_Filter_Data_Import__c.replaceAll('\\(.*?\\)','');               
                system.debug('localeCodesSel---'+localeCodesSel);                
                localeCodesLst = localeCodesSel.split(';');
                Integer total_local_codes_selected = localeCodesLst.size();
                Integer cnt = 0;
                String codesStr = '';
                if(localeCodesLst.size() > 0)
                {
                    ep += 'Filter=ContentLocale:'; 
                    for(String s : localeCodesLst)
                    {
                        if(cnt < total_local_codes_selected)
                        {
                            s = s.trim();
                            codesStr += s + ',';    
                            cnt++;
                        }
                    }
                    codesStr = codesStr.removeEnd(',');
                    ep += codesStr+'&';
                }                
            } 
         }
         ep+='attributes=ModeratorCodes&';
         ep += 'sort=LastModificationTime:desc&';
         system.debug('ep----> '+ep);
         return ep;
    }
}