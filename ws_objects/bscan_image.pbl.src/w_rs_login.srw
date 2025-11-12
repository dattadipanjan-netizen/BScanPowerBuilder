$PBExportHeader$w_rs_login.srw
forward
global type w_rs_login from w_response
end type
type st_1 from statictext within w_rs_login
end type
type dw_1 from datawindow within w_rs_login
end type
type st_environment from statictext within w_rs_login
end type
type cb_cancel from u_cb within w_rs_login
end type
type cb_ok from u_cb within w_rs_login
end type
type st_welcome from u_st within w_rs_login
end type
type st_user_name from u_st within w_rs_login
end type
type st_text_2 from u_st within w_rs_login
end type
type st_text_1 from u_st within w_rs_login
end type
type p_logo from u_p within w_rs_login
end type
end forward

global type w_rs_login from w_response
integer x = 214
integer y = 221
integer width = 1751
integer height = 1740
string title = "CCS BScan (Batch Scan) Login"
boolean controlmenu = false
event ue_ok ( )
event ue_close ( )
st_1 st_1
dw_1 dw_1
st_environment st_environment
cb_cancel cb_cancel
cb_ok cb_ok
st_welcome st_welcome
st_user_name st_user_name
st_text_2 st_text_2
st_text_1 st_text_1
p_logo p_logo
end type
global w_rs_login w_rs_login

type prototypes
FUNCTION BOOLEAN GetUserNameA (REF STRING NAME, REF ULONG LEN) library "ADVAPI32.DLL" alias for "GetUserNameA;Ansi"
end prototypes

type variables
STRING    is_user_id, is_powerID, is_enterpriseID
DATASTORE idw_csr_user_security_cat
boolean ib_logonAsPowerUser

end variables

forward prototypes
public function string fw_get_userid ()
end prototypes

event ue_ok();/************************************************************************************
*																												*
*	Date			Init	TPR	Description																*
*	--------		----	-----	--------------------------------------------------------	*
*	01/01/05		RFM	37010	Initial Deployment													*
*	06/20/07		SF		39058	Correct login for QA environment									*
*	02/27/08		KJA	39656	Logic to retrieve the user's security categories and		*
*									test for security access to the application					*
*	11/24/08		KJA	40422	Logic to check for an alternate server when there is a	*
*									failure connecting to the primary server						*
*	12/15/2015	SF		44953	Update passwords														*
*  01/11/2016	RCB	44976	Terminate the application if the Power ID does not	match	*
*									the user currently logged on to Windows.						*
*	03/30/2016	SF		44953	Update Production Password 2016									*
*	04/11/2017	SF		45472	Update Production Password 2017									*
*	04/18/2018	SF		46286	Update Production Password 2018									*
*	02/25/2019	RCB	46551	Use the global passwords to connect to Sybase.			
*   04/01/2021 SBW  TPR 47391 - For d_csr_user_security_cat_other, replace SQLCA with gnv_tr_db2
*   07/13/2021 DTB   TPR 47353 -- Fixed poweruser
*   08/17/2021  DBE  TPR 47467 EOG-3345.2 - Fix - Bscan (populate oper id, remove msg)
*   01/27/2023  DBE  TPR 47823 CWR4033, Update missing security msg in Bscan
*************************************************************************************
*	Comments																									*
*																												*
*																												*
************************************************************************************/

//if is_user_id <> '' then we can make the database connections
// if any of the connections fail, then let the user know,
// destroy any good connections, and exit the application.

Long	 ll_rc, ll
String ls_environment
String ls_generic_user, ls_first_name
string ls_nonprod_password, ls_password,  ls_nonProd_Password_DB2, ls_password_DB2//TPR 47391
datastore lds_csr_full_logon_name

cb_ok.Enabled = FALSE

IF is_user_id = "" THEN
  // message box goes here
  HALT CLOSE
END IF
ls_environment = ProfileString(gnv_app.of_GetUserIniFile(), "REGION","Default","DEVL")
//TPR 47391 04/01/2021 Suresh W - Exit if the csruser.ini file is empty
IF ls_environment = "" THEN
	MessageBox ("Error", "Unable to find csruser.ini file")  //TPR 39058
	HALT CLOSE
END IF

//TPR 47391 04/01/2021 Suresh W - Set the gs_region to current environment
gs_region = ls_environment

// RCB Begins, 02/25/2019 (TPR 46551)
ls_nonprod_password = gs_passwordSybaseNonProd
ls_password = gs_passwordSybaseProd
// RCB Ends, 02/25/2019

fg_setuserpassword(ls_environment) //DUTAD3

// TPR 47391 03/16/2021 Suresh W - Get DB2 passwords
ls_nonProd_Password_DB2 = gs_passwordDB2NonProd
ls_password_DB2 = gs_passwordDB2Prod

choose case ls_environment
	case 'DEVL', 'TEST', 'REG', 'UA', 'INST', 'SIT'
//		ls_password = ls_nonprod_password	
		ls_password_db2 = ls_nonprod_password_DB2	//TPR  45472
end choose
// TPR 47391 03/16/2021 Suresh W - Create gnv_tr_db2
	gnv_tr_db2 = CREATE nvo_tr_db2
	gnv_tr_db2.of_setUserID()
	gnv_tr_db2.of_connect(gnv_tr_db2.of_getUserID(), ls_password_DB2)
//gnv_tr_db2.of_connect(gs_user_id, ls_password_DB2)
	
	IF NOT gnv_tr_db2.of_isConnected() THEN
		CloseWithReturn(This, '')
		RETURN
	END IF

//TPR  44953
choose case ls_environment
	case 'DEVL', 'TEST', 'REG', 'UA', 'INST', 'SIT'
		ls_password_db2 = ls_nonprod_password_DB2	//TPR  45472
	//	ls_password_db2 = 'GB2D9$L1'	 commented by sengups1 (suman sengupta) 27/08/2025
end choose

//TPR39085, ls_generic_user =  ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"GenericID"," ")
//TPR39085, IF ls_generic_user <> "" THEN
//TPR39085, 	is_user_id = Trim(ls_generic_user) + Left(is_user_id, 1) //TPR39058
//TPR39085, 	gnv_app.of_SetUserID(is_user_id)
//TPR39085, END IF

// Setup gnv_tr_db2 transaction
gnv_tr_db2.DBMS 			  = ProfileString(gnv_app.of_GetAppIniFile(), "Database","DBMS"," ")
gnv_tr_db2.ServerName	= ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppServer"," ")
gnv_tr_db2.Database	 	= ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppDB"," ")
gnv_tr_db2.LogID 		  = is_user_id
gnv_tr_db2.LogPass 		= ls_password_db2	//TPR 44953
gnv_tr_db2.DbParm		  = "AutoCommit=1,StaticBind=0,PBUseProcOwner='Yes',AppName='" + gnv_app.iapp_object.DisplayName + "'"

// gnv_tr_db2.of_Connect(gnv_tr_db2.of_getUserID(), ls_password_DB2)

IF NOT gnv_tr_db2.of_isConnected() THEN
		
  // connect failed: check for alternate server one
  gnv_tr_db2.ServerName = ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppServer_Alt1"," ")

  gnv_tr_db2.of_Connect(gnv_tr_db2.of_getUserID(), ls_password_DB2)


IF NOT gnv_tr_db2.of_isConnected() THEN

    // connect failed: check for alternate server two
    gnv_tr_db2.ServerName = ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppServer_Alt2"," ")

IF NOT gnv_tr_db2.of_isConnected() THEN
      MessageBox("Connect", "Connect error for gnv_tr_db2: " + gnv_tr_db2.sqlerrtext)
	    HALT CLOSE
    END IF
  END IF
END IF

// TPR 47353 06/01/2021  remove Sybase Connections
/*
// Setup SQLCA transaction
SQLCA.DBMS 			  = ProfileString(gnv_app.of_GetAppIniFile(), "Database","DBMS"," ")
SQLCA.ServerName	= ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppServer"," ")
SQLCA.Database	 	= ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppDB"," ")
SQLCA.LogID 		  = is_user_id
SQLCA.LogPass 		= ls_password	//TPR 44953
SQLCA.DbParm		  = "AutoCommit=1,StaticBind=0,AppName='" + gnv_app.iapp_object.DisplayName + "'"

ll_rc = SQLCA.of_Connect()

IF ll_rc <> 0 THEN

  // TPR 40422
  // connect failed: check for alternate server one
  SQLCA.ServerName = ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppServer_Alt1"," ")

  ll_rc = SQLCA.of_Connect()

  IF ll_rc <> 0 THEN

    // TPR 40422
    // connect failed: check for alternate server two
    SQLCA.ServerName = ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"AppServer_Alt2"," ")

    ll_rc = SQLCA.of_Connect()

    IF ll_rc <> 0 THEN
      MessageBox("Connect", "Connect error for SQLCA: " + SQLCA.sqlerrtext)
	    HALT CLOSE
    END IF
  END IF
END IF
// TPR 47353 06/01/2021  remove Sybase Connections END
*/

// RCB Begins, 01/11/2016 (TPR #44976)

IF ib_logonAsPowerUser THEN
	lds_csr_full_logon_name = CREATE DataStore
	lds_csr_full_logon_name.DataObject = 'd_csr_full_logon_name'
	// TPR 47353 06/01/2021 change to DB2
	lds_csr_full_logon_name.SetTransObject(gnv_tr_db2)
     // 07/13/2021 DTB   TPR 47353 -- Fixed poweruser
	ll = lds_csr_full_logon_name.Retrieve(is_user_id, Trim(ProfileString(gnv_app.of_GetAppIniFile(), 'Preference', 'CompanyNum', '')))
	if ll > 0 then
		ls_first_name = lds_csr_full_logon_name.Object.first_name[1]
	else
		messagebox('', 'There are no rows from proc:  DBSA0431' )
	end if
	IF ls_first_name <> is_enterpriseID THEN
		MessageBox ('CCS POWER USER', 'Dominion ID ' + ls_first_name + ' is the owner of CCS Power User ' + is_powerID + '.  Your Enterprise ID is ' + is_enterpriseID + '.  BScan Login terminated! ', Exclamation!)
		DESTROY lds_csr_full_logon_name
		CloseWithReturn(This, '')
		RETURN
		
	END IF
	
	DESTROY lds_csr_full_logon_name
	
END IF
// RCB Ends, 01/11/2016


// TPR 47353 06/01/2021  remove Sybase Connections start

// Setup DAT Server Transaction Object
/*
// Setup SQLSDAT
// Setup SQLCA transaction
SQLSDAT = CREATE n_tr
SQLSDAT.DBMS       = ProfileString(gnv_app.of_GetAppIniFile(), "Database","DBMS"," ")
SQLSDAT.ServerName = ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"DatServer"," ")
SQLSDAT.Database	 = ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"DatDB"," ")
SQLSDAT.LogID 		 = is_user_id
SQLSDAT.LogPass    = ls_password		//TPR 44953
SQLSDAT.DbParm     = "AutoCommit=1,StaticBind=0,AppName='" + gnv_app.iapp_object.DisplayName + "'"

ll_rc = SQLSDAT.of_Connect()

IF ll_rc <> 0 THEN
	SQLSDAT.of_Disconnect()
   MessageBox("Connect", "Connect error for SQLSDAT: " + SQLSDAT.sqlerrtext)
	HALT CLOSE
END IF

// Setup History Server Connection
SQLSHIST = CREATE n_tr
SQLSHIST.DBMS 			= ProfileString(gnv_app.of_GetAppIniFile(), "Database","DBMS"," ")
SQLSHIST.ServerName	= ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"HistServer"," ")
SQLSHIST.Database	 	= ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"BillDB"," ")
SQLSHIST.LogID 		= is_user_id
SQLSHIST.LogPass 		= ls_password 	//TPR  44953
SQLSHIST.DbParm		= "AutoCommit=1,StaticBind=0,CharSet='iso_1',AppName='" + gnv_app.iapp_object.DisplayName + "'"

ll_rc = SQLSHIST.of_Connect()

string ls_sql

ls_sql = "set char_convert off"

EXECUTE IMMEDIATE :ls_sql USING SQLSHIST;

IF ll_rc <> 0 THEN
	SQLSHIST.of_Disconnect()
   MessageBox("Connect", "Connect error for SQLSHIST: " + SQLSHIST.sqlerrtext)
	HALT CLOSE
END IF
*/

// TPR 47353 06/01/2021  remove Sybase Connections  END

gs_user_id = is_user_id

// 08/17/2021  DBE  TPR 47467 EOG-3345.2 - Fix - Bscan (populate oper id, remove msg)
// Set the app user id to the global user_id since it is blank
gnv_app.of_SetUserID(gs_user_id)

string ls_company_no
ls_company_no = ProfileString("csr.ini", "Preference","CompanyNum"," ")

// TPR 39656 - start
LONG ll_rowcount, ll_conn_db2, ll_rtn
idw_csr_user_security_cat = Create datastore
idw_csr_user_security_cat.dataobject = 'd_csr_user_security_cat_other'
ll_rtn = idw_csr_user_security_cat.Reset()
//TPR 47391 04/01/2021 Suresh W For d_csr_user_security_cat_other- Replace SQLCA with gnv_tr_db2
//ll_conn_db2 = idw_csr_user_security_cat.SetTransObject(SQLCA)
//ll_rowcount = idw_csr_user_security_cat.Retrieve()
ll_conn_db2 = idw_csr_user_security_cat.SetTransObject(gnv_tr_db2)
ll_rowcount = idw_csr_user_security_cat.Retrieve(gs_user_id) //Modified by sengups1 (suman sengupta) 27/08/2025
// Security Category 20 created, Bscan / QAI
IF fg_i_get_user_security_cat_other(20, ls_company_no) = 0 THEN
//TPR 47823 CWR4033, Update missing security msg in Bscan
  MessageBox ("Error", "You do not have the security to run this application. ~n" + &
		   "You need to submit ITRC CCS Access  and request security for Bscan application. ")
//              "Contact the System Administrator.")
  HALT CLOSE
END IF
// TPR 39656 - end

// RCB Begins, 12/08/2014
//Close(THIS)
CloseWithReturn(This, 'TRUE')
// RCB Ends, 12/08/2014
end event

event ue_close();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*                                                                              *
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*                                                                              *
*******************************************************************************/

HALT CLOSE
end event

public function string fw_get_userid ();// It calls Win95 APIs to retrieve and return the user ID
// We can use either the "WNetGetUserA" function or the "GetUserNameA" function
// to retrieve the user ID.  Because "GetUserNameA" retrieves the network ID for the given
// thread executing this funciton call, "GetUserNameA" is used instead of
// "WNetGetUserA".

// Allocate and initialize all local variables
STRING	ls_user_id, ls_env
ULONG		lul_buffer_len
BOOLEAN	lb_ret_code
Integer		li_pos

// The buffer must be initialized with enough characters, spaces, to hold the entire user_id.  Nine (9) spaces
// are needed to return an eight character user_id
lul_buffer_len	=20
ls_user_id	= Space(lul_buffer_len)
lb_ret_code	= GetUserNameA(ls_user_id, lul_buffer_len)
ls_user_id = Trim(ls_user_id)
//MessageBox(String(lb_ret_code),ls_user_id)
IF lb_ret_code = FALSE THEN
	ls_user_id = ""
END IF

If Len(ls_user_id) > 8 Then
	li_pos = Pos(ls_user_id, "svc_")
	If li_pos > 0 Then
		ls_user_id = mid(ls_user_id, 5)
	ENd If
	
	If Len(ls_user_id) > 8 Then
		ls_env = Right(ls_user_id, 4)
		If ls_env = 'PROD' Then ls_env = 'P'
		If ls_env = 'TEST' Then ls_env = 'T'
		ls_user_id = mid(ls_user_id, 1, Len(ls_user_id) -4) + ls_env
	End If
End If

//Return the User'd ID
RETURN ls_user_id
end function

on w_rs_login.create
int iCurrent
call super::create
this.st_1=create st_1
this.dw_1=create dw_1
this.st_environment=create st_environment
this.cb_cancel=create cb_cancel
this.cb_ok=create cb_ok
this.st_welcome=create st_welcome
this.st_user_name=create st_user_name
this.st_text_2=create st_text_2
this.st_text_1=create st_text_1
this.p_logo=create p_logo
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.st_1
this.Control[iCurrent+2]=this.dw_1
this.Control[iCurrent+3]=this.st_environment
this.Control[iCurrent+4]=this.cb_cancel
this.Control[iCurrent+5]=this.cb_ok
this.Control[iCurrent+6]=this.st_welcome
this.Control[iCurrent+7]=this.st_user_name
this.Control[iCurrent+8]=this.st_text_2
this.Control[iCurrent+9]=this.st_text_1
this.Control[iCurrent+10]=this.p_logo
end on

on w_rs_login.destroy
call super::destroy
destroy(this.st_1)
destroy(this.dw_1)
destroy(this.st_environment)
destroy(this.cb_cancel)
destroy(this.cb_ok)
destroy(this.st_welcome)
destroy(this.st_user_name)
destroy(this.st_text_2)
destroy(this.st_text_1)
destroy(this.p_logo)
end on

event open;call super::open;/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/19/06   SF   35380  If user name name is not retrieved,                  *
*                         display error message.                               *
*                         Display environment                                  *
*	06/23/06	  KJA  37930  Create the Novell API interface object if on Novell  *
*  12/16/2014 RCB         Log an error message if the PDF burster "pdftk.exe"  *
*                         does not exist.                                      *
*  01/11/2016 RCB  44976  If turned on, ask user whether or not he/she wants   *
*                         to log on as a power user.                           *
*  04/01/2021 SBW TPR 47391  - Error Message change
*  04/01/2021 DBE  TPR 47353  Comment out Novell Network 
*  02/02/22 TPR 47622 CWR 3590, Have BSCAN get Userid like QAI
*  04/01/22 TPR 47693 CWR 3950, Setup access code for bscan application (+T47692)
*  01/27/23  TPR 47823 CWR4033, Update missing security msg in Bscan	
*  03/15/23  TPR 47823 CWR4033, Change access_code and message
*  06/12/23 TPR 47875  CWR 4033, BSCAN
*  06/12/23 TPR 47869   CWR 4033, Bscan modifications needed
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*                                                                              *
*******************************************************************************/
uo_ext_security_interface_other  lnv_ext_security
string	ls_environment, ls_details[]
integer	li_ret_code, li_row
string	ls_generic_user //TPR 39058
ContextKeyword lcx_key
string ls_values[]
string ls_CcsIntegration

this.of_SetBase(TRUE)
this.inv_base.of_center()

// create an instance of the security interface
lnv_ext_security = CREATE uo_ext_security_interface_other

// TPR 37930 - {start}
// Create the Novell API interface object used for logon if on a Novell network.
//
li_ret_code = lnv_ext_security.fu_i_check_network_connection_w()

// 04/01/2021 DBE  TPR 47353  Comment out Novell Network
//IF li_ret_code <> 0 THEN
//	MessageBox("BSCAN LOGIN ERROR", &
//		"Please logon to the Novell network before running this application.", StopSign!, OK!)
//	TriggerEvent("ue_close")
//END IF
// TPR 37930 - {end}

// retrieve the user's name from either Novell or Active Directory
// 02/02/22 TPR 47622 CWR 3590, Have BSCAN get Userid like QAI
//is_user_id = lnv_ext_security.fu_s_retrieve_network_id()
is_user_id =  UPPER(fw_get_userid())

//----------------------------------------------------------
//TPR 39058 - Determine if we have a generic id
//----------------------------------------------------------
ls_environment = ProfileString(gnv_app.of_GetUserIniFile(), "REGION","Default"," ")
IF ls_environment = "" THEN
	MessageBox ("Error", "Unable to find csr.ini file")
	HALT CLOSE
END IF

// 04/01/22 TPR 47693 CWR 3950, Setup access code for bscan application (+T47692)
ls_environment = ProfileString(gnv_app.of_GetUserIniFile(), "REGION","Default","DEVL")
inet lnet_base
uo_geturl  luo_geturl
string ls_url, ls_env
choose case ls_environment
	case 'DEVL'
		ls_env = '1'		
	case 'TEST', 'QUAL', 'TEST'
		ls_env = '5'		
	case 'UA'
		ls_env = '4'		
	case 'INST'
		ls_env = '3'		
	case 'REG'  
		ls_env = '6'		
     //06/12/23  TPR 47875  CWR 4033, BSCAN w_rs_login not opening prod url for prod run
	case ELSE
		ls_env = '2'		
end choose

//ls_url = "http://ccsdev.dominionnet.com/ccs_code/ccs_code.php?env="+ ls_env      //CCS

// Modified by sengups1 (suman sengupta) 21/08/2025
//DUTTAD3
ls_CcsIntegration = ProfileString(gs_appconfigpath + "\ccs.ini", "Integration","CCSLinux","")
String	ls_server
//		ls_url = "http://ccsprod.dominionnet.com/ccsload_code/ccsload_code.php?env="+ls_env     //BSCAN and QAI
//		ls_url = "http://ccsdev.dominionnet.com/ccsload_code/ccsload_code.php?env="+ls_env     //BSCAN and QAI	
IF ls_CcsIntegration = 'Y' then
	if ls_env = '2' then //PROD
		ls_server = ProfileString(gs_appconfigpath + "\ccs.ini", "SERVERS", "CCSLINUXPROD","")
		ls_url = "http://" + ls_server + "/ccsload_code/ccsload_code.php?env="+ls_env
	elseif ls_env = '1' then //DEV
		ls_server = ProfileString(gs_appconfigpath + "\ccs.ini", "SERVERS", "CCSLINUXDEV","")
		ls_url = "http://" + ls_server + "/ccsload_code/ccsload_code.php?env="+ls_env
	else //QA
		ls_server = ProfileString(gs_appconfigpath + "\ccs.ini", "SERVERS", "CCSLINUXQA","")
		ls_url = "http://" + ls_server + "/ccsload_code/ccsload_code.php?env="+ls_env
	end if

//DUTTAD3
	
	GetContextService("Internet", lnet_base)
	luo_geturl = Create uo_geturl
	
	lnet_base.GETURL(ls_url, luo_geturl )
	
	//Do not let them login if access codes do not match
	//Make sure the first 2 chars are 20, otherwise it didn't run prog
	IF left(gs_geturl,2)  = '20' then 
		IF gs_geturl <> gs_access_code then
			//06/23/34  TPR 47869   CWR 4033, Bscan modifications needed
			IF gs_geturl = gs_access_maint THEN
				MessageBox("BSCAN", &
				"BScan is in maintenance mode.  Try again later.", +&
				Exclamation!, OK!)
				CloseWithReturn (This, "")
				RETURN
			ELSE
				// 03/15/23  TPR 47823 CWR4033, Change access_code and message		
				//06/12/2023 TPR 47875  CWR 4033, BSCAN
				MessageBox("BSCAN", &
				"BSCAN installed version has expired on your desktop.~r~n"+&
				"To resolve, reinstall CCS BSCAN from Software Center.~r~n"+&
				"If you need assistance, submit a ticket to CCS Help Desk.",+&						
				Exclamation!, OK!)
				CloseWithReturn (This, "")
				RETURN
			END IF
		END IF
	END IF

END IF

// End of Modified by sengups1 (suman sengupta) 21/08/2025

// 02/02/22 TPR 47622 CWR 3590, Have BSCAN get Userid like QAI
ls_generic_user =  ProfileString(gnv_app.of_GetAppIniFile(), ls_environment,"GenericID"," ")
IF ls_generic_user = 'TRAIN' or ls_generic_user = 'USER' THEN
//IF ls_generic_user <> "" THEN
	is_user_id = Trim(ls_generic_user) + Left(is_user_id, 1) //TPR39058
	gnv_app.of_SetUserID(is_user_id)
END IF
//----------------------------------------------------------
//TPR 39058, End
//----------------------------------------------------------

IF Trim(is_user_id) <> '' THEN
	st_user_name.text = is_user_id
ELSE
	MessageBox ("BSCAN LOGIN ERROR", "Unable to retrieve login name", StopSign!)  //TPR 35380
	TriggerEvent("ue_close")
END IF

//ls_environment = ProfileString(gnv_app.of_GetUserIniFile(), "REGION","Default"," ")
//ls_environment = " * * * REGION " + ls_environment + " * * *"
//st_environment.text = ls_environment

// RCB Begins, 01/11/2016 (TPR 44976)
is_powerID = Upper(Trim(ProfileString(gnv_app.of_getAppIniFile(), 'POWERID', 'PowerID', 'None')))
ib_logonAsPowerUser = Left(is_powerID, 5) = 'CCSIT' AND Upper(Trim(ProfileString(gnv_app.of_getAppIniFile(), 'POWERID', 'PowerIDLogin', 'N'))) = 'Y'
IF ib_logonAsPowerUser THEN
	IF MessageBox('CCS POWER USER', 'Do you want to log on as CCS Power User ' + is_powerID + '?', Question!, YesNo!, 2) = 1 THEN
		st_user_name.Text = is_powerID
		is_enterpriseID = is_user_id
		is_user_id = is_powerID
		
	ELSE
		ib_logonAsPowerUser = FALSE
		
	END IF
	
END IF
// RCB Ends, 01/11/2016

//TPR 39058, Start //DUTTAD3
ls_environment = ProfileString(gnv_app.of_GetUserIniFile(), "REGION","Default"," ")
IF ls_environment <> 'DEVL' AND &
   ls_environment <> 'REG' AND &
   ls_environment <> 'TEST' AND &
	ls_environment <> 'UA' AND &
	ls_environment <> 'INST' AND &
	ls_environment <> 'SIT' THEN 
   st_environment.textcolor = RGB(255, 0, 0)
	st_environment.text = "* * * " + "PRODUCTION" + " * * *"
ELSE
	st_environment.text = "* * * " + Trim(ls_environment) + " * * *"
END IF
//TPR 39058, End

// RCB Begins, 12/16/2014
GetContextService('ContextKeyword', lcx_Key)
lcx_key.GetContextKeywords('windir', ls_values)
string ls_path
ls_path = 'C:\CCS_TOOL_BSCAN\pdftk.exe'	//ls_values[1] + '\System32\pdftk.exe'
IF NOT FileExists(ls_path) THEN
	dw_1.Visible = TRUE
	li_row = dw_1.SetTransObject(SQLCA)
	li_row = dw_1.InsertRow(0)
//TPR 47391 04/01/2021 Suresh W - Error Message change
//	dw_1.Object.warning[li_row] = 'The file pdftk.exe is missing from ' + ls_values[1] + '\System32.'
	dw_1.Object.warning[li_row] = 'Reinstall BSCAN.  The file pdftk.exe is missing from ' + ls_values[1] + '\System32.'
    // TPR 47823 CWR4033, Update missing security msg in Bscan	
	open (w_login_error)
	
END IF
// RCB Ends, 12/16/2014
end event

type st_1 from statictext within w_rs_login
integer x = 1225
integer y = 1380
integer width = 489
integer height = 64
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long textcolor = 33554432
long backcolor = 67108864
string text = "Version 20230601"
boolean focusrectangle = false
end type

type dw_1 from datawindow within w_rs_login
boolean visible = false
integer x = 41
integer y = 1344
integer width = 1609
integer height = 240
integer taborder = 10
string title = "none"
string dataobject = "d_warnings"
boolean hscrollbar = true
boolean vscrollbar = true
boolean livescroll = true
borderstyle borderstyle = stylelowered!
end type

type st_environment from statictext within w_rs_login
integer x = 32
integer y = 1268
integer width = 1632
integer height = 64
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long backcolor = 67108864
alignment alignment = center!
boolean focusrectangle = false
end type

type cb_cancel from u_cb within w_rs_login
integer x = 937
integer y = 1148
integer taborder = 20
string text = "Close"
end type

event clicked;call super::clicked;CloseWithReturn(Parent, "FALSE")
end event

type cb_ok from u_cb within w_rs_login
integer x = 535
integer y = 1148
integer taborder = 10
string text = "&OK"
boolean default = true
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_ok")
end event

type st_welcome from u_st within w_rs_login
integer x = 73
integer y = 1028
integer width = 274
integer height = 84
integer textsize = -10
string text = "Welcome"
end type

type st_user_name from u_st within w_rs_login
integer x = 393
integer y = 1020
integer width = 1211
integer height = 84
string text = ""
boolean border = true
borderstyle borderstyle = stylelowered!
end type

type st_text_2 from u_st within w_rs_login
integer x = 471
integer y = 892
integer width = 759
integer textsize = -10
string text = "Batch Scanning Application"
end type

type st_text_1 from u_st within w_rs_login
integer x = 256
integer y = 812
integer width = 1435
integer height = 80
integer textsize = -12
integer weight = 700
fontcharset fontcharset = ansi!
string text = "CCS Image Management System"
end type

type p_logo from u_p within w_rs_login
integer x = 389
integer y = 44
integer width = 928
integer height = 732
string picturename = "ccs.bmp"
end type

