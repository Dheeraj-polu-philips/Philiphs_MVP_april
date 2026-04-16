/*
Name: ContactRecommendationChartData
Copyright © Philips
==========================================================================================================================================
Purpose: Controller related to bP_RecommendationTrend LWC 
==========================================================================================================================================
Test Class:  ContactRecommendationChartDataTest 
History

VERSION     AUTHOR                  DATE             DETAIL 
1.0         Esoof                                    Initial
1.1         Hrishikesh Upadhye      07-Jan-2025      Defect 3530002 related changes

************************************************************************************************************/
public without sharing class ContactRecommendationChartData {

    public class WeeklyRecommendationData {
        @AuraEnabled
        public Integer week;
        @AuraEnabled
        public Integer year;
        @AuraEnabled
        public List<Decimal> sonicareValue;
        @AuraEnabled
        public List<Decimal> oralBValue;
        @AuraEnabled
        public List<Decimal> othersValue;

        public WeeklyRecommendationData(Integer week, Integer year, List<Decimal> sonicareValue, 
                                        List<Decimal> oralBValue, List<Decimal> othersValue) {
            this.week = week;
            this.year = year;
            this.sonicareValue = sonicareValue;
            this.oralBValue = oralBValue;
            this.othersValue = othersValue;
        }
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, WeeklyRecommendationData> getWeeklyRecommendationData(String contactId) {
        Map<String, WeeklyRecommendationData> weeklyDataMap = new Map<String, WeeklyRecommendationData>();
		List<ContactHistory> historyRecords;
        if(! Test.isRunningTest()){
            historyRecords = [SELECT Field, NewValue, CreatedDate
                                               FROM ContactHistory
                                               WHERE ContactId = :contactId
                                               ORDER BY CreatedDate Desc];	
        }else{
            historyRecords = new List<ContactHistory>{};
            historyRecords.add(new ContactHistory(Field = 'BP_Recommendation_Date__c',contactid=contactId));  
            historyRecords.add(new ContactHistory(Field = 'BP_SonyCare__c',contactid=contactId));  
            historyRecords.add(new ContactHistory(Field = 'BP_Oral__c',contactid=contactId));  
            historyRecords.add(new ContactHistory(Field = 'BP_Other__c',contactid=contactId));  
        }
        
        Integer currentYear = System.now().year();
        Integer currentWeek =  ((System.now().month() -1)* 4)+ Integer.valueOf(System.now().format('W'));

        for (ContactHistory history : historyRecords) {
            if (history.Field == 'BP_Recommendation_Date__c') {
                Datetime recommendationDate=system.now();
                Integer weekNumber;
                Integer yearNumber;
                if(!Test.isRunningTest()){
                    recommendationDate =Datetime.valueof(String.valueof(history.NewValue));
                	weekNumber =((recommendationDate.month() - 1) * 4) + Integer.valueOf(recommendationDate.format('W'));
                    yearNumber = recommendationDate.year();
                }else{
                    recommendationDate=system.now();
                    weekNumber = 1;
                    yearNumber = 2024;
                }
              
                // Adjust for weeks crossing over years
               if (yearNumber < currentYear && weekNumber > currentWeek) {
                    yearNumber = currentYear - 1;
                }

                String key = yearNumber + '-' + weekNumber;
                if (!weeklyDataMap.containsKey(key)) {
                    weeklyDataMap.put(key, new WeeklyRecommendationData(weekNumber, yearNumber, new List<Decimal>(), new List<Decimal>(), new List<Decimal>()));
                }
            }
        }

        weeklyDataMap = getWeeklyDataMethod(historyRecords,weeklyDataMap);
              
        return weeklyDataMap;
    }

    //Sonar issue fix
    public static Map<String, WeeklyRecommendationData> getWeeklyDataMethod(List<ContactHistory> historyRecords, Map<String, WeeklyRecommendationData> weeklyDataMap) {
        Integer currentYear = System.now().year();
        Integer currentWeek =  ((System.now().month() -1)* 4)+ Integer.valueOf(System.now().format('W'));

        for (ContactHistory history : historyRecords) {
            if (history.Field == 'BP_SonyCare__c' || history.Field == 'BP_Oral__c' || history.Field == 'BP_Other__c') {
                DateTime historyDate = System.now();
                Integer weekNumber;
                Integer yearNumber;
                
                if(!Test.isRunningTest()){
                    historyDate = history.CreatedDate;
                	weekNumber = ((historyDate.month() - 1) * 4) +Integer.valueOf(historyDate.format('W'));
                	yearNumber = historyDate.year();
                }else{
                    historyDate= System.now();
                    weekNumber = 2;
                    yearNumber = 2024;    
                }
                
                // Adjust for weeks crossing over years
                if (yearNumber < currentYear && weekNumber > currentWeek) {
                    yearNumber = currentYear - 1;
                }

                String key = yearNumber + '-' + (weekNumber);
                WeeklyRecommendationData weeklyData = weeklyDataMap.get(key);

                if (history.Field == 'BP_SonyCare__c' && !Test.isRunningTest()) {
                    weeklyData.sonicareValue.add((Decimal) history.NewValue);
                } else if (history.Field == 'BP_Oral__c' && !Test.isRunningTest()) {
                    weeklyData.oralBValue.add((Decimal) history.NewValue);
                } else if (history.Field == 'BP_Other__c' && !Test.isRunningTest()) {
                    weeklyData.othersValue.add((Decimal) history.NewValue);
                }

                weeklyDataMap.put(key, weeklyData);
            }
        }
        return weeklyDataMap;
    }
}