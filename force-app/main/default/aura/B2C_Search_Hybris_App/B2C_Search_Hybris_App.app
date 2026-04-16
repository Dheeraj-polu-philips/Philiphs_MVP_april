<!--
@Classname :       B2C_Search_Hybris_App
@Description :     This App containes the lightning component : B2C_Search_Hybris
@Author:           Isha Amoli
@Last Modified:    09/08/2017
-->

<aura:application access="GLOBAL" extends="force:slds">
     <aura:attribute name="caseId" type="String" default=""/>
     <aura:dependency resource="c:B2C_Search_Hybris"/>
     <c:B2C_Search_Hybris caseId="{!v.caseId}"/>
</aura:application>