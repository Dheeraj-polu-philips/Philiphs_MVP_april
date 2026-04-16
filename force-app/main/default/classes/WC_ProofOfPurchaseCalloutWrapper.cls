/*===================================================================================
* Class :           WC_ProofOfPurchaseCalloutWrapper
* Author :          Navdeep Pundeer
* Version :         1.0
* Description :     wrapper class for WC_ProofOfPurchaseCallout class
* Created Date :    26 March 2025
* Iteration :       1
* Date Modified            Modified By             Description of the update
________________________________________________________________________________
  25 April 2025               LTIMindtree           Second version (MVP 1.0)
==================================================================================*/
public without sharing class WC_ProofOfPurchaseCalloutWrapper {

	public cls_errorInfo errorInfo;
	public cls_Header Header;
	public cls_status status;
	public cls_consumer consumer;
	public cls_assets assets;
	class cls_errorInfo {
	}
	public class cls_Header {
		public String capabilityConsumer;	
		public String capabilityProvider;	
		public String X_Correlation_ID;
		public String capabilityConsumerTimestamp;	
	}
	public class cls_status {
		public String code;	
		public Integer count;	
		public String description;	
	}
	public class cls_consumer {
		public String uuid;	
		public String lastModifiedSource;	
		public String created;	
		public String lastUpdated;	
		public String lastLogin;	
		public String email;	
		public String emailVerified;	
		public boolean receiveMarketingEmail;
		public boolean termsAndConditionsAcceptance;
		public boolean olderThanAgeLimit;
		public String nickName;	
		public String displayName;	
		public String salutation;	
		public String givenName;	
		public String middleName;	
		public String familyName;	
		public cls_familyId familyId;
		public boolean maritalStatus;
		public String weddingDate;	
		public String preferredLanguage;	
		public cls_address[] address;
		public cls_contactpoint[] contactpoint;
	}
	public class cls_familyId {
	}
	public class cls_address {
		public String AddressId;	
		public String streetAdressLine1;	
		public String streetAdressLine2;	
		public String streetAdressLine3;	
		public String houseNo;	
		public String region;	
		public String country;	
		public String poBox;	
		public String city;	
		public String POBoxPostalCode;	
		public String type;	
	}
	public class cls_contactpoint {
		public String contactPointSystem;	
		public String use;	
		public String value;	
		public boolean isActive;
	}
	public class cls_assets {
		public String userUuid;	
		public cls_asset[] asset;
	}
	public class cls_asset {
		public String contractNumber;	
		public String created;	
		public String deviceId;	
		public String deviceName;	
		public boolean extendedWarranty;
		public boolean isGenerations;
		public boolean isPrimaryUser;
		public String lastSolicitDate;	
		public String lastUpdated;	
		public String productCatalogLocaleId;	
		public String productModelNumber;	
		public String productRegistrationID;	
		public String productSerialNumber;	
		public String purchaseDate;	
		public String purchasePlace;	
		public String registrationChannel;	
		public String registrationDate;	
		public boolean slashWinCompetition;
		public String uuid;	
		public Integer warrantyInMonths;
		public cls_documents documents;
	}
	public class cls_documents {
		public cls_document[] document;
	}
	public class cls_document {
		public String createdTime;	
		public String type;	
		public String name;	
		public Integer size;	
		public String id;	
		public String lastModifiedTime;	
		public String url;	
		public cls_identifier[] identifier;
	}
	public class cls_identifier {
		public String key;	
		public String value;	
	}
	
}