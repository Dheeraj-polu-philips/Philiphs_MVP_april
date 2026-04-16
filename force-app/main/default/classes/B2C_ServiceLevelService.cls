/**
@Triggername :   B2C_ServiceLevelService
@Description :   This trigger captures events on cases and invokes service classes based on conditions.
@Author:         Vishal Kashyap
@Last Modified:  19/02/2018
@Last Modified log : Modified By - Sujit : US268673 new email service level for 4hrs and 48 hrs
@Last Modified: Nandan S on 2023 Nov Release, US-2718628 Moved the code of this class to the B2C_CheckWhiteMailActivityAddressService.taskTriggerHelper to fix too many SOQL queries. 
**/

public with sharing  class B2C_ServiceLevelService{
    Public static String cseDescribe = Schema.getGlobalDescribe().get('Case').getDescribe().getKeyPrefix();
}