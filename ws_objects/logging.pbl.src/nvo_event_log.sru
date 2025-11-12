$PBExportHeader$nvo_event_log.sru
forward
global type nvo_event_log from nonvisualobject
end type
end forward

global type nvo_event_log from nonvisualobject autoinstantiate
end type

type prototypes
FUNCTION ulong   RegisterEventSource( string pszServerName, string pszSourceName ) LIBRARY "ADVAPI32.DLL" alias for "RegisterEventSourceA;Ansi"
FUNCTION boolean DeregisterEventSource( long hEventLog ) LIBRARY "ADVAPI32.DLL" alias for "DeregisterEventSource"
FUNCTION boolean ReportEvent( long hEventLog, integer wType, integer wCategory, long dwEventID, long pUserSID, integer wNumStrings, long dwDataSize, string pStringArray[], long pRawData ) LIBRARY "ADVAPI32.DLL" alias for "ReportEventA;Ansi"
FUNCTION int     GetModuleFileNameA(ulong hinstModule, REF string lpszPath, ulong cchPath) LIBRARY "kernel32" alias for "GetModuleFileNameA;Ansi"
end prototypes

forward prototypes
public function string deregistereventsource (long heventlog)
public subroutine of_log_event (integer arg_i_severity, string arg_s_message)
private function string of_s_get_app_name ()
end prototypes

public function string deregistereventsource (long heventlog);//                                                                       //
//   Date    TPR  Init. Description                                      //
// -------- ----- ----- -----------------------------------------------  //
//                                                                       //
///////////////////////////////////////////////////////////////////////////

// this routine will get the application name, and make sure that a
// registry exists for the application

STRING	ls_path
ULONG 	lul_app_handle

lul_app_handle = HANDLE(GetApplication())

GetModuleFilenameA(lul_app_handle, ls_path, 1024)

return ""
end function

public subroutine of_log_event (integer arg_i_severity, string arg_s_message);///////////////////////////////////////////////////////////////////////////
//                                                                       //
//   Date    TPR  Init. Description                                      //
// -------- ----- ----- -----------------------------------------------  //
// 02/06/04 35059  RFM  Initial Deployment                               //
///////////////////////////////////////////////////////////////////////////
// This function will write a message to the application event log.
// It takes the following arguments:
//
// Severity: 0 - Success
//           1 - Error
//           2 - Warning
//           4 - Informational
//
//  Message - a text string that will be displayed in the log
///////////////////////////////////////////////////////////////////////////

BOOLEAN 	lb_rc
STRING 	ls_app_name, ls_machine, ls_message[]
ULONG 	lul_hEvent

// The message must be contained in an array, that is the way M$ wants it to be
ls_message[1] = arg_s_message

// check to see that the appname is setup to use the error message
// dll
ls_app_name = THIS.of_s_get_app_name()

// Get a handel to the event log.
lul_hEvent = RegisterEventSource( ls_machine, ls_app_name)

// If the handel is 0, then just return.
IF lul_hEvent = 0 THEN
	RETURN  
END IF

//Log the event- arguments to ReportEvent are as follows:
//  lul_hEvent - handle to event log
//  arg_i_severity - type of event to be logged
//  wcategory - event category - usually 0
//  event_id -  event identifier specified in the message dll
//  UserSID - user security identifier - not needed
//  num_strings - the number of entries in the  ls_message array
//  data_size - the number of bytes of binary data to write to the event log - none in our case
//  strings - pointer to buffer containing the error messages
//  raw_data - buffer pointing to the binary data to be written
lb_rc = ReportEvent( lul_hEvent, arg_i_severity, 0, 536870913, 0, UpperBound( ls_message[] ), 0, ls_message, 0 )

// Cleanup
DeregisterEventSource( lul_hEvent )
end subroutine

private function string of_s_get_app_name ();///////////////////////////////////////////////////////////////////////////
//                                                                       //
//   Date    TPR  Init. Description                                      //
// -------- ----- ----- -----------------------------------------------  //
// 02/06/04 35059  RFM  Initial Deployment                               //
///////////////////////////////////////////////////////////////////////////

// 1. create an application name to look for, the XEventMessage.dll must
//    reside in the directory the application was started from.  The application
//    name will be csr.
//
// 2. A registry entry needs to point to where XEventMessage.dll is, and is
//    associated with the application name.  The registry key is as follows:
//
//   HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Services\Eventlog\Application\csr
//   there are two data values associated with it.
//   A. EventMessageFile - string value -a fully-qualified path to XEventMessage.dll
//   B. TypesSupported - binary value - set to X7  (hex)
application lapp_application
int li_rc
int li_path_len
string ls_app_name
string ls_Event_Message
string ls_path

// get the path of where the executable was launched from.  This is where
// the XEventMessage.dll should be located.
ls_path = space(255)

// get a handle to the application
lapp_application = GetApplication()

// construct an application name consisting of the application name plus an "_" and 
// then the gl_major_ver_num, since all deployed apps reside in separate directories
ls_app_name = lapp_application.appname 

li_path_len = GetModuleFileNameA (Handle(lapp_application), ls_path, 255)

ls_path = left(ls_path, pos(ls_path, 'csr.exe') - 1)

// if the dll doesn't exist, then just return.  The message in the log
// will have a log of junk in it.
IF NOT FileExists(ls_path + "XEventMessage.dll") THEN 
	RETURN ls_app_name
END IF


// do a registryget to see if there is an entry out there for us to use
li_rc = RegistryGet("HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Services\Eventlog\Application\" + ls_app_name, "EventMessageFile", RegString!, ls_Event_Message)

// if the return code is -1, then there is not a registry entry for us to use,
// so we'll just have to set one up.
IF li_rc = -1 THEN
   
	li_rc = RegistrySet("HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Services\Eventlog\Application\" + ls_app_name, "EventMessageFile", RegString!, ls_path + "XEventMessage.dll")
	li_rc = RegistrySet("HKEY_LOCAL_MACHINE\SYSTEM\ControlSet001\Services\Eventlog\Application\" + ls_app_name, "TypesSupported",   ReguLong!, 7)

END IF

RETURN ls_app_name
end function

on nvo_event_log.create
call super::create
TriggerEvent( this, "constructor" )
end on

on nvo_event_log.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

