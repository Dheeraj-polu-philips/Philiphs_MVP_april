console.log("Inside styleScriptFile");
(function (){
	var bodyTab = document.getElementsByTagName("body")[0];
	var att = document.createAttribute("onscroll");
	att.value = "funScroll()";
	bodyTab.setAttributeNode(att);
	//document.getElementsByTagName("body")[0].onscroll = function() {funScroll()};
})();
function funScroll(){
	var scrollTopVal=document.documentElement.scrollTop;
	//console.log(scrollTopVal);
	var headerId = document.getElementById("headerJsId");
	

	if(scrollTopVal>0){
		headerId.classList.add("fixedHeader");
	}
	else{
		headerId.classList.remove("fixedHeader");
	}	
}