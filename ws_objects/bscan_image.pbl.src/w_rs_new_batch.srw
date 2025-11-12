$PBExportHeader$w_rs_new_batch.srw
forward
global type w_rs_new_batch from w_response
end type
type cb_cancel from u_cb within w_rs_new_batch
end type
type cb_ok from u_cb within w_rs_new_batch
end type
type dw_addl_info from u_dw within w_rs_new_batch
end type
type dw_doc_type from u_dw within w_rs_new_batch
end type
type dw_company from u_dw within w_rs_new_batch
end type
type gb_1 from groupbox within w_rs_new_batch
end type
end forward

global type w_rs_new_batch from w_response
integer width = 3026
integer height = 2284
string title = "New Batch Information"
event ue_validate ( )
cb_cancel cb_cancel
cb_ok cb_ok
dw_addl_info dw_addl_info
dw_doc_type dw_doc_type
dw_company dw_company
gb_1 gb_1
end type
global w_rs_new_batch w_rs_new_batch

type variables
boolean ib_close
end variables

event ue_validate();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/19/06   SF   35380  Check for batch description                          *
*  02/06/07   KJA  37930  Add logic and display message if the pathname plus   *
*                         the filename is over 64 characters long              *                                                                              *
* 07/14/2021 DBE TPR 47353  EOG-3345.2 - Imaging - PB Bscan Changes
* 03/08/2023  DBE TPR 47714  On cancel set batch id = 0
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*                                                                              *
*******************************************************************************/
date   	ld_batch_date
datetime ldt_create_date
datetime ldt_batch_date
string 	ls_company_num
string 	ls_division_num
string 	ls_local_office
string 	ls_batch_location
string   ls_description
string	ls_machine
long   	ll_row
long     ll_buffer
integer  li_pages_in_batch
integer	li_pages_per_document
integer  li_rc
double 		ll_batch_id
str_document lstr_document
string	ls_batch_desc	//TPR 35380

IF dw_addl_info.Event pfc_AcceptText(FALSE) <> 1 THEN RETURN

IF dw_company.Event pfc_AcceptText(FALSE) <> 1 THEN RETURN

// check company number
ls_company_num = dw_company.GetItemString(1, 'company_num')
IF IsNull(ls_company_num) OR TRIM(ls_company_num) = '' THEN
	MessageBox("Error", "You must select a company Number")
	dw_company.SetFocus()
	dw_company.SetColumn('company_num')
	RETURN
END IF

// Check division_num
ls_division_num = dw_company.GetItemString(1, 'division_num')
IF IsNull(ls_division_num) OR TRIM(ls_division_num) = '' THEN
	MessageBox("Error", "You must select a division number")
	dw_company.SetFocus()
	dw_company.SetColumn('division_num')
	RETURN
END IF

// check local_office
ls_local_office = dw_company.GetItemString(1, 'local_office')
IF IsNull(ls_local_office) OR TRIM(ls_local_office) = '' THEN
	MessageBox("Error", "You must select a local office")
	dw_company.SetFocus()
	dw_company.SetColumn('local_office')
	RETURN
END IF

// check to see that a document type has been selected
ll_row = dw_doc_type.GetRow()
IF IsNULL(ll_row) OR ll_row = 0 THEN
	
	MessageBox("Error", "You must select a document type to process")
	dw_doc_type.SetFocus()
	RETURN
	
END IF

lstr_document.s_document_desc = dw_doc_type.GetItemString(ll_row, 'doc_type_name')
lstr_document.s_document_code = dw_doc_type.GetItemString(ll_row, 'doc_type_code')
lstr_document.i_scan_dpi      = dw_doc_type.GetItemNumber(ll_row, 'scan_dpi')

// check batch_date
ld_batch_date = dw_addl_info.GetItemDate(1, 'batch_date')
IF IsNull(ld_batch_date) THEN
	MessageBox("Error", "You must select a batch date")
	dw_addl_info.SetFocus()
	dw_addl_info.SetColumn('batch_date')
	RETURN
END IF

// check batch_location
ls_batch_location = dw_addl_info.GetItemString(1, 'batch_location')
IF IsNull(ls_batch_location) OR TRIM(ls_batch_location) = '' THEN
	MessageBox("Error", "You must supply a batch location")
	dw_addl_info.SetFocus()
	dw_addl_info.SetColumn('batch_location')
	RETURN
ELSE
  // TPR 37930 {start}
  IF LEN(ls_batch_location) > 64 THEN
    MessageBox('Warning', 'The Batch Location (pathname and filename) cannot be more than 64 characters long', StopSign!, OK!)
    dw_addl_info.SetFocus()
    dw_addl_info.SetColumn('batch_location')
    RETURN
  END IF
  // TPR 37930 {end}
END IF

lstr_document.s_batch_location = ls_batch_location

//-------------------------------------------------------------
// TPR 35380, Start, check batch description
//-------------------------------------------------------------
ls_batch_desc = dw_addl_info.GetItemString(1, 'batch_description')
IF IsNull(ls_batch_desc) OR TRIM(ls_batch_desc) = '' THEN
	MessageBox("Error", "You must supply a batch description")
	dw_addl_info.SetFocus()
	dw_addl_info.SetColumn('batch_description')
	RETURN
END IF
//-------------------------------------------------------------
// TPR 35380, End
//-------------------------------------------------------------

// check pages in batach
li_pages_in_batch = dw_addl_info.GetItemNumber(1, 'pages_in_batch')
IF IsNull(li_pages_in_batch) OR li_pages_in_batch = 0 THEN
	MessageBox("Error", "You must supply the number of pages in the batch")
	dw_addl_info.SetFocus()
	dw_addl_info.SetColumn('pages_in_batch')
	RETURN
END IF

//TPR 47353  07/14/2021 EOG-3345.2 - Imaging - PB Bscan Changes
lstr_document.i_pages_in_batch = li_pages_in_batch

// check pages_per_document
IF dw_addl_info.GetItemString(1, 'fixed_length_documents') = 'Y' THEN
	li_pages_per_document = dw_addl_info.GetItemNumber(1, 'pages_per_document')

	IF IsNull(li_pages_per_document) OR li_pages_per_document < 1 THEN
		MessageBox("Error", "You must supply the number of pages per document")	
		dw_addl_info.SetFocus()
		dw_addl_info.SetColumn('pages_per_document')
		RETURN
	END IF

ELSE
   li_pages_per_document = dw_doc_type.GetItemNumber(ll_row, 'pages_per_doc')
	string ls_msg
	ls_msg = "Document Type is defaulted to have " + Trim(String(li_pages_per_document)) + " pages per document."
	IF li_pages_per_document = 0 THEN
		ls_msg = ls_msg + "~r~nBecause it is Zero and you have not defined 'fixed page' information, a separator page will be required."
		ls_msg = ls_msg + "~r~nPlease Note:~r~nSeparate page must be 1st page in batch.  And after each document, excluding last document."
   	ls_msg = ls_msg + "  Also, when PDF file was created, Black 600 dpi should have been selected when documents were scanned.  It this was not done, re-scan documents to recreate PDF file."
	END IF
	MessageBox ("Bscan", ls_msg)
END IF

lstr_document.i_pgs_per_document = li_pages_per_document

ls_description = dw_addl_info.GetItemString(1, 'batch_description')

ll_buffer = 255
ls_machine = space(ll_buffer)
GetComputerNameA(ls_machine, ll_buffer)


ls_description = "scanned by: " + trim(gs_user_id) + " on machine " + trim(ls_machine) + ". " + ls_description

// if all the validation has happend, then create a new batch number
ll_batch_id = gnv_image_cntrl.of_new_batch_id()

IF ll_batch_id < 1 THEN
	MessageBox("Error", "Unable to obtain new batch id")
	RETURN
END IF

lstr_document.l_batch_id = ll_batch_id

ldt_create_date = datetime(Today(), Now())
ldt_batch_date = datetime(ld_batch_date)
//now create a new image_batch_cntrl record
li_rc = gnv_image_cntrl.of_new_image_batch_cntrl(ll_batch_id, &
                                                'XX', &
																ldt_batch_date, &
																ldt_create_date, &
																gnv_app.of_GetUserID(), &
																ls_company_num, &
																ls_division_num, &
																ls_local_office, &
																ls_batch_location, &
																ls_description, &
																li_pages_in_batch)


IF li_rc = 0 THEN
	MessageBox("Success", "Batch control record has been created")
ELSE
	MessageBox("Failure", "Unable to create batch control record")
END IF

// 03/08/2023  DBE TPR 47714  On cancel set batch id = 0
ib_close = true
Message.of_SetPowerObjectParm(lstr_document)
Trigger Event pfc_close()
end event

on w_rs_new_batch.create
int iCurrent
call super::create
this.cb_cancel=create cb_cancel
this.cb_ok=create cb_ok
this.dw_addl_info=create dw_addl_info
this.dw_doc_type=create dw_doc_type
this.dw_company=create dw_company
this.gb_1=create gb_1
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.cb_cancel
this.Control[iCurrent+2]=this.cb_ok
this.Control[iCurrent+3]=this.dw_addl_info
this.Control[iCurrent+4]=this.dw_doc_type
this.Control[iCurrent+5]=this.dw_company
this.Control[iCurrent+6]=this.gb_1
end on

on w_rs_new_batch.destroy
call super::destroy
destroy(this.cb_cancel)
destroy(this.cb_ok)
destroy(this.dw_addl_info)
destroy(this.dw_doc_type)
destroy(this.dw_company)
destroy(this.gb_1)
end on

event pfc_postopen;call super::pfc_postopen;/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                                                            *
*  12/08/14   RCB         Turn on the AutoSelect property of the following     *
*                         fields for easier navigation:                        *
*                            1) Pages In Batch                                 *
*                            2) Pages Per Document                             *
* 03/26/2021 SBW TPR 47353- Replace SQLCA with gnv_tr_db2
********************************************************************************
*  Comments                                                                    *
*                                                                              *
*                                                                              *
*******************************************************************************/

DataWindowChild ldwc_dddw
Int	li_rc
string ls_filter

this.of_SetBase(TRUE)
this.inv_base.of_center()

dw_company.Trigger Event pfc_addrow()
dw_addl_info.Trigger Event pfc_addrow()
dw_addl_info.Object.batch_date [1] = Today()

// RCB Begins, 12/08/2014
dw_addl_info.Object.pages_in_batch.Edit.AutoSelect = 'Yes'
dw_addl_info.Object.pages_per_document.Edit.AutoSelect = 'Yes'
// RCB Ends, 12/08/2014

li_rc = dw_company.Getchild('company_num', ldwc_dddw)

IF li_rc = 1 THEN
	dw_company.Event pfc_PopulateDDDW('company_num', ldwc_dddw)
END IF
//


li_rc = dw_company.Getchild('division_num', ldwc_dddw)

IF li_rc = 1 THEN
	dw_company.Event pfc_PopulateDDDW('division_num', ldwc_dddw)
END IF

ls_filter = "company_num = ' '"
ldwc_dddw.SetFilter(ls_filter)
ldwc_dddw.Filter()




li_rc = dw_company.Getchild('local_office', ldwc_dddw)

IF li_rc = 1 THEN
	dw_company.Event pfc_PopulateDDDW('local_office', ldwc_dddw)
END IF

ls_filter = "company_num = ' '"
ldwc_dddw.SetFilter(ls_filter)
ldwc_dddw.Filter()


dw_doc_type.of_SetRowSelect(TRUE)
dw_doc_type.of_SetSort(TRUE)
dw_doc_type.inv_sort.of_SetColumnHeader(TRUE)
dw_doc_type.inv_rowselect.of_SetStyle(0)
dw_doc_type.inv_rowselect.of_SetKeyboard (FALSE)

//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for dw_doc_type
//li_rc = dw_doc_type.of_SetTransObject(SQLCA)
li_rc = dw_doc_type.SetTransObject(gnv_tr_db2)
li_rc = dw_doc_type.of_Retrieve()

// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes
dw_doc_type.SetFilter(gs_doc_filter)
dw_doc_type.Filter()

IF li_rc > 0 THEN
	dw_doc_type.SelectRow(1, TRUE)
END IF


end event

event close;call super::close;// 03/08/2023  DBE TPR 47714  On cancel set batch id = 0
IF NOT ib_close THEN
	str_document lstr_document
	lstr_document.l_batch_id = 0
	Message.of_SetPowerObjectParm(lstr_document)
END IF
end event

type cb_cancel from u_cb within w_rs_new_batch
integer x = 1641
integer y = 2028
integer taborder = 60
string text = "&Cancel"
end type

event clicked;call super::clicked;// 03/08/2023  DBE TPR 47714  On cancel set batch id = 0
ib_close = true

str_document lstr_document

lstr_document.l_batch_id = 0

Message.of_SetPowerObjectParm(lstr_document)

Parent.TriggerEvent("pfc_close")
end event

type cb_ok from u_cb within w_rs_new_batch
integer x = 1202
integer y = 2028
integer taborder = 50
string text = "&OK"
end type

event clicked;call super::clicked;Parent.Trigger Event ue_validate()
end event

type dw_addl_info from u_dw within w_rs_new_batch
integer x = 82
integer y = 1196
integer width = 2839
integer height = 800
integer taborder = 40
string dataobject = "d_batch_addl_info"
boolean vscrollbar = false
boolean ib_isupdateable = false
string is_updatesallowed = ""
end type

event buttonclicked;call super::buttonclicked;/**********************************************************************************
*                                                                                 *
*    Date    Init   TPR    Description                                            *
*  --------  ----  -----  ------------------------------------------------------  *
*  02/06/07   KJA  37930  Add logic and display message if the pathname plus the  *
*                         filename is over 64 characters long                     *                                                                            *
*  02/06/08   KJA  39593  Add logic to test for spaces or periods in the filename *
*                         and display a warning message                           *
**********************************************************************************/

STRING  ls_file, ls_path, ls_lastopened
INTEGER li_space, li_period, li_length

IF dwo.name = '' THEN
	RETURN
END IF

CHOOSE CASE dwo.name
	CASE 'b_file_search'
    // messagebox('file search', 'file search')
    // Get the last known directory opened from the registry
		IF RegistryGet("HKEY_CURRENT_USER\Software\CCS\BScan", "LastDirOpened", RegString!, ls_lastopened) <> 1 OR &
		   trim(ls_lastopened) = '' THEN
		   ls_lastopened = "C:\"
		END IF
		
		GetFileOpenName('PDF File Location', ls_path, ls_file, 'pdf', 'PDF Files (*.pdf), *.pdf', ls_lastopened)
		
		IF NOT IsNULL (ls_path) THEN		
        // ls_path = LEFT(ls_path, pos(ls_path, ls_file) - 1)
		  This.Object.batch_location [1] = ls_path
		  ls_lastopened = left(ls_path, POS(ls_path, ls_file) - 1)

        // TPR 39593 - start
        li_space  = POS(ls_file, ' ')
        li_period = POS(ls_file, '.')
        li_length = LEN(ls_file) - 4

        IF li_space > 0 OR (li_period <= li_length) THEN
          MessageBox('Warning', "Please rename the file to exclude spaces and periods in the file name. ~nContinue to use the '.pdf' extention.", StopSign!, OK!)
	       This.SetFocus()
	       This.SetColumn('batch_location')
	       RETURN
        END IF
        // TPR 39593 - end

        // TPR 37930 {start}
        IF LEN(ls_path) > 64 THEN
          MessageBox('Warning', 'The Batch Location (pathname and filename) cannot be more than 64 characters long', StopSign!, OK!)
	       This.SetFocus()
	       This.SetColumn('batch_location')
	       RETURN
        END IF
        // TPR 37930 {end}

        RegistrySet("HKEY_CURRENT_USER\Software\CCS\BScan", "LastDirOpened", RegString!, ls_lastopened)
		END IF	
END CHOOSE

end event

event constructor;call super::constructor;this.of_SetDropDownCalendar(TRUE)
this.iuo_calendar.of_Register("batch_date",  this.iuo_calendar.DDLB_WITHARROW)
end event

event pfc_prermbmenuproperty;call super::pfc_prermbmenuproperty;am_dw.m_table.m_delete.Visible = FALSE
am_dw.m_table.m_addrow.Visible = FALSE
am_dw.m_table.m_insert.Visible = FALSE
end event

type dw_doc_type from u_dw within w_rs_new_batch
integer x = 82
integer y = 512
integer width = 2839
integer height = 656
integer taborder = 20
string dataobject = "d_document_type"
boolean hscrollbar = true
boolean ib_isupdateable = false
string is_updatesallowed = ""
end type

event pfc_retrieve;call super::pfc_retrieve;RETURN Retrieve()
end event

event doubleclicked;call super::doubleclicked;long ll_row

IF IsNULL (row) OR &
   row = 0 THEN
	RETURN
END IF

string ls_doc_type_code

ls_doc_type_code = dw_doc_type.GetItemString(row, 'doc_type_code')
OpenWithParm(w_rs_doc_settings, ls_doc_type_code)

IF Message.StringParm = 'TRUE' THEN
	
	TriggerEvent("pfc_Retrieve")
	
	THIS.of_SetFind(TRUE)

   ll_row = This.inv_find.of_Find('doc_type_code', ls_doc_type_code, 1, THIS.RowCount() )
	
	IF ll_row > 0 THEN
		THIS.ScrollToRow(ll_row)
	END IF
		
	
END IF
end event

event pfc_prermbmenuproperty;call super::pfc_prermbmenuproperty;am_dw.m_table.m_delete.Visible = FALSE
am_dw.m_table.m_addrow.Visible = FALSE
am_dw.m_table.m_insert.Visible = FALSE
end event

type dw_company from u_dw within w_rs_new_batch
integer x = 914
integer y = 76
integer width = 1170
integer height = 384
integer taborder = 10
string dataobject = "d_company"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
boolean ib_isupdateable = false
string is_updatesallowed = ""
end type

event pfc_populatedddw;call super::pfc_populatedddw;//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for adwc_obj
//adwc_obj.SetTransObject(SQLCA)
adwc_obj.SetTransObject(gnv_tr_db2)
RETURN adwc_obj.Retrieve()
end event

event itemchanged;call super::itemchanged;//update the division and local office based on previous company/division selections
DatawindowChild ldwc_child
int li_rc
string ls_filter
long ll_return

CHOOSE CASE dwo.name
		
	CASE 'company_num'
		
		IF data = ' ' THEN
			ls_filter = "company_num = ' '"
		ELSE
			ls_filter = "company_num = '" + data + "'"
		END IF
		
		li_rc = This.GetChild('division_num', ldwc_child)
		ldwc_child.SetFilter(ls_filter)
		ldwc_child.Filter()
		
		This.Object.division_num [row] = ''
		
		
		li_rc = This.GetChild('local_office', ldwc_child)
		ls_filter = "company_num = ' ' AND division_num = ' '"
		ll_return = ldwc_child.SetFilter(ls_filter)
		ll_return = ldwc_child.Filter()
		
		This.Object.local_office [row] = ''
			
		
	CASE 'division_num'
		
		IF data <> ' ' THEN
			ls_filter = "company_num = '" + This.GetItemString(row, 'company_num') + "' AND division_num = '" + data + "'"
		ELSE
			ls_filter = "company_num = ' ' AND division_num = ' '"
		END IF
		
		li_rc = This.GetChild('local_office', ldwc_child)
		ldwc_child.SetFilter(ls_filter)
		ldwc_child.Filter()
		
		This.Object.local_office [row]  = ' '
		
END CHOOSE
end event

event pfc_prermbmenuproperty;call super::pfc_prermbmenuproperty;am_dw.m_table.m_delete.Visible = FALSE
am_dw.m_table.m_addrow.Visible = FALSE
am_dw.m_table.m_insert.Visible = FALSE
end event

type gb_1 from groupbox within w_rs_new_batch
integer x = 82
integer y = 28
integer width = 2839
integer height = 464
integer taborder = 30
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long textcolor = 33554432
long backcolor = 67108864
string text = "User~'s Information "
end type

