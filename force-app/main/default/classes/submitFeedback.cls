public class submitFeedback {

    @AuraEnabled
    public static void featureFeedback(Id userId, string featureName, string qs1, Integer ans1, string qs2, string ans2, string qs3, string ans3, string qs4, string ans4, string qs5, string ans5) {
        List<User> userEmail = new List<User>([Select Id, email From User Where Id =: userId]);
        system.debug('email:'+userEmail+'featureName:'+featureName+'qs1:'+qs1+'ans1:'+ans1+'qs2:'+qs2+'ans2:'+ans2+'qs3:'+qs3+'ans3:'+ans3+'qs4:'+qs4+'ans4:'+ans4+'qs5:'+qs5+'ans5:'+ans5);
        List<Feedback__c> fdList = new List<Feedback__c>();
        
        Feedback__c  fd = new Feedback__c();
        fd.Feedback_Submitted_by__c = userEmail[0].email;
        fd.Feature_Name__c = featureName;
        fd.Question1__c = qs1;
        fd.Rating__c = ans1;
        fd.Question2__c = qs2;
        fd.Answer2__c = ans2;
        fd.Question3__c = qs3;
        fd.Answer3__c = ans3;
        fd.Question4__c = qs4;
        fd.Answer4__c = ans4;
        fd.Question5__c = qs5;
        fd.Answer5__c = ans5;
        fdList.add(fd);
        insert fdList;
    }
}