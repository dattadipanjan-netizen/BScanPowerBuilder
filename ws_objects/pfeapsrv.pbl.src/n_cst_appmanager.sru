$PBExportHeader$n_cst_appmanager.sru
$PBExportComments$Extension Application Manager service
forward
global type n_cst_appmanager from pfc_n_cst_appmanager
end type
end forward

global type n_cst_appmanager from pfc_n_cst_appmanager
end type
global n_cst_appmanager n_cst_appmanager

type variables

end variables

on n_cst_appmanager.create
call super::create
end on

on n_cst_appmanager.destroy
call super::destroy
end on

event pfc_open;call super::pfc_open;/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/13/07   SF   37930  Use gs_bscan_path when opening up files              *
*                                                                              *
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*******************************************************************************/


THIS.of_SetError(TRUE)

//TPR 37930, this.inv_error.of_SetPredefinedSource ("c:\bscan\messages.txt")
this.inv_error.of_SetPredefinedSource (gs_bscan_path + "messages.txt") //TPR 37930

open(w_rs_login)

// RCB Begins, 12/08/2014
//IF Message.StringParm = "FALSE" THEN TriggerEvent("pfc_exit")
IF Message.StringParm = 'TRUE' THEN
	Open(w_main_bascan)
ELSE
	TriggerEvent('pfc_Exit')
	
END IF
// RCB Ends, 12/08/2014
end event

event constructor;call super::constructor;//// Name of the application
iapp_object.DisplayName="BScan"
//
//// Microhelp functionality
of_SetMicroHelp (TRUE)
//
//// The file name of the application INI file
of_SetAppIniFile ("csr.ini")

//// The file name of the user INI file
of_SetUserIniFile ("csruser.ini")

//// The file name of the application's online help file
//of_SetHelpFile ("")
//
//// The application version
//of_SetVersion ("PB 9")
of_SetVersion ("PB 12") // TPR 39424
//
//
//// The application logo (bitmap file name)
//of_SetLogo ("camp.bmp")
of_SetLogo ("ccs.bmp")
//
//// Application copyright message
of_SetCopyright ("Dominion Corp. 2004")

//turn on the transaction registration Service
of_SetTrRegistration(TRUE)

THIS.inv_trregistration.of_Register(SQLCA)
SQLCA.of_SetName("SQLCA")


// Setup DAT Server Transaction Object
SQLSDAT = CREATE n_tr
THIS.inv_trregistration.of_Register(SQLSDAT)
SQLSDAT.of_SetName("SQLSDAT")

// Setup History Server Transaction Object
SQLSHIST = CREATE n_tr
THIS.inv_trregistration.of_Register(SQLSHIST)
SQLSHIST.of_SetName("SQLSHIST")


this.of_SetDebug(TRUE)
this.inv_debug.of_SetSQLSpy(TRUE)

//TPR 37930, This.inv_debug.inv_sqlspy.of_SetLogFile ("c:\image\appdbug.log")
This.inv_debug.inv_sqlspy.of_SetLogFile (gs_bscan_path + "appdbug.log") //TPR 37930


end event

