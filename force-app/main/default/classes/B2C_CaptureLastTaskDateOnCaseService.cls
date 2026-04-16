/**
@Triggername :   B2C_CaptureLastTaskDateOnCase
@Description :   This trigger captures events on cases and invokes service classes based on conditions.
@Author:         Vishal Kashyap
@Last Modified:  3-May-2017, Code added for inbound activity indicator fix #CHG0034978
@Last Modified: Nandan S on 2023 Nov Release, US-2718628 Moved the code of this class to the B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 
**/

public with sharing  class B2C_CaptureLastTaskDateOnCaseService {
    Public static String cseDescribe = Schema.getGlobalDescribe().get('Case').getDescribe().getKeyPrefix();
}