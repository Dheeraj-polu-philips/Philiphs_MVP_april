/**

@Description :    This Class is combination of B2C_XC3Repairorder2shopsMmXC3Repairorder and B2C_XC4SFDCRepOrderToSAPRepOrd
                  This class is written to receive Data in CDM format related to Work Order and Replacement Order from Workshops, GCS
             	   and SAP FIL systems via ESB system.
				  	
@Author:           Anup Kulkarni
@modified on:    29-Nov-@021
**/

public class B2C_XC3Repairorder2shops_Mulesoft {

    public class WorkOrderWrapperObject_mulesoft{
		    public Header Header;
	        public Body Body;//body
	}
	
    public class Header {
		public String Type;	//json
		public String Resource;	//RepairOrder
		public String Source;	//philips-repair-order-api
		public String XCorrelationID;	//NA-IT-PHILIPS_DA-9382280-ORD-113-2436218
		public String CapabilityProvider;	//XC
		public String CapabilityConsumer;	//2436218
		public String capabilityConsumerTimestamp;	//202112220648291410
	}
	
    public class Body { 
        public ServiceWorkOrder ServiceWorkOrder;
    }
	public class ServiceWorkOrder {
		public String ServiceWorkOrderID;	//
		public String ServiceOrderDateTime;	//
		public String Status;	//
		public InstalledProduct InstalledProduct;
		public ServiceOrders[] ServiceOrders;
	}
	public class InstalledProduct {
		public String InstalledProductID;	//
		public String ProductName;	//
		public String ProductTypeNumber;	//
		public String ProductionCode;	//
		public String DealerProductNumber;	//
		public String NoSerialNumber;
		public String Color;	//
		public String ProductionDateTime;	//
		public String SalesDateTime;	//
		public String PurchaseDateTime;	//
		public String InstalledDateTime;	//
		public String LastUpdateDateTime;	//
		public String Status;	//
		public String FieldInstallationType;	//
		public String FieldInstallationExtensions;	//
		public String ManufacturerNumber;	//
		public String ManufacturerName;	//
		public String ManufacturerCountry;	//
		public String AssociatedWorkshopNumber;	//
		public String AcquisitionType;	//
		public ActivityLogs[] ActivityLogs;
		public SystemInfo[] SystemInfo;
		public String CashRegisterNumber;	//
		public String EAN;	//
		public String SlipDocNumber;	//
		public String Stockware;	//
		public String SupplierDeliveryNote;	//
		public String SupplierPurchaseCountry;	//
		public String SupplierPurchasePrice;	//
		public String SupplierPurchasePriceCurrency;	//
		public Location Location;
		public BusinessPartnerRoles[] BusinessPartnerRoles;
		public Warranty[] Warranty;
		public CatalogItems[] CatalogItems;
		public CasesReported[] CasesReported;
	}
	public class ActivityLogs {
		public String LogBookNumber;	//
		public String LogSeqNumber;	//
		public String MessageSeqNumber;	//
		public String QuantityChanges;	//
		public String CostCategory;	//
		public String MessageStatus;	//
		public String LogStatus;	//
		public String CommentExternal;	//
		public String CommentInternal;	//
		public String CreditDocumentNumber;	//
		public String ForwarderData;	//
		public String ActivityType;	//
		public String AssociatedFileNames;	//
	}
	public class SystemInfo {
		public String InstalledProductSerialNo;	//
		public String CreatedBy;	//
		public String IntegrationStatus;	//
		public String LastModifiedBy;	//
		public String DecisionIntegrationStatus;	//
		public String Transfer;	//
        public String InstalledProductId;
	}
	public class Location {
		public String LocationID;	//
		public String LocationNumber;	//
		public String LocationCode;	//
		public String Description;	//
		public Addresses[] Addresses;
		public ContactPoints[] ContactPoints;
		public String LocationType;	//
		public String AdditionalName;	//
		public String Title;	//
		public String ParentLocation;	//
		public String Status;	//
		public String CompanyCode;	//
		public String SalesOrganization;	//
		public ContactPersons[] ContactPersons;
		public AssociatedBusinessPartners[] AssociatedBusinessPartners;
	}
	public class Addresses {
		public String AddressId;	//
		public String AddressUse;	//
		public String Building;	//
		public String City;	//
		public String Country;	//
		public String EntityUniqueID;	//
		public String HouseNumber;	//0
		public String Language;	//
		public String POBox;	//
		public String POBoxCity;	//
		public String POBoxCountry;	//
		public String POBoxPostalCode;	//
		public String POBoxPostalCodeExtensions;	//
		public String POBoxRegion;	//
		public String Region;	//
		public String StreetAddressLine1;	//
		public String StreetAddressLine2;	//
		public String StreetAddressLine3;	//
		public String IsActive;
		public String IsDefault;
	}
	public class ContactPoints {
		public String ContactPointId;	//
		public String ContactPointSystem;	//
		public String ContactPointUse;	//
		public String Description;	//
		public String EntityUniqueID;	//
		public String Value;	//
		public String IsActive;
	}
	public class ContactPersons {
		public Addresses[] Addresses;
		public ContactPoints[] ContactPoints;
		public String EndDateTime;	//
		public String Jobtitle;	//
		public String BusinessCardJobTitle;	//
		public String BusinessCardJobTitleDescription;	//
		public String BusinessCardDepartmentName;	//
		public String SpecialityCode;	//
		public Role Role;
		public Identifiers[] Identifiers;
		public String PersonRoleID;	//
		public Group_x Group_x;
		public String StartDateTime;	//
		public Person Person;
		public UserCredentials UserCredentials;
	}
	public class Role {
		public String Code;	//
		public String Description;	//
		public String Name;	//
		public Organization_x Organization_x;
	}
	public class Organization_x {
		public String Category;	//
		public String Code;	//
		public String Description;	//
		public String Name;	//
		public String Number_x;	//0
		public String OrganizationID;	//
		public String Type;	//
	}
	public class Identifiers {
		public String Assigner;	//
		public String IdentifierID;	//
		public String IdentifierType;	//
		public String EntityUniqueID;	//
		public String System_x;	//
		public String Use;	//
		public String Value;	//
		public String IsActive;
		public String IsDefault;
		public String IsValidated;
	}
	public class Group_x {
		public String Code;	//
		public String Description;	//
		public String GroupID;	//
		public String Name;	//
		public Organization_x Organization_x;
	}
	public class Person {
		public String DateOfBirth;	//
		public String Gender;	//
		public String MartialStatus;	//
		public String PersonID;	//
		public Names[] Names;
		public String AssociatedPersonID;	//
		public personSkills[] personSkills;
		public String PersonalNumber;	//0
		public String PhotoUrl;	//
	}
	public class Names {
		public String EntityUniqueID;	//
		public String FirstName;	//
		public String LastName;	//
		public String NameID;	//
		public String Prefix;	//
		public String Suffix;	//
		public String IsActive;
	}
	public class personSkills {
		public String Description;	//
		public String Name;	//
		public String Code;	//
		public String LastUpdatedDateTime;	//
		public String SkillID;	//
	}
	public class UserCredentials {
		public String AuthenticationKey;	//
		public String EncryptedPassword;	//
		public String LastLoginDatetime;	//
		public String LastupdatedDateTime;	//
		public String PasswordExpiryDateTime;	//
		public String PersonalID;	//
		public String Username;	//
	}
	public class AssociatedBusinessPartners {
	    public String BPRoleID;	//B-9017645
		public String GRID;	//G-88989897
		public String Role;	//Bill-To
		public BusinessPartner BusinessPartner;
	}
	public class BusinessPartnerRoles {
		public String BPRoleID;	//
		public String GRID;	//
		public String Role;	//
		public BusinessPartner BusinessPartner;
	}
	public class BusinessPartner {
		public String AccountID;	//
		public Addresses[] Addresses;
		public String BPUniqueID;	//
		public BusinessPartnerTypes[] BusinessPartnerTypes;
		public BusinessPartnerSpeciality[] BusinessPartnerSpeciality;
		public BusinessPartnerExtensions[] BusinessPartnerExtensions;
		public ContactPoints[] ContactPoints;
		public String LanguageofCommunication;	//
		public Names[] Names;
		public Identifiers[] Identifiers;
	}
	public class BusinessPartnerTypes {
		public String BPTypeID;	//
		public String Type;	//
	}
	public class BusinessPartnerSpeciality {
		public String Name;	//
		public String Description;	//
		public String Url;	//
		public String Code;	//
		public String IsActive;
		public String IsValidated;
	}
	public class BusinessPartnerExtensions {
		public String Comment;	//
	}
	public class Warranty {
		public String InstalledProductID;	//
		public String WarrantyCardNumber;	//
		public String WarrantyDescription;	//
		public String WarrantyCardSeries;	//
		public String WarrantyType;	//
		public String IsAccessoriesCovered;
		public String Accessories;	//
		public String AccessoriesExtensions;	//
		public String SecondSerialNumber;	//
		public String ExtendedGuaranteeType;	//
		public String ExtendedGuaranteeNumber;	//
		public String ExtendedGuaranteeNumberDetails;	//
		public String ExpiryDateTime;	//
		public String LastUpdatedDateTime;	//
		public Attachments[] Attachments;
	}
	public class Attachments {
		public String AttachmentID;	//
		public String EntityUniqueID;	//
		public String Type;	//
		public String Language;	//
		public String MimeType;	//
		public String AlgorithmUsed;	//
		public String Data;	//
		public String Url;	//
		public String Size;	//0
		public String Hash;	//
		public String Title;	//
		public String Description;	//
		public String SequenceNumber;	//
		public String CreatedDateTime;	//
		public String LastUpdatedDateTime;	//
	}
	public class CatalogItems {
		public String CatalogItemID;	//
		public String ProductDescription;	//
		public String ProductCode;	//0
		public String Url;	//
		public String Family;	//
		public String Price;	//0
		public String Currency_x;	//
		public String Configurable;
		public ProductHierarchy ProductHierarchy;
	}
	public class ProductHierarchy {
		public String ProductCode;	//0
		public String Family;	//
		public String Group_x;	//
		public String IsContinuedOperations;
		public String OpCompany;	//
		public String BusinessSegment;	//
		public String ReportingSegment;	//
		public String BusinessCluster;	//
		public String Business;	//
		public String BusinessCategoryCluster;	//
		public String BusinessCategory;	//
		public String MRUCluster;	//
		public String MRU;	//
		public String MainArticleGroup;	//
		public String ArticleGroup;	//
		public String MaterialName;	//
	}
	public class CasesReported {
		public String CaseId;	//
		public String IncidentID;	//
		public String CaseNumber;	//
		public String CasePriority;	//
		public String LoggedByUser;	//
		public String LoggedByLocation;	//
		public String UserLanguage;	//
		public CaseStatus CaseStatus;
		public String VersionNumber;	//0
		public String LastUpdatedDateTime;	//
		public String CaseCreatedDateTime;	//
		public String CaseClosedDateTime;	//
		public String TechnicalReportNumber;	//0
		public Incidents[] Incidents;
		public CaseExtensions[] CaseExtensions;
        //Added by Saheli Pal (Li-on)
        public String Status;
        //END
	}
	public class CaseStatus {
		public String Code;	//
		public String Description;	//
	}
	public class Incidents {
		public String IncidentID;	//
		public String IncidentNumber;	//
		public String IncidentDescription;	//
		public String IncidentParentNumber;	//
		public String IncidentSeverity;	//
		public String IncidentType;	//
		public String IncidentDateTime;	//
		public String IncidentLocation;	//
		public String IncidentDetails;	//
		public String Status;	//
		public String LastUpdateDateTime;	//
		public String InitialFailure;	//
		public String ProductionFailure;	//
		public String ErrorSymptomCode;	//
		public String ErrorConditionCode;	//
		public String ErrorDescription;	//
		public String ErrorCode;	//
		public String IncidentSystem;	//
	}
	public class CaseExtensions {
		public String ConditionCode;	//
		public String Description;	//
		public String Extensions;	//
	}
	public class ServiceOrders {
		public String OrderID;	//
		public String LinkedOrderID;	//
		public String ServiceOrderType;	//
		public String OrderCreatedDateTime;	//
		public String OrderCreatedBy;	//
		public String Description;	//
		public String OrderNumber;	//
		public String LastUpdateDateTime;	//
		public String ServiceWorkOrderID;	//
		public String HandlingTypeCode;	//
		public String HandlingCustomerGroup;	//
		public String TypeOfAccounting;	//
		public String Currency_x;	//
		public String Status;	//
		public String ConditionCode;	//
		public String ExtendedCode;	//
		public String SectionCode;	//
		public String Details;	//
		public String ErrorCode;	//
		public RepairDetails RepairDetails;
		public SparePartDetails SparePartDetails;
		public ReplacementDetails ReplacementDetails;
		public ReturnDetails ReturnDetails;
		public ServiceOrderItems[] ServiceOrderItems;
		public Deliveries[] Deliveries;
		public Invoices[] Invoices;
		public Attachments[] Attachments;
		public BusinessPartnerRoles[] BusinessPartnerRoles;
		public AssociatedPersons[] AssociatedPersons;
	}
	public class RepairDetails {
		public String RepairFeeLimit;	//0
		public String RepairCode;	//
		public String RepairPrice;	//0
		public String RepairPriceConfirmed;	//0
		public String CustomerFixDateTime;	//
		public String Timeframe;	//
		public String PreferredAppointmentDateTime;	//
		public String PreferredAppointmentInfo;	//
		public String StartDateTime;	//
		public String EndDateTime;	//
		public String PreviousRepairNumber;	//0
		public String PreviousRepairDate;	//
		public String SoftwareVersionNew;	//
		public String SoftwareVersionPrevious;	//
		public String RepairOrigin;	//
		public String RepairOOWRequested;	//
	}
	public class SparePartDetails {
		public String MaterialCode;	//
		public String MaterialType;	//
		public String MaterialStatus;	//
		public String MaterialSubstitute;	//
		public String MaterialPrice;	//0
		public String PositionNumber;	//0
		public String ColourSelection;	//
		public String MainFlagIRIS;	//
		public String CounterEndBlack;	//
		public String CounterStartBlack;	//
		public String CounterStartColour;	//
		public String CatalogueItemID;	//
		public String PartDataBoardDescription;	//
		public String PartDataBoardID;	//
		public String PartDataNTFCode;	//
		public Location Location;
	}
	public class ReplacementDetails {
		public String DefectCode;	//0
		public String ReplaceReason;	//
		public String ReplacementDateTime;	//
		public String ReplacementType;	//
	}
	public class ReturnDetails {
		public String DefectCode;	//0
		public String ReturnReason;	//
		public String ReturnDateTime;	//
		public String ReturnType;	//
	}
	public class ServiceOrderItems {
		public String OrderItemID;	//
		public String OrderID;	//
		public String OrderItemCreatedDateTime;	//
		public String OrderItemType;	//
		public String OrderItemName;	//
		public String OrderItemNumber;	//
		public String ConfirmationStatus;	//
		public String PlantCode;	//
		public String StoreNumber;	//
		public CatalogItem CatalogItem;
		public String Currency_x;	//
		public String TargetQuantity;	//0
		public String TaxClassification;	//
		public String Taxes;	//0
		public String UnitsofMeasure;	//
		public String NetValue;	//0
		public String SoftwareVersion_Previous;	//
		public String SoftwareVersion_New;	//
		public String LastUpdateDateTime;	//
		public Attachments[] Attachments;
	}
	public class CatalogItem {
		public String CatalogItemID;	//
		public String ProductDescription;	//
		public String ProductCode;	//0
		public String Url;	//
		public String Family;	//
		public String Price;	//0
		public String Currency_x;	//
		public String Configurable;
		public ProductHierarchy ProductHierarchy;
	}
	public class Deliveries {
		public String DeliveryID;	//
		public String OrderID;	//
		public String DeliveryNumber;	//
		public String DeliveryDateTime;	//
		public String EstimatedDeliveryDateTime;	//
		public String Status;	//
		public String BillofLading;	//
		public String FromSourceID;	//
		public String ToDestinationID;	//
		public DeliveryItems[] DeliveryItems;
		public BusinessPartnerRoles[] BusinessPartnerRoles;
		public Attachments[] Attachments;
	}
	public class DeliveryItems {
		public String DeliveryItemID;	//
		public String DeliveryID;	//
		public String OrderItemID;	//
		public String DeliveryItemDateTime;	//
		public String EstimatedDateTime;	//
		public String Status;	//
		public String DeliveryType;	//
		public String DeliveryCost;	//0
		public String Taxes;	//0
		public String Currency_x;	//
		public String DeliveryQuantity;	//0
		public String CarrierCode;	//
		public Attachments[] Attachments;
		public Shipment Shipment;
	}
	public class Shipment {
		public String DeliveryItemID;	//
		public String OrderNumber;	//
		public String ShippingID;	//
		public String ShippingNumber;	//
		public String ShippingType;	//
		public String PackageContainertype;	//
		public String PackageNumber;	//
		public String PackagingDepot;	//
		public String InvoiceID;	//
		public String ShippingCharges;	//0
		public String Currency_x;	//
		public String HandlingType;	//
		public String ShippingOrderingDepot;	//
		public String ShippingReceivingDepot;	//
		public String ShippingParcelLabelNumber;	//
		public String Status;	//
		public String ShippingInformationLabelInfo;	//
		public String PackagingCountry;	//
		public String ReceivingCountry;	//
		public String PackagingCollectiveOrderNumber;	//
		public String PackageWeight;	//0
		public String PackageHeight;	//0
		public String PackageWidth;	//0
		public String PackageLength;	//0
		public String ShippingCancellationDigit;	//0
		public String ShippingDataPackagingCollectiveOrder;	//
		public String TransportParcelDataRecords;	//
		public PickUpDetails PickUpDetails;
		public DropDetails DropDetails;
		public Attachments[] Attachments;
	}
	public class PickUpDetails {
		public String PreferredPickupDateTime;	//
		public String OwnPickupParcelStation;	//
		public PickUpLocationDetails PickUpLocationDetails;
		public ReturnLocationDetails ReturnLocationDetails;
	}
	public class PickUpLocationDetails {
		public String LocationID;	//
		public String LocationNumber;	//
		public String LocationCode;	//
		public String Description;	//
		public String AddressID;	//
		public String ContactPointID;	//
		public String LocationType;	//
		public String AdditionalName;	//
		public String Title;	//
		public String ParentLocation;	//
	}
	public class ReturnLocationDetails {
		public String LocationID;	//
		public String LocationNumber;	//
		public String LocationCode;	//
		public String Description;	//
		public String AddressID;	//
		public String ContactPointID;	//
		public String LocationType;	//
		public String AdditionalName;	//
		public String Title;	//
		public String ParentLocation;	//
	}
	public class DropDetails {
		public String OrderNumber;	//
		public String AttachmentID;	//
		public String OwnDeliveryParcelStation;	//
		public String PreferredDeliveryDateTime;	//
		public DropLocationDetails DropLocationDetails;
	}
	public class DropLocationDetails {
		public String LocationID;	//
		public String LocationNumber;	//
		public String LocationCode;	//
		public String Description;	//
		public String AddressID;	//
		public String ContactPointID;	//
		public String LocationType;	//
		public String AdditionalName;	//
		public String Title;	//
		public String ParentLocation;	//
		public String CompanyCode;
	}
	public class Invoices {
		public String InvoiceID;	//
		public String OrderID;	//
		public String InvoiceNumber;	//
		public String InvoiceType;	//
		public String InvoiceDateTime;	//
		public String Status;	//
		public String BillingPersonal;	//
		public String BillingMethod;	//
		public String BillingPlanNumber;	//
		public String Currency_x;	//
		public String TotalDiscountValue;	//0
		public String TotalTaxes;	//0
		public String TotalInvoiceValue;	//0
		public String AdministrativeFee;	//0
		public String DeliveryID;	//
		public String ShippingID;	//
		public InvoiceItems[] InvoiceItems;
		public BusinessPartnerRoles[] BusinessPartnerRoles;
		public Attachments[] Attachments;
		public Claims[] Claims;
	}
	public class InvoiceItems {
		public String InvoiceItemID;	//
		public String InvoiceID;	//
		public String InvoiceItemCode;	//
		public String InvoiceItemStatus;	//
		public String OrderItemID;	//
		public String OrderValue;	//0
		public String DiscountValue;	//0
		public String Taxes;	//0
		public String Currency_x;	//
		public String DeliveryItemID;	//
		public String MaterialNumber;	//
		public ProfitCentre ProfitCentre;
		public Payment Payment;
		public Attachments[] Attachments;
		public String PaymentID;
	}
	public class ProfitCentre {
		public String ProfitCentreID;	//
		public String Name;	//
		public String Code;	//
		public String ControllingArea;	//
	}
	public class Payment {
		public String PaymentID;	//
		public String Type;	//
		public String Number_x;	//
		public String HolderName;	//
		public String IsDefault;
		public String BillingAddress;	//
		public String Country;	//
		public String Currency_x;	//
		public String ValidityStartDateTime;	//
		public String ValidityEndDateTime;	//
		public String ExpiryMonth;	//
		public String ExpiryYear;	//
		public String AuthorizationAmount;	//
		public String AuthorizationDateTime;	//
		public String AuthrorizationNumber;	//
		public String PaymentGatewayReponse;	//
		public String PaymentStatus;	//
		public String HandlingType;	//
		public String IdentificationCode;	//
		public String BankDetails;	//
		public String AdditionalCodes;	//
	}
	public class Claims {
		public String ClaimID;	//
		public String InvoiceID;	//
		public String Type;	//
		public String ClaimActivity;	//
		public String CaseID;	//
		public String InstalledProductID;	//
		public String IsSwap;
		public String SerialNumber;	//
		public String GuranteeCode;	//
		public String WarrantyCode;	//
		public String StockIndicator;
		public String Reason;	//
		public String InvoiceNumber;	//
		public String IncomingDateTime;	//
		public String OutgoingDateTime;	//
		public String ClaimedValue;	//0
		public String Taxes;	//0
		public String Currency_x;	//
		public String CountrySalesOrigin;	//
		public String SecondSerialNumber;	//
		public String AuthorizationNumber;	//
		public String Status;	//
		public String RelatedClaimIDNumber;	//
		public String RelatedCreditNoteIDNumber;	//
	}
	public class AssociatedPersons {
		public Addresses[] Addresses;
		public ContactPoints[] ContactPoints;
		public String EndDateTime;	//
		public String Jobtitle;	//
		public String BusinessCardJobTitle;	//
		public String BusinessCardJobTitleDescription;	//
		public String BusinessCardDepartmentName;	//
		public String SpecialityCode;	//
		public Role Role;
		public Identifiers[] Identifiers;
		public String PersonRoleID;	//
		public Group_x Group_x;
		public String StartDateTime;	//
		public Person Person;
		public UserCredentials UserCredentials;
	}
	public static WorkOrderWrapperObject_mulesoft parse(String json){
		return (WorkOrderWrapperObject_mulesoft) System.JSON.deserialize(json, WorkOrderWrapperObject_mulesoft.class);
	}
	
}