$PBExportHeader$nvo_tr_db2.sru
forward
global type nvo_tr_db2 from transaction
end type
end forward

global type nvo_tr_db2 from transaction
boolean autocommit = true
end type
global nvo_tr_db2 nvo_tr_db2

type variables
private string is_schemaOrg, is_pathOrg, is_dsn, is_userID, is_pwd, is_schema
private boolean ib_connected, ib_traceOverride


end variables

forward prototypes
public function string of_getschema ()
public function boolean of_setschema (string as_schema)
public function string of_getpath ()
public function boolean of_setpath (string as_path)
public function string of_getdsn ()
public function boolean of_isconnected ()
public function string of_getschemaorg ()
public function string of_getpathorg ()
public subroutine of_setdsn (string as_dsn)
public subroutine of_setpathorg (string as_pathorg)
public subroutine of_setschemaorg (string as_schemaorg)
public subroutine of_disconnect ()
public function string of_getuserid ()
public subroutine of_setuserid ()
public subroutine of_setpassword (string as_pwd)
public function string of_getpassword ()
public subroutine of_connect (string as_uid, string as_pwd)
public subroutine of_settraceoverride (boolean ab_traceoverride)
public function boolean of_gettraceoverride ()
end prototypes

public function string of_getschema ();RETURN is_schema

end function

public function boolean of_setschema (string as_schema);string ls_sqlToExecute

ls_sqlToExecute = 'SET CURRENT SCHEMA = "' + as_schema + '"'	// Removing "CURRENT" also works.
EXECUTE IMMEDIATE :ls_sqlToExecute USING This;

IF SQLCode = 0 THEN
	is_schema = as_schema
	RETURN TRUE
ELSE
	MessageBox('Schema', 'Unable to set current schema to ' + as_schema + '.')
	is_schema = ''
	RETURN FALSE
	
END IF

end function

public function string of_getpath ();string ls_path

SELECT CURRENT PATH INTO :ls_path FROM sysibm.sysdummy1 USING This;

IF SQLCode = -1 THEN
	MessageBox('Path', 'Unable to get the current path.')
END IF

RETURN ls_path

end function

public function boolean of_setpath (string as_path);string ls_sqlToExecute

ls_sqlToExecute = 'SET CURRENT PATH = ' + as_path	// Removing "CURRENT" also works.
EXECUTE IMMEDIATE :ls_sqlToExecute USING This;

IF SQLCode = 0 THEN
	RETURN TRUE
ELSE
	MessageBox('Schema', 'Unable to set current path to ' + as_path + '.')
	RETURN FALSE
	
END IF

end function

public function string of_getdsn ();RETURN is_dsn

end function

public function boolean of_isconnected ();RETURN ib_connected

end function

public function string of_getschemaorg ();RETURN is_schemaOrg

end function

public function string of_getpathorg ();RETURN is_pathOrg

end function

public subroutine of_setdsn (string as_dsn);is_dsn = as_dsn

end subroutine

public subroutine of_setpathorg (string as_pathorg);is_pathOrg = as_pathOrg

end subroutine

public subroutine of_setschemaorg (string as_schemaorg);is_schemaOrg = as_schemaOrg

end subroutine

public subroutine of_disconnect ();DISCONNECT USING This;

end subroutine

public function string of_getuserid ();RETURN is_userID

end function

public subroutine of_setuserid ();
// TPR 47632  BSCAN  DBE 021422   CWR 3590, Use DB2 CCSxLOAD for Bscan and QAI login (replace CCSxUSER)

CHOOSE CASE gs_region
	CASE 'DEVL'		
    //is_userID = 'STACEY4' commented by sengups1 (Suman Sengupta) 07/08/2025
	is_userID = 'CCSLOADD'
		
	CASE 'REG'
		is_userID = 'CCSRLOAD'

	CASE 'TEST'
		is_userID = 'CCSLOADT'

	CASE 'SIT'
		is_userID = 'CCSLOADP'

	CASE 'UA', 'INST'
		is_userID = 'CCSULOAD'
		
	CASE ELSE
		is_userID = 'CCSPLOAD'
		
END CHOOSE

end subroutine

public subroutine of_setpassword (string as_pwd);is_pwd = as_pwd

end subroutine

public function string of_getpassword ();RETURN is_pwd

end function

public subroutine of_connect (string as_uid, string as_pwd);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

string ls_schema, ls_details, ls_ext

CHOOSE CASE gs_region
	CASE 'DEVL', 'REG'
		of_setDSN('GASDEV')	
		ls_schema = 'PC8CAMPD'
//Commented by //DUTTAD3
//	CASE 'REG'
//		of_setDSN('GASTEST')
//		ls_schema = 'PC8CAMPR'

	CASE 'TEST'
		of_setDSN('GASQUAL')
		ls_schema = 'PC8CAMPT'

	CASE 'UA', 'INST'
		of_setDSN('GASQUAL')
		ls_schema = 'PC8CAMPU'

	CASE 'SIT'
		of_setDSN('GASSIT')
		ls_schema = 'PC8CAMPP'

	CASE ELSE
		//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
		of_setDSN('GASPROD')
		ls_schema = 'PC8CAMPP'
		
	
END CHOOSE


DBMS = 'ODBC'
// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes
//DBParm = "ConnectString='DSN=" + of_getDSN() + ";UID=" + as_uid + ";PWD=" + as_pwd + "',TrimSpaces='Yes',PBUseProcOwner='Yes',PBNewSPInvocation='Yes'"
//as_pwd = 'GB2D9$L1'
DBParm = "ConnectString='DSN=" + of_getDSN() + ";UID=" + as_uid + ";PWD=" + as_pwd + "',PBUseProcOwner='Yes',TrimSpaces='Yes', PBNewSPInvocation='No',CommitOnDisconnect='Yes',DisableBind=1,StripParmNames='Yes',StaticBind=0"
CONNECT USING This;

IF SQLCode = 0 THEN
//	ls_schema = 'PC8CAMPT'
	of_setSchema(ls_schema)
	
	of_setPathOrg(of_getPath())
	of_setPath(of_getPathOrg() + ',"' + ls_schema + '"')
	
	of_setPassword(as_pwd)
	
	ib_connected = TRUE
	
ELSE
	
    // 03/01/22 DBE TPR 47632  CWR 3590, Display STOP message for 30082
     IF THIS.SQLDBCode = -30082 THEN
		ls_ext += '~nThere is an issue with your BSCAN software, that is preventing you from connecting to the CCS system.'
		ls_ext += '~nContact the Dominion Helpline and submit an incident to CCS Help Desk.'
		ls_ext += '~n'
		ls_ext += '~nDo NOT run this application, until the CCS Help Desk has reviewed situation with you.'
		MessageBox('BSCAN', ls_ext , StopSign!, Ok!)
	END IF		
	
	ls_details += '~n~nSQL Code: ' + String(SQLCode)
	ls_details += '~nSQL DB Code: ' + String(SQLDBCode)
	ls_details += '~nSQL Error Text: "' + SQLErrText + '"'
	
	ls_details += '~nRegion: ' + gs_region
	ls_details += '~nCurrent User ID: ' + gs_user_id
	ls_details += '~nError Occurred: ' + String(Today(), 'mm/dd/yyyy') + ', ' + DayName(Today()) + ' @ ' + String(Now(), 'hh:mm:ss am/pm')
	
	ls_details += '~n~nPlease create a Help Desk Ticket or call the Help Desk at 8-736-4636 or (877) 947-4636.'

	MessageBox('CCS Desktop', 'Unable to connect to DB2 in ' + ClassName() + '.Constructor' + ls_details, StopSign!, Ok!)
	
	ib_connected = FALSE
	
END IF

end subroutine

public subroutine of_settraceoverride (boolean ab_traceoverride);ib_traceOverride = ab_traceOverride

end subroutine

public function boolean of_gettraceoverride ();RETURN ib_traceOverride

end function

on nvo_tr_db2.create
call super::create
TriggerEvent( this, "constructor" )
end on

on nvo_tr_db2.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

event constructor;//	=======================================
//	WHEN			WHO	TPR	WHAT
//	----------	---	-----	---------------
//	03/13/2020	RCB	46997	Connect to DB2.
//	=======================================


end event

