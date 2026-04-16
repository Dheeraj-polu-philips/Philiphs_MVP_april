({
    handleClick : function(component, event, helper) {
        helper.insertCampaign(component,event,helper);
    },
    doInit : function(component, event, helper){   
        helper.fetchAllOptions(component, event, helper);
        helper.fetchCamapignCategory(component,event,helper);
    },
    handleCountryOnChange : function(component,event,helper){
        helper.loadVouchers(component,event,helper);
    },
    voucherDateChange :function(component,event,helper){
    	helper.handleVoucherDateChange(component,event,helper);
	},
    campaignCategoryChange :function(component,event,helper){
        helper.otherCategorySelected(component,event,helper);
    },
    searchField : function(component, event, helper){
        helper.searchCTN(component,event,helper);
    },
    setSelectedRecord : function(component, event, helper){
        helper.setSelectedCTN(component,event,helper);
    }, 
    resetData : function(component, event, helper){
        helper.resetCTNData(component, event, helper);
    },
    searchFieldSubCat : function(component, event, helper){
        helper.searchSubCategory(component,event,helper);
    },
    setSelectedRecordSubCat : function(component, event, helper){
        helper.setSelectedSubCat(component,event,helper);
    }, 
    resetDataSubCat : function(component, event, helper) {
        helper.resetSubCategoryData(component, event, helper);
    },
    calculateRemainingLenName:function(component,event,helper){
        helper.calculateNameLength(component,event,helper);
    },
    calculateRemainingLenDescription:function(component,event,helper){
        helper.calculateDescriptionLength(component,event,helper);
    }
    
})