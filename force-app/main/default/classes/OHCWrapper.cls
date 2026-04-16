public class OHCWrapper {
	public XC_Case XC_Case;
	public class XC_Case {
		public String Operation;	//CREATE
		public String CaseId;	//
		public String IncidentID;	//
		public String CaseNumber;	//
		public String CasePriority;	//
		public String LoggedByUser;	//
		public String LoggedByLocation;	//
		public String UserLanguage;	//
		public String RecordTypeId;	//
		public String RecordDescription;	//
        public String TrackingLinkUS;
        public String TrackingNumber;
		public String CaseOrigin;	//Sedgwick
		public String CaseDomain;	//CARE
        public boolean GoodFaithEffort;
        public boolean CloseGoodFaithEffort;
		public CaseStatus CaseStatus;
		public CaseReason CaseReason;
		public CaseType CaseType;
		public Asset Asset;
		public Account Account;
		public Integer VersionNumber;	//0
		public String LastUpdatedDateTime;	//
		public String CaseCreatedDateTime;	//
		public String CaseClosedDateTime;	//
		public Integer TechnicalReportNumber;	//0
		public Incidents[] Incidents;
		public CaseExtensions[] CaseExtensions;
		public CaseSymptoms[] CaseSymptoms;
        public CaseComments[] CaseComments;
        //Sayali US 2413751 : START
        public String Subject;
        public String Description;
        public boolean AttachmentAvailableInSourceCode;
        Public goodFaithEffortTask goodFaithEffortTask;
        //Sayali  US 2413751 : END
	}
    //Sayali US 2413751 : START
    Public class goodFaithEffortTask{
        public String MethodOfContact;
        public String ProductReturnExpected;
        public String ClosedTaskSubject;
       // public String ConsumerName;
    }
    //Sayali US 2413751 : END
	public class CaseStatus {
		public String Code;	//
		public String Description;	//
	}
	public class CaseReason {
		public String Code;	//
		public String Description;	//Device related
	}
	public class CaseType {
		public String Code;	//
		public String Description;	//SAFETY ISSUE
	}
	public class Asset {
		public String AssetID;	//
		public String Name;	//
		public String Contact;	//
		public String SerialNumber;	//123456
		public String Description;	//
		public String Status;	//
		public String ProductCode;	//
		public String ProductID;	//01t5I000000P6kaQAC
		public String Price;	//
		public Integer Quantity;	//0
		public String InstalledDate;	//
		public String PurchaseDate;	//
		public String UsuageEndDate;	//
		public String LastViewedDate;	//
        public String PrdCountryCode; // 
	}
	public class Account {
		public String AccountID;	//
		public String LastName;	//SW_1234
		public String Name;	//
		public String Type;	//
		public String Description;	//
		public String Division;	//
		public String CreatedDate;	//
        public String personOtherCountry;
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
	public class CaseSymptoms {
		public String CaseSymptonID;	//a3F1q000000AngzEAC
		public String SymptomCode;	//
		public String Description;	//
		public String Extensions;	//
		public String SymptomIndicator;	//
		public boolean IsSymptomCodeRequired;
		public boolean IsQRSymptomCode;
		public String QRSymptomCode;	//E10-010107
	}
    public class CaseComments {
        public string CommentBody;
    }
}