<!--
@Classname :       B2C_SymptomCodeCheckApp
@Description :     This App containes the lightning component : B2C_SymptomCodeChecComp
@Author:           Anjali Shukla
@Last Modified:    22/06/2017
-->

<aura:application access="GLOBAL" extends="force:slds">
    <aura:attribute name="caseId" type="String" default=""/>
    <aura:dependency resource="c:B2C_SymptomCodeCheckComp"/>
<c:B2C_SymptomCodeCheckComp caseId="{!v.caseId}"/>
</aura:application>