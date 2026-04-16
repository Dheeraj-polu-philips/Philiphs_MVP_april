global class B2C_WorkOrderClassNew implements Queueable, Database.AllowsCallouts {
	private B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInformation;
    
    global B2C_WorkOrderClassNew(B2C_WorkOrderClass.WorkOrderWrapperObject workOrderInformation) {
        this.workOrderInformation = workOrderInformation;
    }
    
    global void execute(QueueableContext context) {
        B2C_WorkOrderClass.upsertWorkOrderInformation(WorkOrderInformation);
    }
}