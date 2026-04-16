/*
  @Author  : Hrishikesh Upadhye
* @Date : 06/11/2023
* @Project: Oral Health care
* @Description  : This Schedule class of BP_ZoomClassificationBatch to do zoom Classification for particular market account. 
@Test Class : BP_ZoomClassificationBatchTest
 * */
global class BP_ZoomClassificationSchedule implements Schedulable {
    String market;
    global BP_ZoomClassificationSchedule(String market) {
    	this.market = market;
  	}
    global void execute(SchedulableContext schedulableContext) {
        database.executeBatch(new BP_ZoomClassificationBatch(market), 10);
       }
    
}