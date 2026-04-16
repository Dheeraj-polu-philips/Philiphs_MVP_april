/*****************************************************************************************
Name: bP_VisitingHoursComp
Copyright ©Philips
==========================================================================================
Purpose: This lightning component is used to show Visiting Hours details under Account
==========================================================================================
History

VERSION        AUTHOR                  DATE             DETAIL 
1.0 		Naresh Chenikkayala		   04-Sep-2023      Related to 2786032
******************************************************************************************/
public without sharing class BP_VisitingHoursService {   
    
    @AuraEnabled(cacheable=true)
    public static DaysHoursWrapper getVisitingValues(String recordId, String objectApiName, Id userId) {
        // Fetch user and record details
        User user = [SELECT Id, BP_Market__c, Profile.Name FROM User WHERE Id = :userId];
        String recordMarket = getRecordMarket(recordId, objectApiName);
        String visitingHours = getVisitingHours(recordId, objectApiName);
        
        // Check if user has access based on profile or market match
        if (!hasUserAccess(user, recordMarket)) {
            return null;
        }
        
        Set<String> selectedTimes = getSelectedTimes(visitingHours);
        List<Integer> allTimingsList = getAllTimingsList(objectApiName);
        List<String> allTimingsLabels = getTimingLabels(allTimingsList);
        Map<Integer, String> hourLabelMap = buildHourLabelMap(allTimingsList, allTimingsLabels);
        
        List<Weekmap> weekLabelMap = getWeekLabelMap(selectedTimes, allTimingsList);
        Map<Integer, Set<String>> dayTimeMap = getDayTimeMap(selectedTimes);
        
        DaysHoursWrapper wrapData = buildDaysHoursWrapper(allTimingsList, hourLabelMap, dayTimeMap);
        wrapData.weekLabels = weekLabelMap;
        return wrapData;
    }
    
    // Extracted methods
    
    private static String getRecordMarket(String recordId, String objectApiName) {
        // Check if the provided object API name is for an Account
        if (objectApiName == BP_Constants.OBJECT_ACCOUNT) {
            // Query the Account record to retrieve the market field
            Account acct = [SELECT BP_Market__c FROM Account WHERE Id = :recordId];
            return acct.BP_Market__c; // Return the market value from the Account record
        } 
        // Check if the provided object API name is for a Contact
        else if (objectApiName == BP_Constants.OBJECT_CONTACT) {
            // Query the Contact record to retrieve the market field
            Contact con = [SELECT BP_Market__c FROM Contact WHERE Id = :recordId];
            return con.BP_Market__c; // Return the market value from the Contact record
        }
        // Return null if the object API name does not match Account or Contact
        return null;
    }
    
    
    private static String getVisitingHours(String recordId, String objectApiName) {
        // Check if the provided object API name is for an Account
        if (objectApiName == BP_Constants.OBJECT_ACCOUNT) {
            // Query the Account record to retrieve the visiting hours field
            Account acct = [SELECT BP_Visiting_Hours_Slot__c FROM Account WHERE Id = :recordId];
            return acct.BP_Visiting_Hours_Slot__c; // Return the visiting hours value from the Account record
        } 
        // Check if the provided object API name is for a Contact
        else if (objectApiName == BP_Constants.OBJECT_CONTACT) {
            // Query the Contact record to retrieve the visiting hours field
            Contact con = [SELECT BP_Visiting_Hours_Slot__c FROM Contact WHERE Id = :recordId];
            return con.BP_Visiting_Hours_Slot__c; // Return the visiting hours value from the Contact record
        }
        // Return null if the object API name does not match Account or Contact
        return null;
    }
    
    private static boolean hasUserAccess(User user, String recordMarket) {
        // Return true if the user is a System Administrator or BP Support Agent,
        // or if the user's market is not null and matches the record's market
        return user.Profile.Name == BP_Constants.PROFILE_SYSTEM_ADMINISTRATOR // Check if the user's profile is System Administrator
            || user.Profile.Name == BP_Constants.PROFILE_BP_Support_Agent // Check if the user's profile is BP Support Agent
            || (user.BP_Market__c != null && recordMarket != null && user.BP_Market__c == recordMarket); // Check if the user’s market matches the record’s market
    }
    
    private static List<Integer> getAllTimingsList(String objectApiName) {
        // Call the getTimings method to retrieve a set of string timing values based on the object API name
        Set<String> setOfValues = getTimings(objectApiName);
        
        // Create a new set to hold all unique integer timings
        Set<Integer> allTimings = new Set<Integer>();
        
        // Iterate over each string value in the set of values
        for (String value : setOfValues) {
            // Convert the substring of the value (after the first 3 characters) to an integer
            allTimings.add(Integer.valueOf(value.subString(3))); // Add the integer to the set of all timings
        }
        
        // Convert the set of all timings into a list
        List<Integer> allTimingsList = new List<Integer>(allTimings);
        
        // Sort the list of timings in ascending order
        allTimingsList.sort();
        
        // Return the sorted list of timings
        return allTimingsList;
    }
    
    private static List<String> getTimingLabels(List<Integer> allTimingsList) {
        // Create a new list to hold the timing labels
        List<String> allTimingsLabels = new List<String>();
        
        // Iterate over each integer timing in the provided list
        for (Integer t : allTimingsList) {
            // Add a formatted string to the timing labels list
            // If the timing is less than 10, prepend a '0'; append '.00' to each timing
            allTimingsLabels.add((t < 10 ? '0' : '') + t + '.00'); 
        }
        
        // Return the list of formatted timing labels
        return allTimingsLabels;
    }
    
    private static Map<Integer, String> buildHourLabelMap(List<Integer> allTimingsList, List<String> allTimingsLabels) {
        // Create a new map to hold the association between timings (keys) and labels (values)
        Map<Integer, String> hourLabelMap = new Map<Integer, String>();
        
        // Iterate over the indices of the allTimingsList
        for (Integer i = 0; i < allTimingsList.size(); i++) {
            // Populate the map with each timing and its corresponding label
            hourLabelMap.put(allTimingsList[i], allTimingsLabels[i]); 
        }
        
        // Return the map that associates timings with their labels
        return hourLabelMap;
    }
    
    private static List<Weekmap> getWeekLabelMap(Set<String> selectedTimes, List<Integer> allTimingsList) {
        List<String> days = new List<String> {'MON', 'TUE', 'WED', 'THU', 'FRI'};
            List<String> weekLabels = new List<String>(System.Label.BP_WeekLabels.split(';'));
        
        List<Weekmap> weekLabelMap = new List<Weekmap>();
        for (Integer i = 0; i < days.size(); i++) {
            Weekmap w = new Weekmap();
            w.dayname = weekLabels[i];
            w.dayid = days[i];
            w.isDaySelected = isDayFullySelected(days[i], allTimingsList, selectedTimes);
            weekLabelMap.add(w);
        }
        return weekLabelMap;
    }
    
    private static boolean isDayFullySelected(String day, List<Integer> allTimingsList, Set<String> selectedTimes) {
        for (Integer timing : allTimingsList) {
            if (!selectedTimes.contains(day + timing)) {
                return false;
            }
        }
        return true;
    }
    
    private static DaysHoursWrapper buildDaysHoursWrapper(List<Integer> allTimingsList, Map<Integer, String> hourLabelMap, Map<Integer, Set<String>> dayTimeMap) {
        List<String> days = new List<String> {'MON', 'TUE', 'WED', 'THU', 'FRI'};
            List<DaysHours> selectedValuesData = new List<DaysHours>();
        List<String> selectedDayTimes = new List<String>();
        
        for (Integer dtime : allTimingsList) {
            DaysHours dayEntry = new DaysHours();
            dayEntry.label = hourLabelMap.get(dtime);
            List<ValueMap> selectedValues = new List<ValueMap>();
            
            for (String day : days) {
                String dt = day + dtime;
                ValueMap v = new ValueMap();
                v.timing = dt;
                v.isSelected = dayTimeMap.containsKey(dtime) && dayTimeMap.get(dtime).contains(day);
                selectedValues.add(v);
                if (v.isSelected) {
                    selectedDayTimes.add(dt);
                }
            }
            dayEntry.selectedValues = selectedValues;
            selectedValuesData.add(dayEntry);
        }
        
        DaysHoursWrapper wrapData = new DaysHoursWrapper();
        wrapData.DaysHours = selectedValuesData;
        wrapData.selectedDayTimes = selectedDayTimes;
        return wrapData;
    }
    
    
    //below code will return the previously selected visting hours In the form of MAP =>   9:{MON,TUE,WED},10:{MON},11{THU,FRI}        
    public static Map<Integer,Set<String>> getDayTimeMap(Set<String> dayTimeStrings){//MON9, MON10, TUE10 
        Map<Integer,Set<String>> returnMap = new Map<Integer,Set<String>>();        
        if(dayTimeStrings.size() > 0 ){
            for(String d : dayTimeStrings) {                
                String dayTime = d.subString(3,d.length());                       
                String day = d.subString(0,3);
                if(returnMap.containsKey(Integer.valueOf(dayTime))) {
                    returnMap.get(Integer.valueOf(dayTime)).add(day);
                } else {
                    returnMap.put(Integer.valueOf(dayTime),new Set<string>{day});
                }
            }
        }        
        return returnMap;
    }
    
    //Get all Picklist values into Set
    public static Set<String> getTimings(String objectName){
        String fieldName ='BP_Visiting_Hours_Slot__c';
        Set<String> setOfTimings = new Set<String>();
        Schema.SObjectType s = ((SObject)Type.forName(objectName).newInstance()).getSObjectType(); 
        Schema.DescribeSObjectResult r = s.getDescribe() ;
        Map<String,Schema.SObjectField> fields = r.fields.getMap() ;
        Schema.DescribeFieldResult fieldResult = fields.get(fieldName).getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            setOfTimings.add(pickListVal.getValue());
        }  
        return setOfTimings;
    }
    
    //This will updated the selected Visting hours into data base.
    @AuraEnabled 
    public static String upsertVisitHours(String recordId,String slots, String objectApiName){
        try{
            if(objectApiName == BP_Constants.OBJECT_ACCOUNT){
                update new Account(
                    Id = recordId,
                    BP_Visiting_Hours_Slot__c = slots
                );
            }
            else if(objectApiName == BP_Constants.OBJECT_CONTACT){
                update new Contact(
                    Id = recordId,
                    BP_Visiting_Hours_Slot__c = slots
                );
            }            
            return 'success';
        }catch(exception e){            
            return e.getMessage();
        }
    }
    
    @AuraEnabled(cacheable=true) 
    public static DaysHoursWrapper getUpdatedVisitingHours(String selectedDay, Boolean isDaySelected, String slots, String objectApiName) {                    
        Set<String> setOfValues = getTimings(objectApiName);
        List<Integer> allTimingsList = getSortedTimings(setOfValues);
        
        List<String> allTimingsList1 = formatTimings(allTimingsList);
        Map<Integer, String> hourLabelMap = createHourLabelMap(allTimingsList, allTimingsList1);
        
        Set<String> selectedTimes = getSelectedTimes(slots);
        List<String> days = new List<String>{'MON', 'TUE', 'WED', 'THU', 'FRI'};
            List<String> weekLabels = new List<String>(System.Label.BP_WeekLabels.split(';'));
        
        List<Weekmap> weekLabelMap = createWeekLabelMap(days, weekLabels, allTimingsList, selectedTimes, selectedDay, isDaySelected);
        
        Map<Integer, Set<String>> dayTimeMap = getDayTimeMap(selectedTimes);
        List<DaysHours> selectedValuesData = createSelectedValuesData(days, allTimingsList, hourLabelMap, dayTimeMap, selectedDay, isDaySelected);
        
        DaysHoursWrapper wrapData = new DaysHoursWrapper();        
        wrapData.weekLabels = weekLabelMap;
        wrapData.DaysHours = selectedValuesData;
        wrapData.selectedDayTimes = getSelectedDayTimes(selectedValuesData);
        
        return wrapData;
    }
    
    // Helper method to extract and sort timings
    private static List<Integer> getSortedTimings(Set<String> setOfValues) {
        Set<Integer> allTimings = new Set<Integer>();
        for (String value : setOfValues) {
            String timingStr = value.substring(3, value.length());  
            allTimings.add(Integer.valueOf(timingStr));
        }
        List<Integer> allTimingsList = new List<Integer>(allTimings);
        allTimingsList.sort();
        return allTimingsList;
    }
    
    // Helper method to format timings as '08.00', '09.00', etc.
    private static List<String> formatTimings(List<Integer> allTimingsList) {
        List<String> formattedTimings = new List<String>();
        for (Integer t : allTimingsList) {
            String h = (t < 10) ? '0' + t + '.00' : t + '.00';
            formattedTimings.add(h);
        }
        return formattedTimings;
    }
    
    // Helper method to create hour label map
    private static Map<Integer, String> createHourLabelMap(List<Integer> allTimingsList, List<String> allTimingsList1) {
        Map<Integer, String> hourLabelMap = new Map<Integer, String>();
        for (Integer i = 0; i < allTimingsList.size(); i++) {
            hourLabelMap.put(allTimingsList[i], allTimingsList1[i]);
        }
        return hourLabelMap;
    }
    
    // Helper method to get selected times from slots
    private static Set<String> getSelectedTimes(String slots) {
        return String.isEmpty(slots) ? new Set<String>() : new Set<String>(slots.split(';'));
    }
    
    // Helper method to create week label map
    private static List<Weekmap> createWeekLabelMap(List<String> days, List<String> weekLabels, List<Integer> allTimingsList, Set<String> selectedTimes, String selectedDay, Boolean isDaySelected) {
        List<Weekmap> weekLabelMap = new List<Weekmap>();
        for (Integer i = 0; i < days.size(); i++) {                                                         
            Weekmap w = new Weekmap();
            w.dayname = weekLabels[i];
            w.dayid = days[i];
            w.isDaySelected = isDaySelectedForDay(allTimingsList, selectedTimes, w, selectedDay, isDaySelected);
            weekLabelMap.add(w);
        }
        return weekLabelMap;
    }
    
    // Helper method to determine if a day is selected
    private static Boolean isDaySelectedForDay(List<Integer> allTimingsList, Set<String> selectedTimes, Weekmap w, String selectedDay, Boolean isDaySelected) {
        Boolean daySelected = true;
        for (Integer j = 0; j < allTimingsList.size(); j++) {                
            String timeslot = w.dayid + allTimingsList[j];
            if (!selectedTimes.contains(timeslot)) {
                daySelected = false;
            }
            if (selectedDay == w.dayid) {
                daySelected = isDaySelected;
            }
        }
        return daySelected;
    }
    
    // Helper method to create selected values data
    private static List<DaysHours> createSelectedValuesData(
        List<String> days, 
        List<Integer> allTimingsList, 
        Map<Integer, String> hourLabelMap, 
        Map<Integer, Set<String>> dayTimeMap, 
        String selectedDay, 
        Boolean isDaySelected) {
            
        List<DaysHours> selectedValuesData = new List<DaysHours>();
        for (Integer dtime : allTimingsList) {
            DaysHours dayEntry = new DaysHours();                 
            dayEntry.label = hourLabelMap.get(dtime);
            dayEntry.selectedValues = getSelectedValuesForTimeSlot(days, dtime, dayTimeMap, selectedDay, isDaySelected);
            selectedValuesData.add(dayEntry);
        }
        return selectedValuesData;
    }
    
    // Helper method to get selected values for a specific time slot
    private static List<ValueMap> getSelectedValuesForTimeSlot(List<String> days, Integer dtime, Map<Integer, Set<String>> dayTimeMap, String selectedDay, Boolean isDaySelected) {
        List<ValueMap> selectedValues = new List<ValueMap>();
        for (String day : days) {
            String dt = day + dtime;
            ValueMap v = new ValueMap();
            v.timing = dt;
            if (dayTimeMap.containsKey(dtime) || day == selectedDay) {
                v.isSelected = (day == selectedDay) ? isDaySelected : dayTimeMap.get(dtime).contains(day);
            } else {
                v.isSelected = false;
            }
            selectedValues.add(v);
        }
        return selectedValues;
    }
    
    // Helper method to get all selected day times
    private static List<String> getSelectedDayTimes(List<DaysHours> selectedValuesData) {
        List<String> selectedDayTimes = new List<String>();
        for (DaysHours dh : selectedValuesData) {
            for (ValueMap vm : dh.selectedValues) {
                if (vm.isSelected) {
                    selectedDayTimes.add(vm.timing);
                }
            }
        }
        return selectedDayTimes;
    }
    
    
    public class DaysHoursWrapper{      
        @AuraEnabled public List<Weekmap> weekLabels{get;set;} 
        @AuraEnabled public list<DaysHours> DaysHours{get;set;}   
        @AuraEnabled public List<String> selectedDayTimes{get;set;}           
    }
    public class Weekmap{
        @AuraEnabled public String dayname{get;set;} 
        @AuraEnabled public String dayid{get;set;}              
        @AuraEnabled public Boolean isDaySelected{get;set;}              
    }
    public class DaysHours{
        @AuraEnabled public String label{get;set;}
        @AuraEnabled public list<ValueMap> selectedValues{get;set;}       
    }   
    public class ValueMap{
        @AuraEnabled public String timing{get;set;} 
        @AuraEnabled public Boolean isSelected{get;set;}              
    }   
}