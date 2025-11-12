$PBExportHeader$w_main_bascan.srw
forward
global type w_main_bascan from w_master
end type
type cbx_one from checkbox within w_main_bascan
end type
type uo_pb_h from uo_progressbar_horizontal within w_main_bascan
end type
type cb_finalize from u_cb within w_main_bascan
end type
type cb_delete_batch from u_cb within w_main_bascan
end type
type uo_image_control from uo_image_cntrl within w_main_bascan
end type
type cb_delete from u_cb within w_main_bascan
end type
type em_page_display from u_em within w_main_bascan
end type
type st_page_display from u_st within w_main_bascan
end type
type st_scan_config from u_st within w_main_bascan
end type
type cb_modify_batch_settings from u_cb within w_main_bascan
end type
type sle_division from u_sle within w_main_bascan
end type
type sle_pages_in_batch from u_sle within w_main_bascan
end type
type sle_local_office from u_sle within w_main_bascan
end type
type sle_company from u_sle within w_main_bascan
end type
type sle_doc_code from u_sle within w_main_bascan
end type
type sle_doc_desc from u_sle within w_main_bascan
end type
type sle_batch_id from u_sle within w_main_bascan
end type
type cb_create_batch from u_cb within w_main_bascan
end type
type st_batch_msg from u_st within w_main_bascan
end type
type st_pages_in_batch from u_st within w_main_bascan
end type
type st_local_office from u_st within w_main_bascan
end type
type st_division from u_st within w_main_bascan
end type
type st_company from u_st within w_main_bascan
end type
type st_doc_code from u_st within w_main_bascan
end type
type st_doc_desc from u_st within w_main_bascan
end type
type st_batch_id from u_st within w_main_bascan
end type
type cb_start_scan from u_cb within w_main_bascan
end type
type gb_scan from u_gb within w_main_bascan
end type
type ole_browser from olecustomcontrol within w_main_bascan
end type
type dw_batch_info from u_dw within w_main_bascan
end type
type gb_batch from u_gb within w_main_bascan
end type
type cb_review from u_cb within w_main_bascan
end type
type ole_adobereader from olecustomcontrol within w_main_bascan
end type
end forward

global type w_main_bascan from w_master
integer x = 0
integer y = 0
integer width = 4745
integer height = 3068
boolean center = true
event ue_new_batch ( )
event ue_scan ( )
event ue_review ( )
event ue_delete_document ( )
event ue_delete_batch ( )
event ue_finalize ( )
event ue_reset_batch ( )
cbx_one cbx_one
uo_pb_h uo_pb_h
cb_finalize cb_finalize
cb_delete_batch cb_delete_batch
uo_image_control uo_image_control
cb_delete cb_delete
em_page_display em_page_display
st_page_display st_page_display
st_scan_config st_scan_config
cb_modify_batch_settings cb_modify_batch_settings
sle_division sle_division
sle_pages_in_batch sle_pages_in_batch
sle_local_office sle_local_office
sle_company sle_company
sle_doc_code sle_doc_code
sle_doc_desc sle_doc_desc
sle_batch_id sle_batch_id
cb_create_batch cb_create_batch
st_batch_msg st_batch_msg
st_pages_in_batch st_pages_in_batch
st_local_office st_local_office
st_division st_division
st_company st_company
st_doc_code st_doc_code
st_doc_desc st_doc_desc
st_batch_id st_batch_id
cb_start_scan cb_start_scan
gb_scan gb_scan
ole_browser ole_browser
dw_batch_info dw_batch_info
gb_batch gb_batch
cb_review cb_review
ole_adobereader ole_adobereader
end type
global w_main_bascan w_main_bascan

type prototypes

end prototypes

type variables
BOOLEAN ib_image_retrieved
BOOLEAN ib_new_batch_created
BOOLEAN ib_batch_scanned
str_document istr_document

string is_ip, is_user, is_app
end variables

forward prototypes
public function string of_get_current_dir ()
public subroutine wf_progressbar (boolean ab_state)
public function integer of_registerhost ()
public function integer of_unregisterhost ()
end prototypes

event ue_new_batch();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*  03/26/2021 SBW TPR 47353  - Replace SQLCA with gnv_tr_db2                                                                           *
*  07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
********************************************************************************
*  Comments                                                                    *
*  07/28/2021  DBE  TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes added check to see if batch = pages and set merge
*   08/17/2021  DBE  TPR 47467 EOG-3345.2 - Fix - Bscan (populate oper id, remove msg)
*                                                                              *
*                                                                              *
*******************************************************************************/


integer li_rc
long ll_row_count



// Check to see if a new batch was created before attempting to
// Create another one.  If the user wants to continue, then the
// Old batch should be deleted.  
IF ib_new_batch_created THEN
 	li_rc = MessageBox("User", "You have already created a new batch.~n~r" + &
	                   "If you choose to continue, the current batch record~r~n" + &
				          "will be deleted.  Do you wish to continue?", Question!, YesNo!, 2)
   IF li_rc = 1 THEN
		
	ELSE
		RETURN
	END IF
	
END IF


// open the new batch window, which will create the batch control record, and
// return info about the batch that was just created
open(w_rs_new_batch)

istr_document = Message.of_GetPowerObjectParm()

if istr_document.l_batch_id = 0 then
	RETURN 
end if

string ls_string
ls_string = ' '

IF NOT IsValid(istr_document) THEN RETURN

// If a valid batch id was returned, then setup all the controls
// to allow scanning
IF NOT IsNull(istr_document.l_batch_id) THEN
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for dw_batch_info
//	dw_batch_info.of_SetTransObject(SQLCA)
     dw_batch_info.SetTransObject(gnv_tr_db2)
	ll_row_count = dw_batch_info.Retrieve(istr_document.l_batch_id)
	
	IF ll_row_count > 0 THEN
		//TPR 35380, Start
		STRING ls_filter, ls_company_num
		LONG ll_result 
		DATAWINDOWCHILD ldwc_division, ldwc_local_office
		ls_company_num = dw_batch_info.GetItemString(1, "batch_company_num")
    	ls_filter = "company_num = '" + Trim(ls_company_num) + "'"

		dw_batch_info.GetChild ("batch_division_num", ldwc_division)
		//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for ldwc_division
		ldwc_division.SetTransobject(gnv_tr_db2)
		ldwc_division.Retrieve()
		ll_result = ldwc_division.SetFilter(ls_filter)
		ll_result = ldwc_division.Filter()
				
		dw_batch_info.GetChild ("batch_local_office_code", ldwc_local_office)
		//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for ldwc_local_office
		ldwc_local_office.SetTransObject(gnv_tr_db2)
		ldwc_local_office.Retrieve()
		ll_result = ldwc_local_office.SetFilter(ls_filter)
		ll_result = ldwc_local_office.Filter()
		
		//TPR 35380, End
				
		dw_batch_info.SetItem(1, 'document_desc', istr_document.s_document_desc)
		dw_batch_info.SetItem(1, 'document_code', istr_document.s_document_code)
		cb_start_scan.Enabled    = TRUE
		cb_start_scan.Visible    = TRUE
		cb_delete_batch.Enabled  = TRUE
		uo_image_control.Visible = FALSE
		ib_new_batch_created     = TRUE
		ib_batch_scanned         = FALSE
		dw_batch_info.Visible    = TRUE
		// 07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
		IF istr_document.i_pages_in_batch = istr_document.i_pgs_per_document THEN
			cbx_one.enabled = FALSE
			cbx_one.checked = TRUE
		ELSE
			cbx_one.enabled = FALSE
			cbx_one.checked = FALSE			
		END IF		
	ELSE
		cbx_one.enabled = FALSE		
		cbx_one.checked = FALSE					
		cb_start_scan.Enabled = FALSE
		ib_new_batch_created  = FALSE
		ib_batch_scanned      = FALSE
		dw_batch_info.Visible = FALSE
	END IF
END IF

// 07/28/2021  DBE  TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes added check to see if batch = pages and set merge
long li_pages_in_batch, li_pages_per_document, li_mergeit
li_pages_in_batch =  istr_document.i_pages_in_batch 
li_pages_per_document = istr_document.i_pgs_per_document

//  08/17/2021  DBE  TPR 47467 EOG-3345.2 - Fix - Bscan (populate oper id, remove msg)
// Removed Messages start
choose case true
	case li_pages_in_batch < li_pages_per_document
		li_mergeit = 1
		//messagebox('', 'Pages in Batch is < Pages per document.  Therefore, all scanned pages will be in one document')
	case li_pages_per_document = li_pages_in_batch 
		li_mergeit = 1		
		//messagebox('', 'Pages in Batch is = Pages per document.  Therefore, all scanned pages will be in one document')		
	case li_pages_per_document = 1 
		li_mergeit = 0		
		//messagebox('', "Pages per document is 1.  Therefore, all scanned pages will have it's own document")
	case else
		li_mergeit = 0
		//messagebox('', "Pages in Batch is <> Pages in document.  Therefore, each page in Scan will be have it's own document")	
end choose
// Removed Messages end

cbx_one.enabled = FALSE
if li_mergeit = 1 then 
	cbx_one.checked = true
else
	cbx_one.checked = false
end if
end event

event ue_scan();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  02/06/07   KJA  37930  Change the path for the bursting program batch file  *
*  06/13/07   SF   37930  Use gs_bscan_path when opening up files              *
*  12/08/14   RCB         Load blobs faster by reading PDF files in one fell   *
*                         fell swoop - instead of in chunks.                   *
*  01/19/16   RCB  44987  Use Adobe's LoadFile() method if configured to do so.*
*  08/24/16   RCB  45236  Delete the target file if it exists.                 *
*  12/30/16   RCB  45364  Increase the page numbering of bursted PDF's from 2  *
*                         to 3 digits (pls. refer to USD Incident 1423925).    *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
*  07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
*  03/08/2023  DBE TPR 47714 use ole not BATCH file
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*  Start the scanning process                                                  *
*******************************************************************************/
ContextKeyword lcx_key
n_cst_string lnv_string
n_cst_dirattrib   lnv_dirlist[]
INTEGER li_return
INTEGER li_pause_after
INTEGER li_merge
INTEGER li_pages
STRING ls_keyword
STRING ls_path_array []
STRING ls_message
STRING ls_dir
STRING ls_pause_after
STRING ls_windows_dir
STRING ls_filenameall, ls_file_name
STRING ls_file
//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
ls_filenameall = dw_batch_info.Object.batch_phys_loc [1]

// check if the pdf file exists
IF NOT FileExists( ls_filenameall ) THEN
	MessageBox("Scan Error", "The batch input file does not exist")
	RETURN
END IF

// get the name of the actual pdf file from the string
li_return = lnv_string.of_ParseToArray(ls_filenameall, "\", ls_path_array)

IF IsNull(li_return) THEN
	MessageBox("Scan Error", "Unable to determine file name for scanning")
	RETURN
END IF
ls_file_name = ls_path_array [li_return]


// make a temporary work directory under the system temp directory
// Utilize the TEMP environment variable 
li_return = this.GetContextService("ContextKeyword", lcx_key)

ls_keyword = 'TEMP'

li_return = lcx_key.GetContextKeywords(ls_keyword, ls_path_array)

IF li_return < 1 THEN
	MessageBox("Scan Error", "The TEMP environment variable needs to be set on this ~n~r &
	machine before scanning can continue,")
	RETURN
END IF
ls_path_array[1] = 'C:\CCS_TOOL_BSCAN\TEMP' // sengups1
IF FileExists(ls_path_array[1] + '\' + ls_file_name) THEN FileDelete(ls_path_array[1] + '\' + ls_file_name)	// RCB Begins/Ends, 08/24/2016 (TPR 45236)

// copy the file to the temporary directory
li_return = FileCopy ( ls_filenameall,  ls_path_array[1] + "\" + ls_file_name)

IF li_return <> 1 THEN
	IF li_return = -1 THEN
		ls_message = "Unable to open source file " + dw_batch_info.Object.batch_phys_loc [1]
	ELSE
		ls_message = "Unable to open dest file " + ls_path_array[1] + "\" + ls_file_name
	END IF
	
	MessageBox("Scan Error", ls_message)
	RETURN
END IF

int li_FileNum
string ls_lock_file
ls_lock_file = ls_path_array[1] + "\busy.$$$"
//li_FileNum = FileOpen( "C:\Temp\busy.$$$", LineMode!, Write!, LockWrite!, Replace! )
li_FileNum = FileOpen(ls_lock_file, LineMode!, Write!, LockWrite!, Replace! )
FileWrite(li_FileNum, "Busy as usual.")
FileClose(li_FileNum)

// Burst the pages 
string ls_command

ls_windows_dir = THIS.of_get_current_dir()

//    03/08/2023  DBE TPR 47714 use ole not BATCH file  START

ls_file = ls_windows_dir + '\' + 'Pdftk.exe '
if NOT fileexists (ls_file) then
	ls_file = gs_bscan_path + 'Pdftk.exe '
	if fileexists (ls_file) then
		Messagebox ( "" , 'File exists: ' + ls_file)
	else
		Messagebox ( "" , 'File does NOT exists: ' + ls_file + '. Pdftk.exe must be in the dir: ' + ls_windows_dir + ' or ' + gs_bscan_path)
		RETURN
	end if
end if

OleObject wsh
integer  li_rc

CONSTANT integer MAXIMIZED = 3
CONSTANT integer MINIMIZED = 2
CONSTANT integer NORMAL = 1
CONSTANT boolean WAIT = TRUE
CONSTANT boolean NOWAIT = FALSE

ls_command = ls_file + ' ' + ls_path_array[1] + '\' + ls_file_name + ' burst output ' + & 
					ls_path_array[1] + '\' + Left(ls_file_name, Pos(ls_file_name, '.') - 1) + '_pg%03d.pdf '


wsh = CREATE OleObject
li_rc = wsh.ConnectToNewObject( "WScript.Shell" )

li_rc = wsh.Run(ls_command, NORMAL, WAIT)

//    03/08/2023  DBE TPR 47714 use ole not BATCH file  END

IF li_rc <> 0 THEN
	MessageBox("Scan Error", "Unable to burst pdf into separate pages. Error code is " + string(li_rc))
	RETURN
END IF

// now delete the original pdf file from the temp director or it will cause problems when we image
IF NOT FileDelete(ls_path_array[1] + "\" + ls_file_name) THEN
	MessageBox("Scan Error", "Unable to delete " + ls_path_array[1] + "\" + ls_file_name)
	RETURN
END IF

// Now that all the preliminaries are done, lets go through the pdfs an put them in the image database
// Will need a separate SQL connection and such

n_cst_filesrv lnv_filesrv
f_SetFileSrv(lnv_filesrv, TRUE)

integer li_entries
string  ls_mask
ls_mask = ls_path_array[1] + "\" + left(ls_file_name, pos(ls_file_name, '.') - 1) + "*.pdf"

li_entries = lnv_filesrv.of_DirList (ls_mask, 0, lnv_dirlist)

// Now check the number of entries generated against the number of pages entered on
// the batch creation record.  If they aren't the same, then error message and exit

IF dw_batch_info.Object.batch_doc_counter [1] <> li_entries THEN
	li_return = MessageBox("Scan Error", "The number of pages in the batch do not match what you entered, do you wish to continue with: "+ string(li_entries) + " pages?", Question!, YesNo!, 2)
	
	IF li_return = 2 THEN RETURN
	
	 dw_batch_info.setitem(1, 'batch_doc_counter', li_entries)
	
END IF



// sort the list in alphabetical order, just to make sure we process it correctly
lnv_filesrv.of_SortDirList ( lnv_dirlist, 1, TRUE )

//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
//  If merged checked - Put all pages into one blob per document
IF cbx_one.checked then
	li_merge = 1
else
	li_merge = 0
END IF

// OK, NOW it's time to start loading this stuff up.
// 1. Read the image into a blob
// 2. Create a new document id - this is determined by the number of pages for each document.
// 3. insert the blob into the 
// 4. Create a new page and include the identity value from the image insert

blob 		lblb_image
integer  li_separator_pages
integer 	li_count
integer  li_pages_read
integer  li_doc_page_count
integer  li_batch_page_count
integer  li_document_count
long 		ll_file_size
long 		ll_identity
long     ll_separator_size, ll_separator_size_min, ll_separator_size_max

//Pause the display after every X page,
//0 will mean don't pause
decimal ll_pause_after
em_page_display.GetData(ll_pause_after)

li_document_count   = 0
li_separator_pages  = 0
li_doc_page_count   = 0
li_batch_page_count = 0 
cb_start_scan.Enabled = FALSE
cbx_one.enabled = FALSE

// RCB Begins, 12/08/2014
uo_pb_h.of_SetPosition(0)
uo_pb_h.of_SetText('')
wf_ProgressBar(TRUE)
// RCB Ends, 12/08/2014

//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
// if merging only do loop once otherwise add a page per document
if li_merge = 1 then
	li_pages = li_entries
	li_entries = 1
end if

// For each document in lnv_dirlist[]
FOR li_count = 1 to li_entries
	
	// set ib_image_retrieved = FALSE, it will be set to true at the end of 
	// ole_browser.documentcomplete
	ib_image_retrieved = FALSE
	
	// read the binary file into lblb_image
	// This has to be done before the browser is loaded, or it will
	// lock the file
	// RCB Begins, 12/08/2014
	// Load the blob faster by reading the PDF file in one fell swoop - instead of in chunks.
     //ll_file_size = lnv_filesrv.of_FileRead (ls_path_array[1] + "\" + lnv_dirlist[li_count].is_filename, lblb_image)
	
	uo_pb_h.of_SetPosition(Integer(li_count / li_entries * 100))
	uo_pb_h.of_SetText(String(uo_pb_h.hpb_1.Position) + '% Complete.')

	//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
	// if merging read the original multiple page document other read the individual pages
	if li_merge = 1 then
		li_filenum = FileOpen(ls_filenameall, StreamMode!, Read!)		
	else
		li_filenum = FileOpen(ls_path_array[1] + '\' + lnv_dirlist[li_count].is_filename, StreamMode!, Read!)
	end if
	IF li_filenum = -1 THEN
		MessageBox('Scan Error', 'Error opening file ' + ls_path_array[1] + '\' + lnv_dirlist[li_count].is_filename + '.')
		wf_ProgressBar(FALSE)
		RETURN
		
	ELSE
		ll_file_size = FileReadEx(li_filenum, lblb_image)
		FileClose(li_filenum)
		IF ll_file_size = -1 THEN
			MessageBox('Scan Error', 'Error reading file ' + ls_path_array[1] + '\' + lnv_dirlist[li_count].is_filename + '.')
			wf_ProgressBar(FALSE)
			RETURN
			
		END IF
		
	END IF

//	IF ll_file_size = -1 THEN
//	 MessageBox("Scan Error", "Error accessing file " + ls_path_array[1] + "\" + lnv_dirlist[li_count].is_filename )
//	 RETURN 
//	END IF
	// RCB Ends, 12/08/2014
	
	// load the image into the browser
	// RCB Begins, 01/19/2016 (TPR 44987)
	IF uo_image_control.of_getOLEControl() = 'ADOBE' THEN
		ole_adobeReader.Object.LoadFile(ls_path_array[1] + '\' + lnv_dirlist[li_count].is_filename)
	ELSE
	// RCB Ends, 01/19/2016
	    //  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
	    // if merging display original document otherwise display one page at a time
		if li_merge = 1 then
			ole_browser.Object.navigate(ls_filenameall)
		else
			ole_browser.Object.navigate(ls_path_array[1] + "\" + lnv_dirlist[li_count].is_filename)
		end if
		
		// set redraw to false on the control
		ole_browser.SetRedraw(FALSE)
		
		// now loop until the contol sets ib_image_retrieved to TRUE.  There will still be some
		// lag in the display
		DO UNTIL ib_image_retrieved
			yield()
		LOOP
		// After the image has been retrieve, then set the control back to active
		ole_browser.SetRedraw(TRUE)
		
	END IF
	
	//pause every X number of pages, just pause for 2 seconds and then continue on
	IF ll_pause_after > 0 THEN
		IF mod(li_count, ll_pause_after) = 0 THEN
			sleep(2)
		END IF
	END IF
		 
	// IF these are freeform documents, then get the size of the separator page
	// which will determine when we start a new document.
	
	// the min/max size on the separator will be 10%
	IF li_count = 1 THEN
		IF istr_document.i_pgs_per_document = 0 THEN
			ll_separator_size = ll_file_size
			ll_separator_size_min = ll_file_size * .9
			ll_separator_size_max = ll_file_size * 1.1
		END IF
	END IF
	
	// Check to see if we have a separtor page; if so
	// add to the count of separators and create a new document and
	// discard the separator
//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes start removing separator page
//	IF istr_document.i_pgs_per_document = 0 AND &
//		ll_file_size >= ll_separator_size_min AND &
//		ll_file_size <= ll_separator_size_max THEN
//		
//		li_separator_pages = li_separator_pages + 1
//		
//		IF li_count > 1 THEN
//			gnv_image_cntrl.of_update_doc_pages(li_doc_page_count)
//		END IF
//		
//		li_return = gnv_image_cntrl.of_new_document(dw_batch_info.Object.document_code [1], 0, " ", dw_batch_info.Object.batch_create_dt [1] )
//		
//		li_doc_page_count = 0
//		li_document_count = li_document_count + 1
//		
//		CONTINUE
//		
//	END IF
//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes END separator page
	
	// If the pages per document are fixed, determine if we need to start a new document
	// Also, if it is the first page of the scan, then create a new document too!
	IF istr_document.i_pgs_per_document > 0  THEN
		
		IF istr_document.i_pgs_per_document = 1 OR &
			MOD(li_count - 1, istr_document.i_pgs_per_document) = 0  THEN	
			
			gnv_image_cntrl.of_update_doc_pages(li_doc_page_count)
			
			gnv_image_cntrl.of_new_document(dw_batch_info.Object.document_code [1], istr_document.i_pgs_per_document, " ", dw_batch_info.Object.batch_create_dt [1] )
			li_doc_page_count = 0
			li_document_count = li_document_count + 1
			
		END IF
		
	END IF

	ll_identity = gnv_image_cntrl.of_insert_image(lblb_image)
	
	li_doc_page_count = li_doc_page_count + 1
	li_batch_page_count = li_batch_page_count + 1	
	
	
	//**********************  creates new document id
	gnv_image_cntrl.of_new_document_page(li_doc_page_count, istr_document.i_scan_dpi, " ", lnv_dirlist[li_count].is_filename, ll_identity)
NEXT

wf_ProgressBar(FALSE)	// RCB Begins/Ends, 12/08/2014

// RFM 8.29
//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes if merging set page count to 1
if li_merge = 1 then 
	li_doc_page_count = 1 
end if
gnv_image_cntrl.of_update_doc_pages(li_doc_page_count)

//li_page_count = li_page_count - li_separator_pages
//gnv_image_cntrl.of_update_doc_pages(li_doc_page_count - 1)
gnv_image_cntrl.of_update_batch_status_doc_count('BS', li_batch_page_count )

//TPR 37930, ole_browser.Object.navigate("C:\bscan\scan_complete.html")
// RCB Begins, 01/19/2016 (TPR 44987)
//IF uo_image_control.of_getOLEControl() = 'ADOBE' THEN
//	ole_adobeReader.Object.LoadFile(gs_bscan_path + 'scan_complete.pdf')
//ELSE
//// RCB Ends, 01/19/2016
//	ole_browser.Object.navigate(gs_bscan_path + "scan_complete.html")  //TPR 37930
//	ib_image_retrieved = FALSE
//	DO UNTIL ib_image_retrieved
//		yield()
//	LOOP
//	
//END IF

ls_dir = ls_path_array[1] + "\*_pg*.pdf"
li_entries = lnv_filesrv.of_DirList(ls_dir, 0, lnv_dirlist)

FOR li_count = 1 to li_entries
	
	FileDelete(ls_path_array[1] + "\" + lnv_dirlist[li_count].is_filename)
	
NEXT

// 07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
MessageBox("Scan", "Scanning Results~n~r" + &
                   "Documents Scanned: "  + string (li_document_count) + "~n~r" + &
						 "Pages Scanned    : "  + string (li_pages) + "~n~r"  + &
						 "Separator Pages  : "  + string(li_separator_pages))

//Set batch status to scanned
ib_batch_scanned		 = TRUE 
ib_new_batch_created  = FALSE
cb_start_scan.Enabled = FALSE
// 07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
cbx_one.enabled = FALSE
cb_review.Enabled 	 = TRUE
cb_finalize.Enabled 	 = TRUE

end event

event ue_review();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/19/06   SF   35380  Comment out cb_review.enabled                        *
*  01/19/16   RCB  44987  Pass Adobe's PDF Reader OLE ActiveX control if       *
*                         configured to do so.                                 *
********************************************************************************
*  Comments                                                                    *
*  This allows the user to review the documents that were just scanned         *
*                                                                              *
*******************************************************************************/
pointer oldpointer //TPR 35380
oldpointer = SetPointer(HourGlass!)  //TPR 35380

// RCB Begins, 01/19/2016 (TPR 44987)
IF uo_image_control.of_getOLEControl() = 'ADOBE' THEN
	uo_image_control.of_retrieve(gnv_image_cntrl.of_get_Batch_ID(), ole_adobeReader)
ELSE
// RCB Ends, 01/19/2016
	uo_image_control.of_retrieve(gnv_image_cntrl.of_get_batch_id(), ole_browser)
	
END IF

// RCB Begins, 12/09/2014
// Allow navigation only if there are rows to navigate 
// to - otherwise we will get runtime error(s).
IF uo_image_control.ids_batch_info.RowCount() > 0 THEN
// RCB Ends, 12/09/2014
	uo_image_control.Visible = TRUE
END IF
//TPR35390, cb_review.Enabled = FALSE

SetPointer(oldpointer)  //TPR 35380

end event

event ue_delete_document();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*  03/26/2021 SBW TPR 47391  - Replace pa_A0001402 with DBSD1402
                             TPR 47391  - Replace SQLCA with gnv_tr_db2                                                                            *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
********************************************************************************
*  Comments                                                                    *
*  Delete a document from a batch                                              *
*                                                                              *
*******************************************************************************/
int   li_ret
double  ll_doc_id

ll_doc_id = uo_image_control.of_get_doc_id()

li_ret = MessageBox("Scan", "Do you really want to delete document #" + string(ll_doc_id) + " from this batch", Question!, YesNo!, 1)

IF li_ret = 2 THEN RETURN

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001402 with DBSD1402
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1402 PROCEDURE FOR DBSD1402
        p_lvi_doc_id = :ll_doc_id
USING gnv_tr_db2;

EXECUTE DBSD1402;

IF gnv_tr_db2.SQLCode <> 0 AND &
   gnv_tr_db2.SQLCode <> 100 THEN
	MessageBox("Scan", "There was an error deleting you document" + "~n~r" + &
	            "Error Text: " + gnv_tr_db2.SQLErrText + "~n~r" + &
					"Error Num : " + string(gnv_tr_db2.SQLDBCode))
END IF

// remove the document from the listing of documents associated with the batch

uo_image_control.of_remove_document(ll_doc_id)

//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes add close proc									  
Close DBSD1402;

end event

event ue_delete_batch();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*  04/20/06   SF   35380  Set Pointer              
*  03/26/2021 SBW TPR 47391  - Replace pa_A0001403 with DBSD1403
                             TPR 47391  - Replace SQLCA with gnv_tr_db2   *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes 
********************************************************************************
*  Comments                                                                    *
*  This event deletes all items associated with a batch                        *
*                                                                              *
*******************************************************************************/
int   li_ret
double  ll_batch_id
pointer oldpointer //TPR 35380

oldpointer = SetPointer(HourGlass!)  //TPR 35380

ll_batch_id = dw_batch_info.GetItemNumber(1, 'batch_id')
li_ret = MessageBox("Scan", "Do you really want to delete batch # " + string(ll_batch_id), Question!, YesNo!, 1)

IF li_ret = 2 THEN RETURN


//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001403 with DBSD1403
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1403 PROCEDURE FOR DBSD1403
    p_lvi_batch_id = :ll_batch_id
USING gnv_tr_db2;

EXECUTE DBSD1403;

IF gnv_tr_db2.SQLCode <> 0 AND &
   gnv_tr_db2.SQLCode <> 100 THEN
	MessageBox("Scan", "There was an error deleting you batch" + "~n~r" + &
	            "Error Text: " + gnv_tr_db2.SQLErrText + "~n~r" + &
					"Error Num : " + string(gnv_tr_db2.SQLDBCode) + "~n~r" + &
					"SQL Code:   " + string(gnv_tr_db2.SQLCode))
ELSE
	MessageBox ("Scan", "Delete batch successful.")
END IF

SetPointer(oldpointer)  //TPR 35380

//  06/21/2021 DTB TPR 47353  - Converting to DB2 changes add close proc
CLOSE DBSD1403;

TriggerEvent("ue_reset_batch")
end event

event ue_finalize();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/20/06   SF   35380  Set Pointer                                          *
*  06/21/07   SF   39058  Reset doc ids numbers to zero, after we finalize
*                         This is done, in case user wants to go right
*                         into creating a new batch.
*  03/26/2021 SBW TPR 47353  - Replace SQLCA with gnv_tr_db2
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
********************************************************************************
*  Comments                                                                    *
*  Prints a 'receipt' to be used later for the indexing application            *
*                                                                              *
*******************************************************************************/

long ll_row_count, ll_rc
pointer oldpointer //TPR 35380

oldpointer = SetPointer(HourGlass!)  //TPR 35380

cb_start_scan.Enabled 	 = FALSE
cb_review.Enabled 		 = FALSE
cb_finalize.Enabled 		 = FALSE
uo_image_control.Visible = FALSE

n_ds  lds_report

lds_report = CREATE n_ds

lds_report.DataObject = 'd_batch_report'
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for d_batch_report
//lds_report.of_SetTransObject(gnv_tr_db2)
lds_report.SetTransObject(gnv_tr_db2)

ll_row_count = lds_report.Retrieve(istr_document.l_batch_id)

lds_report.Print()

SetPointer(oldpointer)  //TPR 35380
MessageBox ("Finalize", "Finalize complete.") //TPR 35380

//TPR 39058, Reset id values
ll_rc = gnv_image_cntrl.of_reset_doc_ids()  //TPR 39058
end event

event ue_reset_batch();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
* 07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*  Reset the controls on the window
*******************************************************************************/

dw_batch_info.reset()
cb_delete_batch.Enabled  = FALSE
dw_batch_info.Visible 	 = FALSE
cb_start_scan.Visible 	 = TRUE
cb_start_scan.Enabled 	 = FALSE
cb_finalize.Enabled = FALSE
cb_review.Visible 		 = TRUE    //TPR 35380
cb_review.Enabled        = FALSE   //TPR 35380
cb_delete.Visible 		 = FALSE
uo_image_control.Visible = FALSE
ib_new_batch_created     = FALSE
// 07/14/2021  DTB TPR 47353 EOG-3345.2 - Imaging - PB Bscan Changes
cbx_one.checked = FALSE
cbx_one.enabled = FALSE

end event

public function string of_get_current_dir ();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*                                                                              *
********************************************************************************
*  Comments                                                                    *
*  Call the windows function GetWindowsDirectoryA to get the top level windows *
*  directory                                                                   *
*                                                                              *
*******************************************************************************/

ulong l_buf
string windir

l_buf = 144
windir = space(144)
GetWindowsDirectoryA(windir, l_buf) 

return trim(windir) + '\system32'
end function

public subroutine wf_progressbar (boolean ab_state);// ==========================================
// WHEN        WHO  WHAT
// ----------  ---  -------------------------
// 12/08/2014  RCB  Turn on/off progress bar.
// ==========================================

uo_pb_h.Visible = ab_state
uo_pb_h.Visible = ab_state

// as well as certain controls.
em_page_display.Enabled = NOT ab_state
cb_modify_batch_settings.Enabled = NOT ab_state
cb_create_batch.Enabled = NOT ab_state
cb_delete_batch.Enabled = NOT ab_state
end subroutine

public function integer of_registerhost ();
/////////////////////////////////////////////////////////////////////////
//
//	of_RegisterHost
// 05/10/2022  DBE  TPR 47714 CWR 3590, Add Host Data Log logic to BSCAN
/////////////////////////////////////////////////////////////////////////

DATETIME ldt_today
STRING	ls_user
STRING  ls_machine
STRING  ls_server
STRING ls_host
LONG	ll_buffer
LONG ll_return
LONG ll_rtn

// The buffer must be initialized with enough characters, spaces, to hold the entire user_id.  Nine (9) spaces
// are needed to return an eight character user_id
// 03/08/2023  DBE  TPR 47714 use gs_user_id NOT external fx: GetUserNameA 
ls_user	= gs_user_id

ll_buffer = 255
ls_machine = space(ll_buffer)
GetComputerNameA(ls_machine, ll_buffer)

ldt_today = Datetime( Today ( ) , Now ( )) 

//hardcode the ip address
is_ip = '999.99.999.9'
is_user = UPPER( mid( ls_user, 1, 9) )
is_app = 'BSC ' + gnv_tr_db2.of_getschema ( ) 
ls_host = 'PB12-'+ls_machine

// Declare database procedure to send host info to db
DECLARE RegWorkstation procedure for DBSA1656
				@machine_name_id	= :ls_host,
				@ip_address_id 	= :is_ip,
				@port_num 			= 100,
				@user_id 			= :is_User,
				@host_maint_date 	= :ldt_Today,
				@app_server_name	= :is_app
		USING gnv_tr_db2;	

// Register this hosts information in the broadcast database
execute RegWorkstation;

// error checking
if gnv_tr_db2.sqlcode <> 0 and gnv_tr_db2.sqlcode <> 100 then 
	// 0 - success - 100 - EOF
	messagebox("Register Error", &
			"Error #" + string(gnv_tr_db2.sqldbcode) + " registering workstation~r~n" + gnv_tr_db2.sqlerrtext)
	ll_Return = -1
end if

Fetch RegWorkstation into :ll_rtn;

if ll_rtn <> 0 THEN
	messagebox("Register Error-Return from: DBSA1656", &
			"Error #" + string(ll_rtn) + " registering workstation")
	ll_Return = -1	
end if

return ll_Return

end function

public function integer of_unregisterhost ();/////////////////////////////////////////////////////////////////////////
//
//	of_UnRegisterHost
// 05/10/2022  DBE  TPR 47714 CWR 3590, Add Host Data Log logic to BSCAN
/////////////////////////////////////////////////////////////////////////

DECLARE UnRegWorkstation procedure for DBSA1657
		p_ip_address_id = :is_ip,
		p_user_id = :is_user,
		p_app_server_name = :is_app
		USING gnv_tr_db2;	

//// Register this hosts information in the broadcast database
execute UnRegWorkstation;

Return 0
end function

on w_main_bascan.create
int iCurrent
call super::create
this.cbx_one=create cbx_one
this.uo_pb_h=create uo_pb_h
this.cb_finalize=create cb_finalize
this.cb_delete_batch=create cb_delete_batch
this.uo_image_control=create uo_image_control
this.cb_delete=create cb_delete
this.em_page_display=create em_page_display
this.st_page_display=create st_page_display
this.st_scan_config=create st_scan_config
this.cb_modify_batch_settings=create cb_modify_batch_settings
this.sle_division=create sle_division
this.sle_pages_in_batch=create sle_pages_in_batch
this.sle_local_office=create sle_local_office
this.sle_company=create sle_company
this.sle_doc_code=create sle_doc_code
this.sle_doc_desc=create sle_doc_desc
this.sle_batch_id=create sle_batch_id
this.cb_create_batch=create cb_create_batch
this.st_batch_msg=create st_batch_msg
this.st_pages_in_batch=create st_pages_in_batch
this.st_local_office=create st_local_office
this.st_division=create st_division
this.st_company=create st_company
this.st_doc_code=create st_doc_code
this.st_doc_desc=create st_doc_desc
this.st_batch_id=create st_batch_id
this.cb_start_scan=create cb_start_scan
this.gb_scan=create gb_scan
this.ole_browser=create ole_browser
this.dw_batch_info=create dw_batch_info
this.gb_batch=create gb_batch
this.cb_review=create cb_review
this.ole_adobereader=create ole_adobereader
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.cbx_one
this.Control[iCurrent+2]=this.uo_pb_h
this.Control[iCurrent+3]=this.cb_finalize
this.Control[iCurrent+4]=this.cb_delete_batch
this.Control[iCurrent+5]=this.uo_image_control
this.Control[iCurrent+6]=this.cb_delete
this.Control[iCurrent+7]=this.em_page_display
this.Control[iCurrent+8]=this.st_page_display
this.Control[iCurrent+9]=this.st_scan_config
this.Control[iCurrent+10]=this.cb_modify_batch_settings
this.Control[iCurrent+11]=this.sle_division
this.Control[iCurrent+12]=this.sle_pages_in_batch
this.Control[iCurrent+13]=this.sle_local_office
this.Control[iCurrent+14]=this.sle_company
this.Control[iCurrent+15]=this.sle_doc_code
this.Control[iCurrent+16]=this.sle_doc_desc
this.Control[iCurrent+17]=this.sle_batch_id
this.Control[iCurrent+18]=this.cb_create_batch
this.Control[iCurrent+19]=this.st_batch_msg
this.Control[iCurrent+20]=this.st_pages_in_batch
this.Control[iCurrent+21]=this.st_local_office
this.Control[iCurrent+22]=this.st_division
this.Control[iCurrent+23]=this.st_company
this.Control[iCurrent+24]=this.st_doc_code
this.Control[iCurrent+25]=this.st_doc_desc
this.Control[iCurrent+26]=this.st_batch_id
this.Control[iCurrent+27]=this.cb_start_scan
this.Control[iCurrent+28]=this.gb_scan
this.Control[iCurrent+29]=this.ole_browser
this.Control[iCurrent+30]=this.dw_batch_info
this.Control[iCurrent+31]=this.gb_batch
this.Control[iCurrent+32]=this.cb_review
this.Control[iCurrent+33]=this.ole_adobereader
end on

on w_main_bascan.destroy
call super::destroy
destroy(this.cbx_one)
destroy(this.uo_pb_h)
destroy(this.cb_finalize)
destroy(this.cb_delete_batch)
destroy(this.uo_image_control)
destroy(this.cb_delete)
destroy(this.em_page_display)
destroy(this.st_page_display)
destroy(this.st_scan_config)
destroy(this.cb_modify_batch_settings)
destroy(this.sle_division)
destroy(this.sle_pages_in_batch)
destroy(this.sle_local_office)
destroy(this.sle_company)
destroy(this.sle_doc_code)
destroy(this.sle_doc_desc)
destroy(this.sle_batch_id)
destroy(this.cb_create_batch)
destroy(this.st_batch_msg)
destroy(this.st_pages_in_batch)
destroy(this.st_local_office)
destroy(this.st_division)
destroy(this.st_company)
destroy(this.st_doc_code)
destroy(this.st_doc_desc)
destroy(this.st_batch_id)
destroy(this.cb_start_scan)
destroy(this.gb_scan)
destroy(this.ole_browser)
destroy(this.dw_batch_info)
destroy(this.gb_batch)
destroy(this.cb_review)
destroy(this.ole_adobereader)
end on

event open;call super::open;/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*  01/19/16   RCB  44987  Do not show Microsoft's OLE ActiveX control if BScan *
*                         is configured to use Adobe's.  Show Adobe's instead. *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes 
*  05/10/2022  DBE  TPR 47714 CWR 3590, Add Host Data Log logic to BSCAN
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*                                                                              *
*******************************************************************************/

// RCB Begins, 01/19/2016 (TPR 44987)
//uo_image_control.of_setOLEControl(ProfileString(gnv_app.of_GetAppIniFile(), 'Preference', 'OLEControl', 'MICROSOFT'))		sengups1
uo_image_control.of_setOLEControl(ProfileString(gnv_app.of_GetAppIniFile(), 'Preference', 'OLEControl', 'ADOBE'))
IF uo_image_control.of_getOLEControl() = 'ADOBE' THEN
	ole_browser.Visible = FALSE
	ole_adobeReader.Visible = TRUE
END IF
// RCB Ends, 01/19/2016

// Set the resize characteristics of the application
this.of_SetBase(TRUE)
this.inv_base.of_center()

This.of_SetResize(TRUE)

this.inv_resize.of_SetOrigSize (this.width, this.height)


// Put the region in the title bar so we can tell where we're working at
THIS.Title ="CCS BScan" + ' - ' + ProfileString(gnv_app.of_GetUserIniFile(), "REGION","Default"," ")

// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes 
//Disable the Error search - there is no text file
gnv_app.of_SetError(FALSE)

// 05/10/2022  DBE  TPR 47714 CWR 3590, Add Host Data Log logic to BSCAN
of_registerhost ( ) 

end event

event close;call super::close;// 05/10/2022  DBE  TPR 47714 CWR 3590, Add Host Data Log logic to BSCAN
of_unregisterhost ( ) 
end event

type cbx_one from checkbox within w_main_bascan
integer x = 3342
integer y = 2320
integer width = 1189
integer height = 80
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long textcolor = 33554432
long backcolor = 67108864
string text = "Save Multiple Pages in one Document"
end type

type uo_pb_h from uo_progressbar_horizontal within w_main_bascan
boolean visible = false
integer x = 1170
integer y = 1392
integer taborder = 80
end type

on uo_pb_h.destroy
call uo_progressbar_horizontal::destroy
end on

type cb_finalize from u_cb within w_main_bascan
integer x = 4183
integer y = 2420
integer taborder = 140
boolean enabled = false
string text = "&Finalize"
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_finalize")
end event

type cb_delete_batch from u_cb within w_main_bascan
integer x = 3986
integer y = 1228
integer width = 471
integer taborder = 100
boolean enabled = false
string text = "Delete &Batch"
boolean cancel = true
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_delete_batch")
end event

type uo_image_control from uo_image_cntrl within w_main_bascan
boolean visible = false
integer x = 3282
integer y = 2600
integer taborder = 160
end type

on uo_image_control.destroy
call uo_image_cntrl::destroy
end on

type cb_delete from u_cb within w_main_bascan
boolean visible = false
integer x = 4023
integer y = 2560
integer taborder = 150
boolean enabled = false
string text = "&Delete"
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_delete_document")
end event

type em_page_display from u_em within w_main_bascan
integer x = 4073
integer y = 396
integer width = 329
integer height = 76
integer taborder = 40
alignment alignment = right!
string mask = "###0"
boolean spin = true
string minmax = "0~~1000"
end type

type st_page_display from u_st within w_main_bascan
integer x = 3401
integer y = 252
integer width = 658
integer height = 160
string text = "Pause after every # of pages while scanning:"
end type

type st_scan_config from u_st within w_main_bascan
integer x = 3401
integer y = 524
integer width = 1074
integer height = 192
string text = "Select the Modify Batch Scan Settings button to configure scanner settings for each type of batch."
end type

type cb_modify_batch_settings from u_cb within w_main_bascan
string tag = "Modify global setting for a document type."
integer x = 3662
integer y = 732
integer width = 544
integer taborder = 70
string text = "&Modify Batch Settings"
end type

event clicked;call super::clicked;OpenWithParm(w_rs_doc_settings, '')
end event

type sle_division from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 2208
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
borderstyle borderstyle = stylebox!
end type

type sle_pages_in_batch from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 2396
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
boolean displayonly = true
borderstyle borderstyle = stylebox!
end type

type sle_local_office from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 2300
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
borderstyle borderstyle = stylebox!
end type

type sle_company from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 2108
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
borderstyle borderstyle = stylebox!
end type

type sle_doc_code from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 2012
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
borderstyle borderstyle = stylebox!
end type

type sle_doc_desc from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 1916
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
borderstyle borderstyle = stylebox!
end type

type sle_batch_id from u_sle within w_main_bascan
boolean visible = false
integer x = 3877
integer y = 1824
integer width = 562
integer height = 76
integer taborder = 0
long backcolor = 67108864
borderstyle borderstyle = stylebox!
end type

type cb_create_batch from u_cb within w_main_bascan
integer x = 3365
integer y = 1228
integer width = 471
integer taborder = 90
string text = "&Create Batch"
boolean cancel = true
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_new_batch")
end event

type st_batch_msg from u_st within w_main_bascan
integer x = 3442
integer y = 1068
integer width = 910
integer height = 128
string text = "Select the Create New Batch button before scanning."
end type

type st_pages_in_batch from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 2400
integer width = 475
integer weight = 700
string text = "Pages in Batch"
end type

type st_local_office from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 2304
integer width = 366
integer weight = 700
string text = "Local Office"
end type

type st_division from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 2208
integer width = 329
integer weight = 700
string text = "Division"
end type

type st_company from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 2112
integer width = 329
integer weight = 700
string text = "Company"
end type

type st_doc_code from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 2016
integer width = 475
integer weight = 700
string text = "Document Code"
end type

type st_doc_desc from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 1920
integer width = 475
integer weight = 700
string text = "Document Desc."
end type

type st_batch_id from u_st within w_main_bascan
boolean visible = false
integer x = 3401
integer y = 1824
integer width = 329
integer weight = 700
string text = "Batch ID"
end type

type cb_start_scan from u_cb within w_main_bascan
integer x = 3314
integer y = 2420
integer width = 357
integer taborder = 110
boolean bringtotop = true
boolean enabled = false
string text = "&Scan"
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_scan")
end event

type gb_scan from u_gb within w_main_bascan
integer x = 3365
integer y = 188
integer width = 1134
integer height = 768
integer taborder = 0
string text = "Scan Configuration"
end type

type ole_browser from olecustomcontrol within w_main_bascan
event statustextchange ( string text )
event progresschange ( long progress,  long progressmax )
event commandstatechange ( long command,  boolean enable )
event downloadbegin ( )
event downloadcomplete ( )
event titlechange ( string text )
event propertychange ( string szproperty )
event beforenavigate2 ( oleobject pdisp,  any url,  any flags,  any targetframename,  any postdata,  any headers,  ref boolean cancel )
event newwindow2 ( ref oleobject ppdisp,  ref boolean cancel )
event navigatecomplete2 ( oleobject pdisp,  any url )
event documentcomplete ( oleobject pdisp,  any url )
event onquit ( )
event onvisible ( boolean ocx_visible )
event ontoolbar ( boolean toolbar )
event onmenubar ( boolean menubar )
event onstatusbar ( boolean statusbar )
event onfullscreen ( boolean fullscreen )
event ontheatermode ( boolean theatermode )
event windowsetresizable ( boolean resizable )
event windowsetleft ( long left )
event windowsettop ( long top )
event windowsetwidth ( long ocx_width )
event windowsetheight ( long ocx_height )
event windowclosing ( boolean ischildwindow,  ref boolean cancel )
event clienttohostwindow ( ref long cx,  ref long cy )
event setsecurelockicon ( long securelockicon )
event filedownload ( ref boolean cancel )
event navigateerror ( oleobject pdisp,  any url,  any frame,  any statuscode,  ref boolean cancel )
event printtemplateinstantiation ( oleobject pdisp )
event printtemplateteardown ( oleobject pdisp )
event updatepagestatus ( oleobject pdisp,  any npage,  any fdone )
event privacyimpactedstatechange ( boolean bimpacted )
integer x = 37
integer y = 32
integer width = 3218
integer height = 2796
integer taborder = 60
boolean focusrectangle = false
string binarykey = "w_main_bascan.win"
integer textsize = -8
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
end type

event documentcomplete(oleobject pdisp, any url);ib_image_retrieved = TRUE
end event

type dw_batch_info from u_dw within w_main_bascan
integer x = 3328
integer y = 1388
integer width = 1170
integer height = 896
integer taborder = 120
string dataobject = "d_batch_info"
boolean vscrollbar = false
boolean border = false
boolean ib_isupdateable = false
end type

type gb_batch from u_gb within w_main_bascan
integer x = 3305
integer y = 996
integer width = 1221
integer height = 1296
integer taborder = 0
string text = "Batch Statistics"
end type

type cb_review from u_cb within w_main_bascan
integer x = 3749
integer y = 2420
integer width = 347
integer taborder = 130
boolean bringtotop = true
boolean enabled = false
string text = "&Review"
end type

event clicked;call super::clicked;Parent.TriggerEvent("ue_review")
end event

type ole_adobereader from olecustomcontrol within w_main_bascan
event onerror ( )
event onmessage ( )
integer x = 37
integer y = 32
integer width = 3218
integer height = 2796
integer taborder = 50
borderstyle borderstyle = stylelowered!
boolean focusrectangle = false
string binarykey = "w_main_bascan.win"
integer binaryindex = 1
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long textcolor = 33554432
end type


Start of PowerBuilder Binary Data Section : Do NOT Edit
09w_main_bascan.bin 
2800000a00e011cfd0e11ab1a1000000000000000000000000000000000003003e0009fffe000000060000000000000000000000010000000100000000000010000000000200000001fffffffe0000000000000000fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffdfffffffefffffffefffffffeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff006f00520074006f004500200074006e00790072000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000050016ffffffffffffffff000000010000000000000000000000000000000000000000000000000000000069e0c3d001dc20f000000003000001800000000000500003004f0042005800430054005300450052004d0041000000000000000000000000000000000000000000000000000000000000000000000000000000000102001affffffff00000002ffffffff000000000000000000000000000000000000000000000000000000000000000000000000000000000000009c00000000004200500043004f00530058004f00540041005200450047000000000000000000000000000000000000000000000000000000000000000000000000000000000001001affffffffffffffff000000038856f96111d0340ac0006ba9a205d74f0000000069e09cc001dc20f069e0c3d001dc20f0000000000000000000000000004f00430054004e004e00450053005400000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001020012ffffffffffffffffffffffff000000000000000000000000000000000000000000000000000000000000000000000000000000030000009c000000000000000100000002fffffffe0000000400000005fffffffeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff
2Dffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff0000004c000048c30000483e0000000000000000000000000000000000000000000000000000004c0000000000000000000000010057d0e011cf3573000869ae62122e2b00000008000000000000004c0002140100000000000000c0460000000000008000000000000000000000000000000000000000000000000000000000000000000000000000000001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000004c000048c30000483e0000000000000000000000000000000000000000000000000000004c0000000000000000000000010057d0e011cf3573000869ae62122e2b00000008000000000000004c0002140100000000000000c046000000000000800000000000000000000000000000000000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000a00e011cfd0e11ab1a1000000000000000000000000000000000003003e0009fffe000000060000000000000000000000010000000100000000000010000000000200000001fffffffe0000000000000000fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffdfffffffefffffffefffffffeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff006f00520074006f004500200074006e00790072000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000050016ffffffffffffffff000000010000000000000000000000000000000000000000000000000000000069e1ae3001dc20f000000003000000800000000000500003004f0042005800430054005300450052004d0041000000000000000000000000000000000000000000000000000000000000000000000000000000000102001affffffff00000002ffffffff000000000000000000000000000000000000000000000000000000000000000000000000000000000000000c00000000004200500043004f00530058004f00540041005200450047000000000000000000000000000000000000000000000000000000000000000000000000000000000001001affffffffffffffff00000003000000000000000000000000000000000000000069e1ae3001dc20f069e1ae3001dc20f00000000000000000000000000042005000550053005000500052004f
2B004900540054005300450052004d0041004e0049005400490000000000000000000000000000000000000000000000000102002affffffffffffffffffffffff000000000000000000000000000000000000000000000000000000000000000000000000000000010000001000000000fffffffefffffffeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff00000e00000048c30000484400000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000ca8a978011cf280d45444da2000054530000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
19w_main_bascan.bin 
End of PowerBuilder Binary Data Section : No Source Expected After This Point
