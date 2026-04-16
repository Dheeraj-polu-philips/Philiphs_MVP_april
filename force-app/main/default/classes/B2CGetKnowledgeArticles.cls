/**
 * @description REST API service to expose Knowledge Articles for external system sync (ITAAP)
 * @author      Salesforce Development Team
 * @date        2024-11-14
 * @endpoint    /services/apexrest/GetKnowledgeArticles
 * @usage       GET request with query parameters: modifiedAfter, limit, offset, publishedOnly
 * @fieldSet    Knowledge_Article__kav.API_Response_Fields - Configure response fields without code changes
 */
@RestResource(urlMapping='/GetKnowledgeArticles')
global with sharing class B2CGetKnowledgeArticles {
    
    private static final String FIELD_SET_NAME = 'API_Response_Fields';
    private static final String NOTQUERIED =' not queried: ';
    private static final String WARNING='Warning: ';
    private static final Set<String> REQUIRED_FIELDS = new Set<String>{
        'Id', 'ArticleNumber', 'PublishStatus', 'IsLatestVersion', 
        'LastPublishedDate', 'ArchivedDate', 'All_CTN_Information__c'
    };
    
    /**
     * @description HTTP GET method to retrieve Knowledge Articles modified after specified date
     * @return JSON response with articles and pagination metadata
     */
    @HttpGet
    global static void getArticles() {
        RestResponse res = RestContext.response;
        Id logId = null;
        
        try {
            RestRequest req = RestContext.request;
            Map<String, String> params = req.params;
            
            String modifiedAfterStr = params.get('modifiedAfter');
            String sfkbid=params.get('sfkbid');
            Integer limitValue = 1; 
            Integer offsetValue = 0;
            Boolean publishedOnly = true;
            
            if(sfkbid==null){
                limitValue=1000;
            }
            if (params.containsKey('limit') && !String.isBlank(params.get('sfkbid'))) {
                try {
                    limitValue = Integer.valueOf(params.get('limit'));
                    if (limitValue > 1000) {
                        limitValue = 1000;
                    }
                
                } catch (Exception e) {
                     system.debug('Exception->'+e.getMessage());
                }
            }
            
            if (params.containsKey('offset')) {
                try {
                    offsetValue = Integer.valueOf(params.get('offset'));
                } catch (Exception e) {
                    system.debug('Exception->'+e.getMessage());
                }
            }
            
            if (params.containsKey('publishedOnly')) {
                publishedOnly = Boolean.valueOf(params.get('publishedOnly'));
            }
            
            logId = logAPICall(modifiedAfterStr != null ? modifiedAfterStr : 'N/A', limitValue, offsetValue, publishedOnly);
            
            if (String.isBlank(modifiedAfterStr) && String.isBlank(sfkbid)) {
                String errorMsg = 'Missing required parameter: modifiedAfter';
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(new ErrorResponse(errorMsg)));
                updateAPILog(logId, 400, errorMsg, 'Error');
                return;
            }
             Datetime modifiedAfter;
            if(sfkbid!=null){
                modifiedAfterStr = '2026-01-01T00:00:00Z'; 
            }
           
            
            try {
                modifiedAfter = Datetime.valueOfGmt(modifiedAfterStr.replace('T', ' ').replace('Z', ''));
            } catch (Exception e) {
                String errorMsg = 'Invalid date format. Expected ISO 8601: YYYY-MM-DDTHH:MM:SSZ';
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(new ErrorResponse(errorMsg)));
                updateAPILog(logId, 400, errorMsg, 'Error');
                return;
            }
            
            if (params.containsKey('limit')) {
                try {
                    Integer.valueOf(params.get('limit'));
                } catch (Exception e) {
                    String errorMsg = 'Invalid limit parameter. Must be an integer <= 1000';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(new ErrorResponse(errorMsg)));
                    updateAPILog(logId, 400, errorMsg, 'Error');
                    return;
                }
            }
            
            if (params.containsKey('offset')) {
                try {
                    Integer.valueOf(params.get('offset'));
                } catch (Exception e) {
                    String errorMsg = 'Invalid offset parameter. Must be an integer';
                    res.statusCode = 400;
                    res.responseBody = Blob.valueOf(JSON.serialize(new ErrorResponse(errorMsg)));
                    updateAPILog(logId, 400, errorMsg, 'Error');
                    return;
                }
            }
            
            List<Knowledge_Article__kav> articles = queryArticlesWithBatching(modifiedAfter, limitValue, offsetValue, publishedOnly,sfkbid);
            Integer totalRecords = getTotalCount(modifiedAfter);
            List<Map<String, Object>> enrichedArticles = enrichWithProductFamily(articles);
            
            ResponseWrapper response = new ResponseWrapper();
            response.success = true;
            response.totalRecords = totalRecords;
            response.returnedRecords = enrichedArticles.size();
            response.hasMore = (offsetValue + enrichedArticles.size()) < totalRecords;
            response.nextOffset = offsetValue + enrichedArticles.size();
            response.articles = enrichedArticles;

            String responseJson = JSON.serialize(response);
            res.statusCode = 200;
            res.responseBody = Blob.valueOf(responseJson);
            
            updateAPILog(logId, 200, 'Success: ' + enrichedArticles.size() + ' records returned', 'Success');
            
        } catch (Exception e) {
            System.debug('Error in B2CGetKnowledgeArticles: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            
            String errorMsg = 'Internal server error: ' + e.getMessage() + ' | Stack: ' + e.getStackTraceString();
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(new ErrorResponse('Internal server error: ' + e.getMessage())));
            
            updateAPILog(logId, 500, errorMsg, 'Error');
        }
    }
    
    private static String buildFieldList() {
        Set<String> fieldsToQuery = new Set<String>(REQUIRED_FIELDS);
        Schema.FieldSet fieldSet = Schema.SObjectType.Knowledge_Article__kav.fieldSets.getMap().get(FIELD_SET_NAME);
        
        if (fieldSet != null) {
            for (Schema.FieldSetMember field : fieldSet.getFields()) {
                fieldsToQuery.add(field.getFieldPath());
            }
        } else {
            System.debug('Warning: Field Set ' + FIELD_SET_NAME + ' not found. Using only required fields.');
        }
        
        List<String> fieldList = new List<String>(fieldsToQuery);
        fieldList.sort();
        return String.join(fieldList, ', ');
    }
    
    private static List<Knowledge_Article__kav> queryArticlesWithBatching(Datetime modifiedAfter, Integer limitValue, Integer offsetValue, Boolean publishedOnly, String sfkbid) {
        List<Knowledge_Article__kav> allArticles = new List<Knowledge_Article__kav>();
        Integer queryBatchSize = 200;
        Integer remainingRecords = limitValue;
        Integer currentOffset = offsetValue;
        
        while (remainingRecords > 0) {
            Integer currentBatchSize = Math.min(remainingRecords, queryBatchSize);
            List<Knowledge_Article__kav> batchArticles = queryArticles(modifiedAfter, currentBatchSize, currentOffset, publishedOnly, sfkbid);
            
            if (batchArticles.isEmpty()) {
                break;
            }
            
            allArticles.addAll(batchArticles);
            
            if (batchArticles.size() < currentBatchSize) {
                break;
            }
            
            remainingRecords -= batchArticles.size();
            currentOffset += batchArticles.size();
        }
        
        return allArticles;
    }
    
    private static List<Knowledge_Article__kav> queryArticles(Datetime modifiedAfter, Integer limitValue, Integer offsetValue, Boolean publishedOnly, String sfkbid) {
        String fieldList = buildFieldList();
        
        String statusCondition = '(PublishStatus = \'Online\' AND LastPublishedDate >= :modifiedAfter)';
        
        if (modifiedAfter.year() > 2025) {
            statusCondition = '((PublishStatus = \'Online\' AND LastPublishedDate >= :modifiedAfter) ' +
                'OR (PublishStatus = \'Archived\' AND ArchivedDate >= :modifiedAfter))';
        }
        
        String whereClause = 'WHERE IsLatestVersion = true AND IsMasterLanguage = true AND ' + statusCondition;
        if (sfkbid != null) {
            whereClause = 'WHERE Id = :sfkbid';
        }
        String query = 'SELECT ' + fieldList + ' ' +
            'FROM Knowledge_Article__kav ' +
            whereClause +
            ' ORDER BY ArticleNumber ASC ' +
            'LIMIT :limitValue OFFSET :offsetValue';
        
        return Database.query(query);
    }
    
    private static Integer getTotalCount(Datetime modifiedAfter) {
        String statusCondition = '(PublishStatus = \'Online\' AND LastPublishedDate >= :modifiedAfter)';
        
        if (modifiedAfter.year() > 2025) {
            statusCondition = '((PublishStatus = \'Online\' AND LastPublishedDate >= :modifiedAfter) ' +
                'OR (PublishStatus = \'Archived\' AND ArchivedDate >= :modifiedAfter))';
        }
        
        String whereClause = 'WHERE IsLatestVersion = true AND IsMasterLanguage = true AND ' + statusCondition;
        
        String countQuery = 'SELECT COUNT() FROM Knowledge_Article__kav ' + whereClause;
        
        return Database.countQuery(countQuery);
    }
    
    @TestVisible
    private static List<Map<String, Object>> enrichWithProductFamily(List<Knowledge_Article__kav> articles) {
        Set<String> allProductNames = new Set<String>();
        
        for (Knowledge_Article__kav article : articles) {
            if (String.isNotBlank(article.All_CTN_Information__c)) {
                String ctnInfo = article.All_CTN_Information__c;
                List<String> productNames = ctnInfo.split(',');
                for (String productName : productNames) {
                    String cleanName = productName.trim();
                    if (String.isNotBlank(cleanName) && 
                        cleanName.toLowerCase() != 'n/a' && 
                        cleanName.toLowerCase() != 'na') {
                        allProductNames.add(cleanName);
                    }
                }
            }
        }
        
        // Single map: Map<ProductName, Master_Product__c> - much more memory efficient
        Map<String, Master_Product__c> productMap = new Map<String, Master_Product__c>();
        
        if (!allProductNames.isEmpty()) {
            List<Master_Product__c> masterProducts = [
                SELECT Name, 
                       Article_Group_Code__c,
                       Article_Group_Name__c,
                       Business_Group_Code__c,
                       Business_Group_Name__c,
                       Business_Unit_Code__c,
                       Business_Unit_Name__c,
                       Main_Article_Group_Code__c,
                       Main_Article_Group_Name__c,
                       Product_Name__c,
                       Image_URL__c
                FROM Master_Product__c 
                WHERE Name IN :allProductNames
            ];
            
            // Single map lookup - no nested maps
            for (Master_Product__c mp : masterProducts) {
                productMap.put(mp.Name, mp);
            }
        }
        
        Schema.FieldSet fieldSet = Schema.SObjectType.Knowledge_Article__kav.fieldSets.getMap().get(FIELD_SET_NAME);
        List<Map<String, Object>> enrichedArticles = new List<Map<String, Object>>();
        
        for (Knowledge_Article__kav article : articles) {
            // Split CTN info once per article and process all fields in single pass
            Map<String, Object> fieldValues = buildAllProductFieldValues(article.All_CTN_Information__c, productMap);
            
            // Build text field from Main_Body__c and Title/Body pairs (only fields in field set)
            String text = buildTextField(article, fieldSet);
            
            // Extract productFamily from mainArticleGroupCode list (for backward compatibility)
            List<String> mainArticleGroupCodeList = (List<String>)fieldValues.get('mainArticleGroupCode');
            String productFamily = mainArticleGroupCodeList != null && !mainArticleGroupCodeList.isEmpty() 
                ? String.join(mainArticleGroupCodeList, ', ') : null;
            
            Map<String, Object> articleMap = buildArticleMap(article, fieldSet, 
                                                              productFamily, // productFamily (comma-separated string for backward compatibility)
                                                              (List<String>)fieldValues.get('articleGroupCode'),
                                                              (List<String>)fieldValues.get('articleGroupName'),
                                                              (List<String>)fieldValues.get('businessGroupCode'),
                                                              (List<String>)fieldValues.get('businessGroupName'),
                                                              (List<String>)fieldValues.get('businessUnitCode'),
                                                              (List<String>)fieldValues.get('businessUnitName'),
                                                              (List<String>)fieldValues.get('mainArticleGroupCode'),
                                                              (List<String>)fieldValues.get('mainArticleGroupName'),
                                                              (String)fieldValues.get('products'),
                                                              (String)fieldValues.get('url'),
                                                              text,
                                                              (String)fieldValues.get('mergedCategories'));
            enrichedArticles.add(articleMap);
        }
        
        return enrichedArticles;
    }
    
    @TestVisible
    private static String buildProductFamily(String ctnInfo, Map<String, String> productToFamilyMap) {
        return buildProductFieldValue(ctnInfo, productToFamilyMap);
    }
    
    /**
     * @description Strips HTML tags from text using Apex's built-in method
     * @param text Text with potential HTML tags
     * @return Plain text without HTML tags, or null if input is blank
     */
    @TestVisible
    private static String stripHtmlTags(String text) {
        if (String.isBlank(text)) {
            return null;
        }
        return text.stripHtmlTags();
    }
    
    /**
     * @description Builds text field by concatenating Main_Body__c and Title/Body pairs
     * Only processes fields that are present in the field set
     * @param article Knowledge Article record
     * @param fieldSet Field set to validate which fields are available
     * @return Concatenated text with HTML stripped, or null if empty
     */
    @TestVisible
    private static String buildTextField(Knowledge_Article__kav article, Schema.FieldSet fieldSet) {
        List<String> bodyChunks = new List<String>();
        
        // Build Set of available field paths from field set
        Set<String> availableFields = new Set<String>();
        if (fieldSet != null) {
            for (Schema.FieldSetMember field : fieldSet.getFields()) {
                availableFields.add(field.getFieldPath());
            }
        }
        
        // Extract Title (main article title) - standard field, usually always queried
        try {
            String title = article.Title;
            if (String.isNotBlank(title)) {
                String cleanedTitle = stripHtmlTags(title);
                if (String.isNotBlank(cleanedTitle)) {
                    bodyChunks.add(cleanedTitle);
                }
            }
        } catch (Exception e) {
            // Title field not available, skip
            System.debug('Warning: Title field not available: ' + e.getMessage());
        }
        
        // Extract Main_Body__c if present in field set
        if (availableFields.contains('Main_Body__c')) {
            Object mainBodyObj = article.get('Main_Body__c');
            if (mainBodyObj != null) {
                String mainBody = String.valueOf(mainBodyObj);
                String cleanedMainBody = stripHtmlTags(mainBody);
                if (String.isNotBlank(cleanedMainBody)) {
                    bodyChunks.add(cleanedMainBody);
                }
            }
        }
        
        // Loop through Title/Body pairs 1-20, but only process fields present in field set
        for (Integer i = 1; i <= 20; i++) {
            String titleField = 'Title' + i + '__c';
            String bodyField = 'Body' + i + '__c';
            String bodyRichField = 'BodyRich' + i + '__c';
            
            // Check if Title or any Body field exists in field set
            Boolean hasTitle = availableFields.contains(titleField);
            Boolean hasBody = availableFields.contains(bodyField);
            Boolean hasBodyRich = availableFields.contains(bodyRichField);
            
            // Only process if at least one field exists in field set
            if (hasTitle || hasBody || hasBodyRich) {
                String title = null;
                String body = null;
                
                // Only access fields that are in the field set
                if (hasTitle) {
                    try {
                        Object titleObj = article.get(titleField);
                        title = titleObj != null ? String.valueOf(titleObj) : null;
                    } catch (Exception e) {
                        // Field not queried, skip
                        System.debug(WARNING + titleField + NOTQUERIED + e.getMessage());
                    }
                }
                
                // Prefer BodyRich over Body if both are available, otherwise use whichever is in field set
                if (hasBodyRich) {
                    try {
                        Object bodyObj = article.get(bodyRichField);
                        body = bodyObj != null ? String.valueOf(bodyObj) : null;
                    } catch (Exception e) {
                        // Field not queried, skip
                        System.debug(WARNING + bodyRichField + NOTQUERIED + e.getMessage());
                    }
                } else if (hasBody) {
                    try {
                        Object bodyObj = article.get(bodyField);
                        body = bodyObj != null ? String.valueOf(bodyObj) : null;
                    } catch (Exception e) {
                        // Field not queried, skip
                        System.debug(WARNING + bodyField + NOTQUERIED + e.getMessage());
                    }
                }
                
                // Strip HTML from both (if they exist)
                String cleanedTitle = stripHtmlTags(title);
                String cleanedBody = stripHtmlTags(body);
                
                // Build combined string
                String combinedSection = '';
                if (String.isNotBlank(cleanedTitle)) {
                    combinedSection = cleanedTitle;
                }
                if (String.isNotBlank(cleanedBody)) {
                    if (String.isNotBlank(combinedSection)) {
                        combinedSection += '\n' + cleanedBody;
                    } else {
                        combinedSection = cleanedBody;
                    }
                }
                
                // Add to chunks if not empty
                if (String.isNotBlank(combinedSection)) {
                    bodyChunks.add(combinedSection);
                }
            }
        }
        
        // Join all chunks with newline separator
        if (bodyChunks.isEmpty()) {
            return null;
        }
        
        return String.join(bodyChunks, '\n');
    }
    
    @TestVisible
    private static Map<String, Object> buildAllProductFieldValues(String ctnInfo, Map<String, Master_Product__c> productMap) {
        Map<String, Object> result = new Map<String, Object>();
        
        if (String.isBlank(ctnInfo) || productMap.isEmpty()) {
            return result;
        }
        
        // Split CTN info once
        List<String> productNames = ctnInfo.split(',');
        
        // Process all fields in single pass
        Set<String> articleGroupCodes = new Set<String>();
        Set<String> articleGroupNames = new Set<String>();
        Set<String> businessGroupCodes = new Set<String>();
        Set<String> businessGroupNames = new Set<String>();
        Set<String> businessUnitCodes = new Set<String>();
        Set<String> businessUnitNames = new Set<String>();
        Set<String> mainArticleGroupCodes = new Set<String>();
        Set<String> mainArticleGroupNames = new Set<String>();
        Set<String> products = new Set<String>();
        Set<String> urls = new Set<String>();
        
        for (String productName : productNames) {
            String cleanName = productName.trim();
            if (String.isNotBlank(cleanName) && 
                cleanName.toLowerCase() != 'n/a' && 
                cleanName.toLowerCase() != 'na') {
                
                // Single map lookup - access all fields directly from Master_Product__c record
                Master_Product__c mp = productMap.get(cleanName);
                if (mp != null) {
                    if (String.isNotBlank(mp.Article_Group_Code__c)) {
                        articleGroupCodes.add(mp.Article_Group_Code__c);
                    }
                    if (String.isNotBlank(mp.Article_Group_Name__c)) {
                        articleGroupNames.add(mp.Article_Group_Name__c);
                    }
                    if (String.isNotBlank(mp.Business_Group_Code__c)) {
                        businessGroupCodes.add(mp.Business_Group_Code__c);
                    }
                    if (String.isNotBlank(mp.Business_Group_Name__c)) {
                        businessGroupNames.add(mp.Business_Group_Name__c);
                    }
                    if (String.isNotBlank(mp.Business_Unit_Code__c)) {
                        businessUnitCodes.add(mp.Business_Unit_Code__c);
                    }
                    if (String.isNotBlank(mp.Business_Unit_Name__c)) {
                        businessUnitNames.add(mp.Business_Unit_Name__c);
                    }
                    if (String.isNotBlank(mp.Main_Article_Group_Code__c)) {
                        mainArticleGroupCodes.add(mp.Main_Article_Group_Code__c);
                    }
                    if (String.isNotBlank(mp.Main_Article_Group_Name__c)) {
                        mainArticleGroupNames.add(mp.Main_Article_Group_Name__c);
                    }
                    if (String.isNotBlank(mp.Product_Name__c)) {
                        products.add(mp.Product_Name__c);
                    }
                    if (String.isNotBlank(mp.Image_URL__c)) {
                        urls.add(mp.Image_URL__c);
                    }
                }
            }
        }
        
        // Build merged_categories from business_unit_name, business_group_name, article_group_name, main_article_group_name
        Set<String> mergedCategories = new Set<String>();
        if (!businessUnitNames.isEmpty()) {
            mergedCategories.addAll(businessUnitNames);
        }
        if (!businessGroupNames.isEmpty()) {
            mergedCategories.addAll(businessGroupNames);
        }
        if (!articleGroupNames.isEmpty()) {
            mergedCategories.addAll(articleGroupNames);
        }
        if (!mainArticleGroupNames.isEmpty()) {
            mergedCategories.addAll(mainArticleGroupNames);
        }
        
        // Build result map - return Lists for the 8 fields, keep strings for products, url, and mergedCategories
        result.put('articleGroupCode', articleGroupCodes.isEmpty() ? null : new List<String>(articleGroupCodes));
        result.put('articleGroupName', articleGroupNames.isEmpty() ? null : new List<String>(articleGroupNames));
        result.put('businessGroupCode', businessGroupCodes.isEmpty() ? null : new List<String>(businessGroupCodes));
        result.put('businessGroupName', businessGroupNames.isEmpty() ? null : new List<String>(businessGroupNames));
        result.put('businessUnitCode', businessUnitCodes.isEmpty() ? null : new List<String>(businessUnitCodes));
        result.put('businessUnitName', businessUnitNames.isEmpty() ? null : new List<String>(businessUnitNames));
        result.put('mainArticleGroupCode', mainArticleGroupCodes.isEmpty() ? null : new List<String>(mainArticleGroupCodes));
        result.put('mainArticleGroupName', mainArticleGroupNames.isEmpty() ? null : new List<String>(mainArticleGroupNames));
        result.put('products', products.isEmpty() ? null : String.join(new List<String>(products), ', '));
        result.put('url', urls.isEmpty() ? null : String.join(new List<String>(urls), ', '));
        result.put('mergedCategories', mergedCategories.isEmpty() ? null : String.join(new List<String>(mergedCategories), ', '));
        
        return result;
    }
    
    @TestVisible
    private static String buildProductFieldValue(String ctnInfo, Map<String, String> productToValueMap) {
        if (String.isBlank(ctnInfo)) {
            return null;
        }
        
        Set<String> values = new Set<String>();
        List<String> productNames = ctnInfo.split(',');
        
        for (String productName : productNames) {
            String cleanName = productName.trim();
            String value = productToValueMap.get(cleanName);
            if (String.isNotBlank(value)) {
                values.add(value);
            }
        }
        
        if (values.isEmpty()) {
            return null;
        }
        
        List<String> valueList = new List<String>(values);
        return String.join(valueList, ', ');
    }
    
    private static Id logAPICall(String modifiedAfter, Integer limitValue, Integer offsetValue, Boolean publishedOnly) {
        try {
            WC_API_Logging__c log = new WC_API_Logging__c();
            log.WC_Service__c = 'GetKnowledgeArticles';
            log.WC_Request_Body__c = 'modifiedAfter=' + modifiedAfter + 
                                     '&limit=' + limitValue + 
                                     '&offset=' + offsetValue + 
                                     '&publishedOnly=' + publishedOnly;
            log.Status__c = 'Processing';
            insert log;
            return log.Id;
        } catch (Exception e) {
            System.debug('Error logging API call: ' + e.getMessage());
            return null;
        }
    }
    
    private static void updateAPILog(Id logId, Integer statusCode, String responseBody, String status) {
        if (logId == null) {
            return;
        }
        
        try {
            WC_API_Logging__c log = new WC_API_Logging__c(Id = logId);
            String responseWithStatus = 'HTTP ' + statusCode + ': ' + (responseBody != null ? responseBody : '');
            log.WC_Response_Body__c = responseWithStatus.length() > 131072 
                ? responseWithStatus.substring(0, 131072) 
                : responseWithStatus;
            log.Status__c = status;
            update log;
        } catch (Exception e) {
            System.debug('Error updating API log: ' + e.getMessage());
        }
    }
    
    global class ResponseWrapper {
        public Boolean success;
        public Integer totalRecords;
        public Integer returnedRecords;
        public Boolean hasMore;
        public Integer nextOffset;
        public List<Map<String, Object>> articles;
    }
    
    @TestVisible
    private static Map<String, Object> buildArticleMap(Knowledge_Article__kav article, Schema.FieldSet fieldSet, 
                                                       String productFamily, List<String> articleGroupCode, List<String> articleGroupName,
                                                       List<String> businessGroupCode, List<String> businessGroupName,
                                                       List<String> businessUnitCode, List<String> businessUnitName,
                                                       List<String> mainArticleGroupCode, List<String> mainArticleGroupName,
                                                       String products, String url, String text, String mergedCategories) {
        Map<String, Object> articleMap = new Map<String, Object>();
        
        articleMap.put('id', article.Id);
        articleMap.put('articleNumber', article.ArticleNumber);
        articleMap.put('publishStatus', article.PublishStatus);
        articleMap.put('isLatestVersion', article.IsLatestVersion);
        articleMap.put('lastPublishedDate', article.LastPublishedDate);
        articleMap.put('archivedDate', article.ArchivedDate);
        articleMap.put('allCTNInformation', article.All_CTN_Information__c);
        
        Set<String> addedFields = new Set<String>{'Id', 'ArticleNumber', 'PublishStatus', 'IsLatestVersion', 
                                                    'LastPublishedDate', 'ArchivedDate', 'All_CTN_Information__c'};
        
        if (fieldSet != null) {
            for (Schema.FieldSetMember field : fieldSet.getFields()) {
                String fieldPath = field.getFieldPath();
                
                if (addedFields.contains(fieldPath)) {
                    continue;
                }
                
                Object fieldValue = article.get(fieldPath);
                String jsonFieldName = convertToCamelCase(fieldPath);
                articleMap.put(jsonFieldName, fieldValue);
            }
        }
        
        // Add Master Product fields to response
        articleMap.put('productFamily', productFamily);
        articleMap.put('articleGroupCode', articleGroupCode);
        articleMap.put('articleGroupName', articleGroupName);
        articleMap.put('businessGroupCode', businessGroupCode);
        articleMap.put('businessGroupName', businessGroupName);
        articleMap.put('businessUnitCode', businessUnitCode);
        articleMap.put('businessUnitName', businessUnitName);
        articleMap.put('mainArticleGroupCode', mainArticleGroupCode);
        articleMap.put('mainArticleGroupName', mainArticleGroupName);
        articleMap.put('products', products);
        articleMap.put('url', url);
        
        // Add new fields: text, customDocumentRelevance, mergedCategories
        articleMap.put('text', text);
        articleMap.put('customDocumentRelevance', 100);
        articleMap.put('mergedCategories', mergedCategories);
        
        return articleMap;
    }
    
    @TestVisible
    private static String convertToCamelCase(String fieldApiName) {
        String fieldName = fieldApiName.replace('__c', '');
        List<String> parts = fieldName.split('_');
        
        if (parts.size() == 1) {
            return parts[0].substring(0, 1).toLowerCase() + parts[0].substring(1);
        }
        
        String camelCase = parts[0].toLowerCase();
        for (Integer i = 1; i < parts.size(); i++) {
            if (parts[i].length() > 0) {
                camelCase += parts[i].substring(0, 1).toUpperCase() + parts[i].substring(1).toLowerCase();
            }
        }
        return camelCase;
    }
    
    global class ErrorResponse {
        public Boolean success = false;
        public String error;
        
        public ErrorResponse(String errorMessage) {
            this.error = errorMessage;
        }
    }
}