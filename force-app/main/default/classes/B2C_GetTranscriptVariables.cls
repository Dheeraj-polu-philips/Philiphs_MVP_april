public with sharing class B2C_GetTranscriptVariables {

  public class TranscriptInput {
    @InvocableVariable(required=true)
    public ID routableID;
  }
  
  public class VisitorNameOutput {
    @InvocableVariable(required=true)
    public String sFirstName;
     //Added By Pranoti
    @InvocableVariable(required=true)
    public String sLastName;
      
    @InvocableVariable(required=true)
    public String sCountry; 
  }

  @InvocableMethod(label='Get User Name')
  public static List<VisitorNameOutput> getUserName(List<TranscriptInput> transcripts) {

    List<VisitorNameOutput> names = new List<VisitorNameOutput>();
     String routableID = '';
     String FirstName = '';
    for (TranscriptInput transcript : transcripts) {
    routableID = transcript.routableID;
    
      // Query for the transcript record based on the ID
      /*LiveChatTranscript transcriptRecord = [SELECT Name, FirstName__c
                                             FROM LiveChatTranscript 
                                             WHERE Id = :transcript.routableID 
                                             LIMIT 1];*/
      
      // Store the first name in an output variable
      /*VisitorNameOutput nameData = new VisitorNameOutput();
      nameData.sFirstName = transcriptRecord.FirstName__c;*/
      
      // Add the name to the list of outputs
      //names.add(nameData);
    }
    // commented by Pranoti for Bot implementaion
   /* LiveChatTranscript transcriptRecord = [SELECT Name, FirstName__c
                                             FROM LiveChatTranscript 
                                             WHERE Id = :routableID  
                                             LIMIT 1];
      VisitorNameOutput nameData = new VisitorNameOutput();
      nameData.sFirstName = transcriptRecord.FirstName__c;
      names.add(nameData);
    return names;*/
    
    //added by Pranoti 
    LiveChatTranscript transcriptRecord = [SELECT Name, FirstName__c,LastName__c,Country__c
                                             FROM LiveChatTranscript 
                                             WHERE Id = :routableID  
                                             LIMIT 1];
      VisitorNameOutput nameData = new VisitorNameOutput();
      nameData.sFirstName = transcriptRecord.FirstName__c;
      
      //added by pranoti
     nameData.sLastName = transcriptRecord.LastName__c;
     nameData.sCountry = transcriptRecord.Country__c;
      
      names.add(nameData);
    return names;
  }
}