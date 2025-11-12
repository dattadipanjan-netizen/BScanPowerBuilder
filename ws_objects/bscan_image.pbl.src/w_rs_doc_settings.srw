$PBExportHeader$w_rs_doc_settings.srw
forward
global type w_rs_doc_settings from w_response
end type
type st_track from u_st within w_rs_doc_settings
end type
type pb_last from u_pb within w_rs_doc_settings
end type
type pb_first from u_pb within w_rs_doc_settings
end type
type pb_right from u_pb within w_rs_doc_settings
end type
type pb_left from u_pb within w_rs_doc_settings
end type
type dw_document_type from u_dw within w_rs_doc_settings
end type
type cb_close from u_cb within w_rs_doc_settings
end type
type cb_save from u_cb within w_rs_doc_settings
end type
end forward

global type w_rs_doc_settings from w_response
integer width = 2304
integer height = 1472
st_track st_track
pb_last pb_last
pb_first pb_first
pb_right pb_right
pb_left pb_left
dw_document_type dw_document_type
cb_close cb_close
cb_save cb_save
end type
global w_rs_doc_settings w_rs_doc_settings

type variables
long il_row_count
end variables

on w_rs_doc_settings.create
int iCurrent
call super::create
this.st_track=create st_track
this.pb_last=create pb_last
this.pb_first=create pb_first
this.pb_right=create pb_right
this.pb_left=create pb_left
this.dw_document_type=create dw_document_type
this.cb_close=create cb_close
this.cb_save=create cb_save
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.st_track
this.Control[iCurrent+2]=this.pb_last
this.Control[iCurrent+3]=this.pb_first
this.Control[iCurrent+4]=this.pb_right
this.Control[iCurrent+5]=this.pb_left
this.Control[iCurrent+6]=this.dw_document_type
this.Control[iCurrent+7]=this.cb_close
this.Control[iCurrent+8]=this.cb_save
end on

on w_rs_doc_settings.destroy
call super::destroy
destroy(this.st_track)
destroy(this.pb_last)
destroy(this.pb_first)
destroy(this.pb_right)
destroy(this.pb_left)
destroy(this.dw_document_type)
destroy(this.cb_close)
destroy(this.cb_save)
end on

event pfc_postopen;call super::pfc_postopen;/*******************************************************************************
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

integer li_rc
string  ls_doc_type_code, ls_filter

this.of_SetBase(TRUE)
this.inv_base.of_center()

ls_doc_type_code = Message.StringParm

THIS.SetRedraw(FALSE)

// retrieve the document window
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
//li_rc = dw_document_type.of_SetTransObject(SQLCA)
li_rc = dw_document_type.SetTransObject(gnv_tr_db2)
il_row_count = dw_document_type.of_Retrieve()

IF TRIM(ls_doc_type_code) <> '' AND &
   NOT IsNull(ls_doc_type_code) THEN

	ls_filter = "doc_type_code = '" + ls_doc_type_code + "'"
	dw_document_type.SetFilter(ls_filter)
	dw_document_type.Filter()
	
ELSE
	
	pb_right.Visible = TRUE
	pb_left.Visible  = TRUE
	pb_first.Visible = TRUE
	pb_last.Visible = TRUE
	
	st_track.Text = '1 of ' + string(il_row_count)
	
END IF

THIS.SetRedraw(TRUE)
end event

event pfc_cancel;call super::pfc_cancel;/*******************************************************************************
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
CloseWithReturn(this, "FALSE")
end event

type st_track from u_st within w_rs_doc_settings
integer x = 1609
integer y = 1472
integer width = 270
integer height = 88
string text = ""
alignment alignment = center!
end type

type pb_last from u_pb within w_rs_doc_settings
boolean visible = false
integer x = 1975
integer y = 1472
integer width = 101
integer height = 88
integer taborder = 70
string text = ""
boolean originalsize = false
string picturename = "VCRLast!"
end type

event clicked;call super::clicked;st_track.Text = String(dw_document_type.Trigger Event pfc_LastPage()) + ' of ' + string(il_row_count)
end event

type pb_first from u_pb within w_rs_doc_settings
boolean visible = false
integer x = 1390
integer y = 1472
integer width = 101
integer height = 88
integer taborder = 40
string text = ""
boolean originalsize = false
string picturename = "VCRFirst!"
end type

event clicked;call super::clicked;st_track.Text = String(dw_document_type.Trigger Event pfc_FirstPage()) +  ' of ' + string(il_row_count)
end event

type pb_right from u_pb within w_rs_doc_settings
boolean visible = false
integer x = 1865
integer y = 1472
integer width = 101
integer height = 88
integer taborder = 50
string text = ""
boolean originalsize = false
string picturename = "VCRNext!"
end type

event clicked;call super::clicked;st_track.Text = String(dw_document_type.Trigger Event pfc_NextPage()) +  ' of ' + string(il_row_count)
end event

type pb_left from u_pb within w_rs_doc_settings
boolean visible = false
integer x = 1499
integer y = 1472
integer width = 110
integer height = 96
integer taborder = 60
string text = ""
string picturename = "VCRPrior!"
end type

event clicked;call super::clicked;st_track.Text = String(dw_document_type.Trigger Event pfc_PreviousPage()) + ' of ' + string(il_row_count)
end event

type dw_document_type from u_dw within w_rs_doc_settings
integer x = 37
integer y = 32
integer width = 2222
integer height = 1164
integer taborder = 10
string dataobject = "d_document_type_edit"
boolean vscrollbar = false
string is_updatesallowed = ""
end type

event pfc_retrieve;call super::pfc_retrieve;RETURN Retrieve()
end event

event rowfocuschanged;call super::rowfocuschanged;long ll_page_count

ll_page_count = THIS.GetItemNumber(currentrow, 'pages_per_doc')

IF ll_page_count > 0 THEN
	This.SetItem(currentrow, 'fixed_len_doc', 'Y')
	
	THIS.SetItemStatus(currentrow, 'fixed_len_doc', Primary!, NotModified!)
	
END IF
end event

event pfc_update;call super::pfc_update;/*******************************************************************************
*                                                                              *
*    Updates the document info
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes  								  
*******************************************************************************/


String ls_doc_type_code
Int 	 li_scan_dpi
Int 	 li_page_size
Int 	 li_scan_side
Int 	 li_mode
Int 	 li_brightness
Int 	 li_contrast

ls_doc_type_code	= dw_document_type.GetItemString(1, "doc_type_code")
li_scan_dpi		  	= dw_document_type.GetItemNumber(1, "scan_dpi")
li_page_size		= dw_document_type.GetItemNumber(1, "page_size")
li_scan_side		= dw_document_type.GetItemNumber(1, "scan_side")
li_mode				= dw_document_type.GetItemNumber(1, "scan_mode")
li_brightness		= dw_document_type.GetItemNumber(1, "brightness")
li_contrast			= dw_document_type.GetItemNumber(1, "contrast")

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001405 with DBSD1405
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1405 PROCEDURE FOR DBSD1405

	p_lvi_doc_type_code  = :ls_doc_type_code,
	p_vi_scan_dpi       = :li_scan_dpi,
	p_lvi_page_size      = :li_page_size,
	p_lvi_scan_side      = :li_scan_side,
	p_lvi_mode           = :li_mode,
	p_lvi_brightness     = :li_brightness,
	p_lvi_contrast       = :li_contrast
	
USING gnv_tr_db2;

EXECUTE DBSD1405;

CHOOSE CASE gnv_tr_db2.SQLCODE
		
	CASE 0
		CLOSE DBSD1405;
		RETURN 1
		
	CASE 100
		CLOSE DBSD1405;
		RETURN 1
		
	CASE ELSE
		CLOSE DBSD1405;
		RETURN -1
		
END CHOOSE

// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes add close proc									  
CLOSE DBSD1405;
end event

event buttonclicked;call super::buttonclicked;/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes  								  
*******************************************************************************/

long ll_last
ll_last = this.rowcount ( )

if dwo.name = 'b_next' then
	if row < ll_last then
		this.scrolltorow( row + 1)
		this.setrow( row + 1)
	end if
end if

if dwo.name = 'b_prev' then
	if row >  1 then
		this.scrolltorow( row - 1)
		this.setrow( row - 1)		
	end if	
end if

end event

event retrieveend;call super::retrieveend;/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes Only show valid documents 								  
*******************************************************************************/

this.SetFilter( gs_doc_filter )
this.Filter()



end event

type cb_close from u_cb within w_rs_doc_settings
integer x = 1024
integer y = 1216
integer taborder = 20
string text = "&Cancel"
end type

event clicked;call super::clicked;Parent.TriggerEvent("pfc_close")
end event

type cb_save from u_cb within w_rs_doc_settings
integer x = 585
integer y = 1216
integer taborder = 30
string text = "&Save"
boolean default = true
end type

event clicked;call super::clicked;integer li_rc

IF dw_document_type.of_UpdatesPending() = 1 THEN
	li_rc = Parent.TriggerEvent("pfc_save")

	IF li_rc = 1 THEN
		MessageBox("Save", "Changes have been Saved")
		CloseWithReturn(Parent, 'TRUE')
	ELSE
		MessageBox("Save", "Update has Failed")
		CloseWithReturn(Parent, 'FALSE')
	END IF
	
ELSE
	
	CloseWithReturn(Parent, 'FALSE')
	
END IF
end event

