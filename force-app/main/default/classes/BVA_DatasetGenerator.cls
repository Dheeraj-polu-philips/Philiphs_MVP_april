// BVA_DatasetGenerator
// A single-purpose, queable utility class for creating a dataset 
// with all SObject key prixes and labels; used with
// Event Monitoring's datasets in Einstein Analytics.
// jkenny@salesforce.com - Salesforce SCPPE
// Usage: 
// ID jobID = System.enqueueJob(new BVA_DatasetGenerator());
// System.Debug(jobId);

public class BVA_DatasetGenerator implements Queueable{
    
    public void execute(QueueableContext context) {
        generateSOBjectKeyprefix();
        generateAppMenuItems();
        generateDataDictionary();
    }
    
    private void generateSOBjectKeyprefix(){
        Map<String,Schema.SobjectType> objs = Schema.getGlobalDescribe();
        Map<String,String> objsWithPrefix = new Map<String,String>();
        String csvBody = 'SObjectName,DeveloperName,KeyPrefix,IsCustom\n';
        String d = 'SObjectKeyPrefix';
        String s = '{"objects":[{"connector":"CSV","fullyQualifiedName":"SObjectKeyPrefix","label":"SObjectKeyPrefix.csv","name":"SObjectKeyPrefix_csv","fields":[{"fullyQualifiedName":"SObjectName","name":"SObjectName","type":"Text","label":"SObjectName","isUniqueId":"false"},{"fullyQualifiedName":"DeveloperName","name":"DeveloperName","type":"Text","label":"DeveloperName","isUniqueId":"false"},{"fullyQualifiedName":"KeyPrefix","name":"KeyPrefix","type":"Text","label":"KeyPrefix","isUniqueId":"false"},{"fullyQualifiedName":"IsCustom","name":"IsCustom","type":"Text","label":"IsCustom","isUniqueId":"false"}]}]}';
        for (String obj : objs.keySet() ){
            //if (objs.get(obj).getDescribe().isCustom())?
            csvBody += objs.get(obj).getDescribe().getLabel() + ',' + objs.get(obj).getDescribe().getName() + ',' + objs.get(obj).getDescribe().getKeyPrefix() + ',' + objs.get(obj).getDescribe().isCustom() + '\n';
        }           
        InsightsExternalData ied = new InsightsExternalData(
            EdgemartAlias = d,
            Format = 'CSV',
            Action = 'None',
            Operation = 'Overwrite',
            MetadataJson = Blob.valueOf(s)
        );
        
        insert ied;         
        
        InsightsExternalDataPart iedp = new InsightsExternalDataPart();
        iedp.InsightsExternalDataId = ied.Id;
        iedp.DataFile = Blob.valueOf(csvBody);
        iedp.PartNumber = 1;
        insert iedp;
        
        ied.Action = 'Process';
        update ied;
    }
    
    private void generateAppMenuItems(){
        String csvBody = 'ApplicationId,Name,Label\n';
        String d = 'AppMenuItems';
        String s = '{"objects":[{"connector":"CSV","fullyQualifiedName":"AppMenuItems","label":"AppMenuItems.csv","name":"AppMenuItems_csv","fields":[{"fullyQualifiedName":"ApplicationId","name":"ApplicationId","type":"Text","label":"ApplicationId","isUniqueId":"false"},{"fullyQualifiedName":"Name","name":"Name","type":"Text","label":"Name","isUniqueId":"false"},{"fullyQualifiedName":"Label","name":"Label","type":"Text","label":"Label","isUniqueId":"false"}]}]}';
        
        List<AppMenuItem> ami = [SELECT ApplicationId,Name,Label FROM AppMenuItem];        
        for (AppMenuItem app : ami){
            csvBody += app.ApplicationId + ',' + app.Name + ',' + app.Label + '\n';
        }
        
        InsightsExternalData ied = new InsightsExternalData(
            EdgemartAlias = d,
            Format = 'CSV',
            Action = 'None',
            Operation = 'Overwrite',
            MetadataJson = Blob.valueOf(s)
        );
        
        insert ied;         
        
        InsightsExternalDataPart iedp = new InsightsExternalDataPart();
        iedp.InsightsExternalDataId = ied.Id;
        iedp.DataFile = Blob.valueOf(csvBody);
        iedp.PartNumber = 1;
        insert iedp;
        
        ied.Action = 'Process';
        update ied;
    }
    
    private void generateDataDictionary(){
        Blob dictionary;
        try{
            dictionary = [SELECT Body FROM StaticResource WHERE Name = 'EventMonitoringLightningDataDictionary' LIMIT 1][0].Body;
        } Catch (Exception e){
            System.Debug(e);
        }
        
        String csvBody = '';//PARENT_UI_ELEMENT,TARGET_UI_ELEMENT,COMPONENT_NAME,UI_EVENT_SOURCE,ConcatComponentEvent,Event,Event Label,Description,Rank\n';
        String d = 'LightningInteraction_Data_Dictionary';
        String s = '{"objects":[{"connector":"CSV","fullyQualifiedName":"LightningInteraction Data Dictionary","label":"LightningInteraction Data Dictionary.csv","name":"LightningInteraction_Data_Dictionary_csv","fields":[{"fullyQualifiedName":"PARENT_UI_ELEMENT","name":"PARENT_UI_ELEMENT","type":"Text","label":"PARENT_UI_ELEMENT","isUniqueId":"false"},{"fullyQualifiedName":"TARGET_UI_ELEMENT","name":"TARGET_UI_ELEMENT","type":"Text","label":"TARGET_UI_ELEMENT","isUniqueId":"false"},{"fullyQualifiedName":"COMPONENT_NAME","name":"COMPONENT_NAME","type":"Text","label":"COMPONENT_NAME","isUniqueId":"false"},{"fullyQualifiedName":"UI_EVENT_SOURCE","name":"UI_EVENT_SOURCE","type":"Text","label":"UI_EVENT_SOURCE","isUniqueId":"false"},{"fullyQualifiedName":"ConcatComponentEvent","name":"ConcatComponentEvent","type":"Text","label":"ConcatComponentEvent","isUniqueId":"false"},{"fullyQualifiedName":"Event","name":"Event","type":"Text","label":"Event","isUniqueId":"false"},{"fullyQualifiedName":"Event_Label","name":"Event_Label","type":"Text","label":"Event Label","isUniqueId":"false"},{"fullyQualifiedName":"Description","name":"Description","type":"Text","label":"Description","isUniqueId":"false"},{"fullyQualifiedName":"Rank","name":"Rank","type":"Numeric","label":"Rank","precision":5,"defaultValue":"0","scale":0}]}]}';
        
        csvBody += dictionary.toString();
        
        InsightsExternalData ied = new InsightsExternalData(
            EdgemartAlias = d,
            Format = 'CSV',
            Action = 'None',
            Operation = 'Overwrite',
            MetadataJson = Blob.valueOf(s)
        );
        
        insert ied;         
        
        InsightsExternalDataPart iedp = new InsightsExternalDataPart();
        iedp.InsightsExternalDataId = ied.Id;
        iedp.DataFile = Blob.valueOf(csvBody);
        iedp.PartNumber = 1;
        insert iedp;
        
        ied.Action = 'Process';
        update ied;
        
    }
    
}