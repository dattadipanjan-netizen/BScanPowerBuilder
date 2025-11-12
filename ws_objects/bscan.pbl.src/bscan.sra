$PBExportHeader$bscan.sra
$PBExportComments$Generated PFC-Based Application
forward
global type bscan from application
end type
global n_tr sqlca
global dynamicdescriptionarea sqlda
global dynamicstagingarea sqlsa
global error error
global n_msg message
end forward

global variables
/*  Application Manager  */
n_cst_appmanager gnv_app 

n_tr SQLSDAT
n_tr SQLSHIST

nvo_image_cntrl gnv_image_cntrl

//TPR 47693 CWR 3950, Setup access code for bscan application (+T47692)
// 03/15/23  TPR 47823 CWR4033, Change access_code and message		
// 06/12/23 TPR 47875  CWR 4033, BSCAN
STRING gs_geturl, gs_access_code='20232' 
// 06/12/23  TPR 47869   CWR 4033, Bscan modifications needed
STRING gs_access_maint='20000'

//TPR 47391 03/16/2021 Suresh W - global vars
string gs_user_id,  gs_region

string gs_bscan_path = "C:\CCS_TOOL_BSCAN\"  //TPR 37930

//TPR 47391 03/16/2021 Suresh W - DB2 passwords
//TPR47570 DTB bscan 120221 Passwords
//TPR47632 DBE 021422 CWR 3590, Use DB2 CCSxLOAD PW for Bscan and QAI login
//TPR47842 DBE 030723 Bscan - 2023 password
//Production Passwords
string gs_passwordDB2Prod = 'INDIGO1$' 
//Non Production Passwords
string gs_passwordDB2NonProd = 'PB@8BPA5' 	//  modify the password sengups1 (suman sengupta) 28/08/2025

//T46996, 3-9-2020, 2020 Passwords
//TPR 47386, 3-10-2021, 2021 Passwords'
string gs_passwordSybaseNonProd = 'xxx'  // no longer using passwords
string gs_passwordSybaseProd = 'xxx'  // no longer using passwords

//TPR 47391 03/16/2021 Suresh W - New nvo for DB2
nvo_tr_db2 gnv_tr_db2

//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
string gs_doc_filter = "doc_type_code in ('A4', 'B9', 'C3', 'C5', 'B8', 'C0', 'C1', 'C2', 'C7', 'D1', 'A1') " 
String gs_appconfigpath //DUTTAD3

end variables

global type bscan from application
string appname = "bscan"
string themepath = "C:\Program Files (x86)\Appeon\PowerBuilder 22.0\IDE\theme"
string themename = "Do Not Use Themes"
boolean nativepdfvalid = false
boolean nativepdfincludecustomfont = false
string nativepdfappname = ""
long richtextedittype = 5
long richtexteditx64type = 5
long richtexteditversion = 3
string richtexteditkey = ""
string appicon = "C:\EnBridge\Source\BSCAN\PB22R2\Camp.ico"
string appruntimeversion = "22.1.0.2828"
boolean manualsession = false
boolean unsupportedapierror = false
boolean ultrafast = false
boolean bignoreservercertificate = false
uint ignoreservercertificate = 0
long webview2distribution = 0
boolean webview2checkx86 = false
boolean webview2checkx64 = false
string webview2url = "https://developer.microsoft.com/en-us/microsoft-edge/webview2/"
end type
global bscan bscan

type prototypes
FUNCTION ulong GetWindowsDirectoryA(ref string wdir, ulong buf) LIBRARY "kernel32.dll" alias for "GetWindowsDirectoryA;Ansi"
FUNCTION boolean GetComputerNameA(ref string cname,ref long nbuf) LIBRARY "Kernel32.dll" alias for "GetComputerNameA;Ansi"
FUNCTION long IsWow64Process(long hwnd, ref boolean Wow64Process) LIBRARY 'kernel32.dll'
FUNCTION long GetCurrentProcess() LIBRARY 'kernel32.dll'
end prototypes

on bscan.create
appname="bscan"
message=create n_msg
sqlca=create n_tr
sqlda=create dynamicdescriptionarea
sqlsa=create dynamicstagingarea
error=create error
end on

on bscan.destroy
destroy(sqlca)
destroy(sqlda)
destroy(sqlsa)
destroy(error)
destroy(message)
end on

event open;
gnv_app = create n_cst_appmanager

gnv_image_cntrl = CREATE nvo_image_cntrl

// 09/14/2022 DBE TPR 47769 CWR 3590, When QAI opens check for install DB2 software  start

ContextKeyword lcx_key
string ls_crlf = '~r~n', ls_db2[], ls_productName, ls_bit, ls_gasProd32Bit, ls_gasProd64Bit, ls_errMsg
boolean lb_64Bit

RegistryGet('HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion', 'ProductName', RegString!, ls_productName)

IsWow64Process(GetCurrentProcess(), lb_64Bit)
IF lb_64Bit THEN
	ls_bit = '64-Bit'
ELSE
	ls_bit = '32-Bit'
END IF

GetContextService('ContextKeyword', lcx_key)
lcx_key.GetContextKeywords('DB2INSTANCE', ls_db2)

IF UpperBound(ls_db2) = 0 THEN	
	IF Pos(ls_productName, '10') > 0 THEN
			ls_errMsg += 'IBM DB2 11 x64 and CCS DB2 ODBC x32 GAS NAMES need to be installed from Microsoft System Center.'
	ELSE
		IF lb_64Bit THEN
			ls_errMsg += 'IBM DB2 10.1x64 and CCS DB2 ODBC x32 GAS NAMES need to be installed from Microsoft System Center.'
		ELSE
			ls_errMsg += 'IBM DB2 10.1x86 needs to be installed from Microsoft System Center.'			
		END IF		
	END IF	
END IF

IF ls_errMsg <> '' THEN
	MessageBox(ls_productName + ' (' + ls_bit + ')', 'The following needs attention:' + ls_crlf + ls_crlf + ls_errMsg + ls_crlf + ls_crlf + 'BSCAN will exit.', StopSign!)
	RETURN
END IF

//DUTTAD3
gs_appconfigpath = GetCurrentDirectory() 
Integer li_pos = 0
If gs_appconfigpath <> '' Then
	li_pos = LastPos(gs_appconfigpath, '\')
	gs_appconfigpath = Mid(gs_appconfigpath, 1, Len(gs_appconfigpath) - ( Len(gs_appconfigpath) - li_pos))
	gs_appconfigpath = gs_appconfigpath + 'Config\'
End If
 //DUTTAD3

// 09/14/2022 DBE TPR 47769 CWR 3590, When QAI opens check for install DB2 software  end

gnv_app.Event pfc_open ( commandline )
end event

event close;gnv_app.Event pfc_close ( )


// Destroy the transaction Objects
IF gnv_app.inv_trregistration.of_IsDestructorDestroy () THEN
   gnv_app.inv_trregistration.of_Destroy()
END IF


Destroy gnv_app
DESTROY gnv_image_cntrl

end event

event systemerror;gnv_app.Event pfc_systemerror ( )
end event

event connectionbegin;Return gnv_app.Event pfc_connectionbegin ( userid, password, connectstring )
end event

event connectionend;gnv_app.Event pfc_connectionend (  )
end event

event idle;gnv_app.Event pfc_idle (  )
end event

