$PBExportHeader$uo_ext_security_interface_other.sru
$PBExportComments$External interface to Security APIs
forward
global type uo_ext_security_interface_other from nonvisualobject
end type
type s_novell_connect from structure within uo_ext_security_interface_other
end type
end forward

type s_novell_connect from structure
    unsignedinteger connid
    unsignedinteger connectflags
    unsignedinteger sessionid
    unsignedinteger connnumber
    character serveraddr[12]
    unsignedinteger servertype
    character servername[48]
    unsignedinteger clienttype
    character clientname[48]
end type

global type uo_ext_security_interface_other from nonvisualobject
end type
global uo_ext_security_interface_other uo_ext_security_interface_other

type prototypes
// Verify the password of a bindery object on the specified NetWare server
FUNCTION UINT NWVerifyObjectPassword(ULONG connHandle, STRING ObjectName, UINT ObjectType, STRING Password) LIBRARY "CALWIN32.DLL" alias for "NWVerifyObjectPassword;Ansi"

// Novell Directory Services Functions
FUNCTION LONG NWDSCreateContextHandle(REF UINT connHandle) LIBRARY "NETWIN32.DLL"
FUNCTION LONG NWDSFreeContext(UINT connHandle) LIBRARY "NETWIN32.DLL"
FUNCTION LONG NWDSMapIDToName(UINT contextHandle, ULONG connHandle, ULONG objID, REF STRING userName) LIBRARY "NETWIN32.DLL" alias for "NWDSMapIDToName;Ansi"
FUNCTION UINT NWDSVerifyObjectPassword(ULONG connHandle, ULONG optionsFlag, STRING ObjectName, STRING Password) LIBRARY "NETWIN32.DLL" alias for "NWDSVerifyObjectPassword;Ansi"

// Novell Client Connectivity Functions
// Retrieve the Primary Connection Reference for this user's logon.
FUNCTION LONG NWCCGetPrimConnRef(REF ULONG connRef) LIBRARY "CLXWIN32.DLL"
FUNCTION LONG NWCCScanConnRefs(REF ULONG scanIterator, REF ULONG connRef) LIBRARY "CLXWIN32.DLL"
FUNCTION LONG NWCCGetConnUserId(ULONG connRef, UINT infoType, UINT len, REF ULONG buffer) LIBRARY "CLXWIN32.DLL" ALIAS FOR "NWCCGetConnRefInfo"
FUNCTION LONG NWCCOpenConnByRef(ULONG connRef, UINT openState, UINT reserved, REF ULONG connHandle) LIBRARY "CLXWIN32.DLL"
FUNCTION LONG NWCCCloseConn(ULONG connHandle) LIBRARY "CLXWIN32.DLL"

// We must use this function instead of NWLogoutFromFileServer becaue this function does not need
// the user to have CONSOLE priviliges.
FUNCTION LONG NWCCSysCloseConnRef(ULONG connRef) LIBRARY "CLXWIN32.DLL"

//Get the user name
//AD CHANGE
FUNCTION LONG LogonUser( ref string lpszUsername, ref string lpszDomain, ref string lpszPassword,ulong dwLogonType, ulong dwLogonProvider, ref ulong phToken ) Library "Advapi32.dll" Alias For "LogonUserA;Ansi"
end prototypes

type variables
STRING is_AD
STRING is_domain
end variables

forward prototypes
public function integer fu_i_check_network_connection_w ()
public function integer fu_i_logout_w ()
public function string fu_s_retrieve_network_id_w ()
public function string fu_s_retrieve_network_id_ad ()
public function string fu_s_retrieve_network_id ()
public function integer fu_i_verify_network_password_w (string arg_s_user_id, string arg_s_password)
public function integer fu_i_verify_network_password_ad (string arg_s_user_id, string arg_s_password)
public function integer fu_i_verify_network_password (string arg_s_user_id, string arg_s_password)
public function integer fu_i_logout_ad ()
public function integer fu_i_logout ()
end prototypes

public function integer fu_i_check_network_connection_w ();////////////////////////////////////////////////////////////////////////////////
// This function will determine if a user is logged onto a Novell network.
// If the user is connected to the network, this will also set the
// instance variable that stores the user's Novell connection ID for
// other functions.
//
// Return:	0 - Success
//
// History
// -------
// 	Date		 		Initials		Description
// 	----------  --------    -----------------------------------------------------
///	04/12/06		KJA					TPR 37554 - only check for a novell connection 
//													when is_ad = 'N'
//
////////////////////////////////////////////////////////////////////////////////

// Allocate and initialize all local variables
ULONG		ll_ret_code		 		 	= 0
UINT		lul_context_handle
ULONG		lul_default_conn_id
INTEGER	li_network_up

// TPR 37554 - proceed only if a novell network
//
IF is_ad <> 'N' THEN
	RETURN 0
END IF

// Allocate a DS context structure/handle
ll_ret_code	= NWDSCreateContextHandle(lul_context_handle)
IF ll_ret_code <> 0 THEN
	RETURN -1
END IF

// Search for this workstation's primary connection reference
ll_ret_code	= NWCCGetPrimConnRef(lul_default_conn_id)
IF ll_ret_code <> 0 THEN
	li_network_up = -1
ELSE
	li_network_up = 0
END IF

// Cleanup the DS context structure/handle
ll_ret_code	= NWDSFreeContext(lul_context_handle)

// Return the Novell status code
RETURN li_network_up
end function

public function integer fu_i_logout_w ();////////////////////////////////////////////////////////////////////////////////
// Description:		 This function will logout every netware connection on the
//		 		 		 		 User's workstation.
//
//		 		 		 		 If we encounter an error during this processing, we will exit
//		 		 		 		 the function with the error code.
//
//		 		 		 		 Because NWLogoutFromFileServer requires a user to have CONSOLE
//		 		 		 		 privileges to execute, we use NWCCSysCloseConnRef which does
//		 		 		 		 require the user to have special privileges to execute.
//
// History
// -------
// Date		 		 		 Initials		 		 Description
// ----------  --------    -----------------------------------------------------
// 06/25/1997		   DAD		 		 		 Modification to work with Novell's 32-bit client
//		 		 		 		 		 		 		 		 		 connectivity changes.
////////////////////////////////////////////////////////////////////////////////

// Allocate and initialize all local variables
ULONG	 lul_ret_code
ULONG	 lul_scan_ret_code
ULONG	 lul_default_conn_id
ULONG	 lul_conn_ref
ULONG	 lul_scan_iterator
UINT	 lul_context_handle
ULONG	 lul_password_ret

lul_ret_code = NWDSCreateContextHandle(lul_context_handle)
IF lul_ret_code <> 0 THEN
	RETURN(lul_ret_code)
END IF

// Get connection references to each NetWare connection this workstation has opened.
// Initialize the scan iterator to 0
lul_scan_iterator	= 0
DO
	lul_scan_ret_code = NWCCScanConnRefs(lul_scan_iterator, lul_conn_ref)
		 		 		 		 		 		 		 		 		 		 		  
	// If we have a valid connection reference on this workstation, then close the connection
	// referenced by lul_conn_ref.
	//
	// As long as the lul_scan_ret_code = 0, then we have a valid connection reference to
	// close.
	IF lul_scan_ret_code = 0 THEN
		lul_ret_code = NWCCSysCloseConnRef(lul_conn_ref)
	END IF
LOOP WHILE lul_scan_ret_code = 0

lul_ret_code = NWDSFreeContext(lul_context_handle)

RETURN(lul_ret_code)
end function

public function string fu_s_retrieve_network_id_w ();////////////////////////////////////////////////////////////////////////////////
// Description:		 This function will return a user's network ID.
//		 		 		 		 		 		 Upon Netware errors that do not allow us to retrieve the
//		 		 		 		 		 		 USER ID this will return the empty string ("") back to the
//		 		 		 		 		 		 calling script.
//
// History
// -------
// Date		 		 		 Initials		 		 Description
// ----------  --------    -----------------------------------------------------
// 04/02/1996		  LSUN		 		 		 TPR4088 - Return the USER ID in Upper Case, since
//                         all Sybase IDs will be upper case.
// 06/25/1997		   DAD		 		 		 Modification to work with Novell's 32-bit client
//		 		 		 		 		 		 		 		 		 connectivity changes.
// 02/09/04      RFM       TPR 35059 - Added event logging to Novell ID
//                         acquisition logic to track login problems on
//                         specific machines
////////////////////////////////////////////////////////////////////////////////

// Allocate and initialize all local variables
ULONG		lul_ret_code		 		 	= 0
ULONG		lul_default_conn_ref
UINT		lul_context_handle
UINT		lui_user_id_info		 	= 6		 		 		 		// NWCC_USESR_ID    --> 0x0006
UINT		lui_user_id_info_len	= 4		 		 		 		// Length of 32 bit INTEGER - 4 bytes
ULONG		lul_user_id
ULONG		lul_conn_handle
STRING	ls_user_id		 		 		= Space(257)			// MAX_DN_CHARS + 1 --> 256 + 1
ULONG		ls_user_info
UINT		lui_reserved
UINT		lui_open_state		 		= 2		 		 		 		// NWCC_OPENED_UNLICENSED --> 0x0002
LONG		ll_name_pos_start
LONG		ll_name_pos_end

nvo_event_log lnv_log

// Create a context handle for this operation.
lul_ret_code = NWDSCreateContextHandle(lul_context_handle)
IF lul_ret_code <> 0 THEN
		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:of_s_retrieve_network_id" + "~n~r" + &
		                         "NetWare Function: NWDSCreateContextHandle" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
		                         "Unable to create a context handle.")
		 RETURN ""
END IF

// Get the primary connection refernence of this Workstation
lul_ret_code = NWCCGetPrimConnRef(lul_default_conn_ref)
IF lul_ret_code <> 0 THEN
   		 // TPR 35059
		 		 lnv_log.of_log_event(1, "Event:of_s_retrieve_network_id" + "~n~r" + &
		 		 		 		 		 		 		 		 "NetWare Function: NWCCGetPrimConnRef" + "~n~r" + &
		 		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code)+ "~n~r" + &
		 		                         "Non-zero return code when retrieving the primary connection reference for this workstation.")
		 		 // Free the DS context handle
		 lul_ret_code	= NWDSFreeContext(lul_context_handle)

		 RETURN ""
END IF

lul_ret_code = NWCCGetConnUserId(lul_default_conn_ref, lui_user_id_info, lui_user_id_info_len, lul_user_id)
IF lul_ret_code <> 0 THEN
  		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:of_s_retrieve_network_id" + "~n~r" + &
		 		 		 		 		 		 		 "NetWare Function: NWCCGetConnUserId" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code)+ "~n~r" + &
		                         "Non-zero return code when retrieving user-id info for this workstation.")
		 // Free the DS context handle
		 lul_ret_code	= NWDSFreeContext(lul_context_handle)

		 RETURN ""
END IF

lul_ret_code = NWCCOpenConnByRef(lul_default_conn_ref, lui_open_state, lui_reserved, lul_conn_handle)
IF lul_ret_code <> 0 THEN
   // TPR 35059
		 lnv_log.of_log_event(1, "Event:of_s_retrieve_network_id" + "~n~r" + &
		 		 		 		 		 		 		 "NetWare Function: NWCCOpenConnByRef" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code)+ "~n~r" + &
		                         "Non-zero return code when opening connection info for this workstation.")
		 // Free the DS context handle
		 lul_ret_code	= NWDSFreeContext(lul_context_handle)

		 RETURN ""
END IF

// Retrieve the USER ID from the object's fully qualified Novell name.
lul_ret_code = NWDSMapIDToName(lul_context_handle, lul_conn_handle, lul_user_id, ls_user_id)
IF lul_ret_code <> 0 THEN
   // TPR 35059
		 lnv_log.of_log_event(1, "Event:of_s_retrieve_network_id" + "~n~r" + &
		 		 		 		 		 		 		 "NetWare Function: NWDSMapIDToName" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code)+ "~n~r" + &
		                         "Non-zero return code when retrieving user id from fully qualified novell name.")
		 // Close the Opened connection
		 // Free the DS context handle
		 lul_ret_code	= NWCCCloseConn(lul_conn_handle)
		 lul_ret_code	= NWDSFreeContext(lul_context_handle)
		 
		 RETURN ""
ELSE
		 // Locate the Name identifier portion of the ls_user_id_string.
		 // It will be identified by "CN=XXXXXXXX" or "CN=XXXXXXXX."
		 ll_name_pos_start = Pos(ls_user_id, "CN=")
		 ll_name_pos_end	 = Pos(ls_user_id, ".", ll_name_pos_start)

		 IF ll_name_pos_end > 0 THEN
		 		 ls_user_id	= Mid(ls_user_id, ll_name_pos_start, ll_name_pos_end - ll_name_pos_start)
		 ELSE
		 		 ls_user_id	= Mid(ls_user_id, ll_name_pos_start)
		 END IF
		 
		 // Strip the "CN=" from the beginning of the returned USER ID string
		 fg_s_get_token(ls_user_id, "=")
END IF

// Close the Opened connection
lul_ret_code = NWCCCloseConn(lul_conn_handle)

// Free the DS context handle
lul_ret_code = NWDSFreeContext(lul_context_handle)

//Return the User's ID in UPPER CASE
Return Upper(Trim(ls_user_id))
end function

public function string fu_s_retrieve_network_id_ad ();////////////////////////////////////////////////////////////////////////////////
// This function will retrieve the user's name from active directory.
// First, it will retrieve the user's network id from the AD connection.
// Second, it will retrieve their name from LDAP, given the info from the AD connection
// other functions.
// Return:
//		 		 0 - Success
//
// History
// -------
// Date		 	Initials		Description
// ----------  --------    -----------------------------------------------------
// 06/25/1997	DAD		 	Modification to work with Novell's 32-bit client
//		 		 		 		 	connectivity changes.
//	04/12/06		KJA			TPR 37554 - Added code to locate the Name identifier 
//									portion of the ls_user_id_string
// 11/13/08    SF          TPR 39921, Comment out LDAP phone and email
////////////////////////////////////////////////////////////////////////////////

OLEObject  l_ole
INTEGER li_rc
STRING  ls_forestDNSName, ls_pdcr, ls_schema
STRING  ls_pwd, ls_dept, ls_email, ls_telephone
STRING  ls_domain, ls_user, ls_site, ls_computername, ls_shortname, ls_password
STRING	ls_user_id, ls_log_id
LONG		ll_name_pos_start, ll_name_pos_end

// Create an ole object to connect with Active Directory
// It will retrieve the user ID, and other info associated
// with this connection.
l_ole = CREATE OLEObject
li_rc = l_ole.ConnectToNewObject("ADSystemInfo")

// Check return from connect, if bad then return ''
IF li_rc = 0 THEN 
	ls_computername  = l_ole.computername
	ls_shortname 		 = l_ole.DomainShortName
	ls_site 				 = l_ole.sitename
	ls_user 				 = l_ole.username
	is_domain 			 = l_ole.domaindnsname
	ls_forestDNSName = l_ole.forestdnsname
	ls_pdcr 				 = l_ole.pdcroleowner
	ls_schema 			 = l_ole.schemaroleowner
END IF
		 
//Disconnect and destroy the object
l_ole.DisConnectObject()
DESTROY l_ole 

IF li_rc <> 0 THEN RETURN ''

// TPR 37554 {start}
// Locate the Name identifier portion of the ls_user_id_string.
// It will be identified by "CN=XXXXXXXX" or "CN=XXXXXXXX,"
ls_user_id = ls_user

ll_name_pos_start = Pos(ls_user_id, "CN=")
ll_name_pos_end		= Pos(ls_user_id, ",", ll_name_pos_start)

IF ll_name_pos_end > 0 THEN
	ls_user_id = Mid(ls_user_id, ll_name_pos_start, ll_name_pos_end - ll_name_pos_start)
ELSE
	ls_user_id = Mid(ls_user_id, ll_name_pos_start)
END IF

// Strip the "CN=" from the beginning of the returned USER ID string
//
fg_s_get_token(ls_user_id, "=")
ls_log_id = ls_user_id
//
// TPR 37554 {end}

// Create another OLE object to connect to LDAP,
// This will retrieve the users full name.
OLEObject l_ole2

l_ole2 = CREATE OLEObject
li_rc = l_ole2.ConnectToObject("LDAP://" + ls_user)

IF li_rc = 0 THEN
  ls_dept 				= l_ole2.department
  ls_user 				= l_ole2.FullName
  ls_computername = l_ole2.name
  //TPR 39921, ls_telephone = l_ole2.telephonenumber
  //TPR 39921, ls_email 	 = l_ole2.emailaddress
END IF

l_ole2.DisConnectObject()
DESTROY l_ole2 

IF li_rc = 0 THEN 
	RETURN ls_log_id
ELSE
	RETURN ''
END IF
end function

public function string fu_s_retrieve_network_id ();////////////////////////////////////////////////////////////////////////////////
// Wrapper function for retrieve network id.
//
// History
// -------
// Date		 		 Initials		Description
// ----------  --------   -----------------------------------------------------
//
////////////////////////////////////////////////////////////////////////////////
STRING 	ls_id

// get the user information for the appropriate network
//
IF is_ad = 'N' THEN
 	ls_id = fu_s_retrieve_network_id_w()
ELSE
	ls_id = fu_s_retrieve_network_id_ad()
END IF
		 
RETURN ls_id		// blank = not found
end function

public function integer fu_i_verify_network_password_w (string arg_s_user_id, string arg_s_password);////////////////////////////////////////////////////////////////////////////////
// This function will verify a user's Novell password.
// It uses the Novell API to do this.
// Return:
//		 		 0		 - Success
//		 		 -1		 - Invalid Password
//		 		 -2 - Netware Error
//
// History
// -------
// Date		 		 Initials		 	Description
// ----------  --------    	-----------------------------------------------------
// 06/25/1997		DAD		 			Modification to work with Novell's 32-bit client
//		 		 		 		 		 		 		 		 		 connectivity changes.
// 02/09/2004   RFM       	TPR 35059 - add event view logging to Novell failures
// 06/26/06			KJA					TPR 37930 - replace fuction with messagebox for bscan/qai
////////////////////////////////////////////////////////////////////////////////

// Allocate and initialize all local variables
UINT	lui_object_type	= 256 // This stands for NetWare OT_USER - 0x0100
UINT	lui_ret_code
ULONG	lul_ret_code		= 0
ULONG	lul_default_conn_id
ULONG	lul_scan_iterator
UINT	lul_context_handle
ULONG	lul_user_id
ULONG	lul_conn_handle
UINT	lui_reserved
ULONG	lul_password_ret
INT		li_password_ret

nvo_event_log lnv_log

// Create a DS context handle for Netware operations.
lul_ret_code = NWDSCreateContextHandle(lul_context_handle)
IF lul_ret_code <> 0 THEN
		 // TPR 35059
		 Messagebox("Network error detected:", "Please contact your system administrator!" + String(lul_ret_code))
		 lnv_log.of_log_event(1, "Event:fu_i_verify_network_password" + "~n~r" + &
		                         "NetWare Function: NWDSCreateContextHandle" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
		                         "Unable to create a DS context handle for Netware operations.")
		 Return(-2)
END IF

// Retrieve this workstation's primary connection refernce
lul_ret_code = NWCCGetPrimConnRef(lul_default_conn_id)
IF lul_ret_code <> 0 THEN
		 Messagebox("Network error detected:", "Please contact your system administrator!" + String(lul_ret_code))

		 // Free the DS conext handle allocated earlier before exiting with an error.
		 lul_ret_code = NWDSFreeContext(lul_context_handle)
		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:fu_i_verify_network_password" + "~n~r" + &
		                         "NetWare Function: NWCCGetPrimConnRef" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
		                         "Unable to retrieve this workstation's primary connection reference.")
		 RETURN(-2)
END IF

// Open a connnection to the Netware server for work
lul_ret_code = NWCCOpenConnByRef(lul_default_conn_id, 2, lui_reserved, lul_conn_handle)
IF lul_ret_code <> 0 THEN
		 Messagebox("Network error detected:", "Please contact your system administrator!" + String(lul_ret_code))

		 // Free the DS conext handle allocated earlier before exiting with an error.
		 lul_ret_code		 = NWDSFreeContext(lul_context_handle)
		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:fu_i_verify_network_password" + "~n~r" + &
		                         "NetWare Function: NWCCOpenConnByRef" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
		                         "Unable to ppen a connnection to the Netware server for work.")
		 RETURN(-2)
END IF

// Verify the supplied USER ID and PASSWORD
// 1.  A -669 return code denotes an invalid password for this user's ID
// 2.  The second parameter to NWDSVerifyObjectPassword is reserved and should be set to zero (0),
//     according to Netware SDK help.
// 3.  Based upon the return code from NWDSVerifyObjectPassword, we have an error, a valid password,
//     or an invalid password.  Close all connections before reporting an error, invalid password,
//     or a successful password.
li_password_ret	= NWDSVerifyObjectPassword(lul_context_handle, 0, arg_s_user_id, arg_s_password)

// Close the previouslyOpened Network connection
lul_ret_code = NWCCCloseConn(lul_conn_handle)
IF lul_ret_code <> 0 THEN
		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:fu_i_verify_network_password" + "~n~r" + &
                   		       "NetWare Function: NWCCCloseConn" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
                       		 	 "Unable to close a connection on to the Netware server.")
		 RETURN(-2)
END IF

// Free the DS conext handle allocated earlier
lul_ret_code = NWDSFreeContext(lul_context_handle)
IF lul_ret_code <> 0 THEN
		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:fu_i_verify_network_password" + "~n~r" + &
                   		       "NetWare Function: NWDSFreeContext" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
                       		 	 "Unable to free the DS conext handle allocated earlier.")
		 RETURN(-2)
END IF

// No NetWare Error, so return a SUCCESS or FAILURE based upon the USER's entered PASSWORD
// Return Code = -669 -> ERR_FAILED_AUTHENTICATION		  - Passed in a bad password.
//               -669 -> ERR_INVALID_CONTEXT        - Passed in a bad password.
// Return Code = -197 -> DSERR_LOGIN_LOCKOUT        - Attempt to log in after the system had locked the account
//                                                    because of intruder detection.
IF li_password_ret = 0 THEN
		 RETURN(0)
ELSEIF li_password_ret = -669 THEN
		 // We have an invalid password entered, return an error code denoting this.
		 RETURN(-1)
ELSEIF li_password_ret = -197 THEN
		 // The user has entered an invalid password too many times and has locked the NetWare account via intruder
		 // detect; therefore, return an error code denoting this.
		 RETURN(-3)
ELSE
		 // Rogue netware error encountered while attempting to validate a user's entered password.
		 Messagebox("Network error detected:", "Please contact your system administrator!" + String(lul_ret_code))
		 // TPR 35059
		 lnv_log.of_log_event(1, "Event:fu_i_verify_network_password" + "~n~r" + &
                   		       "NetWare Function: NWDSVerifyObjectPassword" + "~n~r" + &
		 		 		 		 		 		 		 "Error Code: " + string(lul_ret_code) + "~n~r" + &
                       		 	 "Error encountered verifying the user's password.")

		 RETURN(-2)
END IF
end function

public function integer fu_i_verify_network_password_ad (string arg_s_user_id, string arg_s_password);////////////////////////////////////////////////////////////////////////////////
// This function will validate a user's password and user id
//		 		 0 - Success
//
// History
// -------
// Date		 		 		 Initials		 		 Description
// ----------  --------    -----------------------------------------------------
//             RFM 
//
////////////////////////////////////////////////////////////////////////////////

Constant Integer LOGON32_PROVIDER_DEFAULT  	= 0
Constant Integer LOGON32_PROVIDER_WINNT35  	= 1
Constant Integer LOGON32_LOGON_INTERACTIVE 	= 2
Constant Integer LOGON32_LOGON_NETWORK 		 	= 3
Constant Integer LOGON32_LOGON_BATCH 			 	= 4
Constant Integer LOGON32_LOGON_SERVICE 		 	= 5 

long 		ll_Return
String 	lpszUsername
String 	lpszDomain
String 	lpszPassword
ULong   dwLogonType
ULong   dwLogonProvider
ULong   phToken

lpszUsername = lower(arg_s_user_id)  	//Actual login id is used during testing
lpszDomain   = is_domain  		 		 		//Actual Domain id is used during testing
lpszPassword = lower(arg_s_password) 	//Actual password is used during testing

// dwLogonType  		= LOGON32_LOGON_NETWORK
dwLogonType  		= LOGON32_LOGON_INTERACTIVE
dwLogonProvider = LOGON32_PROVIDER_DEFAULT 

ll_Return = LogonUser(lpszUsername, lpszDomain, lpszPassword, dwLogonType, dwLogonProvider,  phToken)

// the return from LogonUser is 0 for bad userid, pwd, 1 if success, 
// the return is opposite of what is used
// in the equivalent function for Novell

IF ll_return = 0 THEN
	RETURN 1
ELSE
	RETURN 0
END IF


end function

public function integer fu_i_verify_network_password (string arg_s_user_id, string arg_s_password);////////////////////////////////////////////////////////////////////////////////
// Wrapper function for verify password.
//		 		 0 - Success
//
// History
// -------
// Date		 		 		 Initials		 		 Description
// ----------  --------    -----------------------------------------------------
// 06/25/1997		   DAD		 		 		 Modification to work with Novell's 32-bit client
//		 		 		 		 		 		 		 		 		 connectivity changes.
////////////////////////////////////////////////////////////////////////////////

INTEGER li_rc

IF is_AD = 'N' THEN
  li_rc = fu_i_verify_network_password_w(arg_s_user_id, arg_s_password)
ELSE
	li_rc = fu_i_verify_network_password_ad(arg_s_user_id, arg_s_password)
END IF
		 
RETURN li_rc
end function

public function integer fu_i_logout_ad ();RETURN 1
end function

public function integer fu_i_logout ();////////////////////////////////////////////////////////////////////////////////
// Wrapper function for logout.  The ad function is just a stub.
//		 		 0 - Success
//
// History
// -------
// Date		 		 		 Initials		 		 Description
// ----------  --------    -----------------------------------------------------
// 06/25/1997		   DAD		 		 		 Modification to work with Novell's 32-bit client
//		 		 		 		 		 		 		 		 		 connectivity changes.
////////////////////////////////////////////////////////////////////////////////


INTEGER li_rc

IF is_AD = 'N' THEN
  li_rc = fu_i_logout_w()
ELSE
	li_rc = fu_i_logout_ad()
END IF

RETURN li_rc
end function

on uo_ext_security_interface_other.create
call super::create
TriggerEvent( this, "constructor" )
end on

on uo_ext_security_interface_other.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

event constructor;/////////////////////////////////////////////////////////////////////////
//
//  Revision History:
//
//  Date     Initials   Description
// --------  --------  	----------------------------------------------
// 04/13/06		KJA		TPR 37554 - Check the Windows registry to determine if 
//								the PC is using Novell or Active Directory
// 02/06/08    KJA      TPR 39593 - Remove references to Novell now that 
//                      Dominion is on Active Directory. 
/////////////////////////////////////////////////////////////////////////

// TPR 39593 - start
//STRING  ls_registry_key, ls_registry_value
//INTEGER li_ret_code
//
// If a PC is in the domain, the GinaDLL key  will show MSGINA; 
// or on a laptop with wireless activated, C:\WINNT\system32\BCMLogon.dll
//
// If the registry key reflects NWGINA, Novell is the primary login for this PC.
// This can only be the case on a PC, and most likely a user, that has not been 
// migrated to the Active Directory domain.
//
//ls_registry_key = "HKEY_LOCAL_MACHINE\Software\Microsoft\Windows NT\CurrentVersion\Winlogon"
//li_ret_code     = RegistryGet(ls_registry_key, "GinaDLL", ls_registry_value)
//
//IF li_ret_code <> 1 THEN
//	MessageBox("CSR Desktop", "Error accessing Windows registry.")
//END IF
//
// If 'NWGINA' Novell network, use novell security
//
//IF ls_registry_value = 'NWGINA' THEN
//	is_ad = 'N'
//ELSE
	is_ad = 'Y'
//END IF
// TPR 39593 - end



end event

