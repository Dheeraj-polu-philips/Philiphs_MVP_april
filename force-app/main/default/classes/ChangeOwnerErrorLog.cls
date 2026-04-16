public Class ChangeOwnerErrorLog
{
    String KAId;
    String errorMsg;
    String errorDetails;
    public ChangeOwnerErrorLog (String kid,String emsg,String edet)
    {
        KAId = kid;
        errorMsg = emsg;
        errorDetails = edet;
    }
}