$PBExportHeader$uo_image_cntrl.sru
forward
global type uo_image_cntrl from userobject
end type
type cb_delete from pfc_u_cb within uo_image_cntrl
end type
type st_document from u_st within uo_image_cntrl
end type
type pb_last from u_pb within uo_image_cntrl
end type
type pb_next from u_pb within uo_image_cntrl
end type
type pb_prior from u_pb within uo_image_cntrl
end type
type pb_first from u_pb within uo_image_cntrl
end type
end forward

global type uo_image_cntrl from userobject
integer width = 1330
integer height = 328
long backcolor = 67108864
string text = "none"
long tabtextcolor = 33554432
long picturemaskcolor = 536870912
cb_delete cb_delete
st_document st_document
pb_last pb_last
pb_next pb_next
pb_prior pb_prior
pb_first pb_first
end type
global uo_image_cntrl uo_image_cntrl

type variables
double il_row_count
// RCB Begins, 12/09/2014
//INTEGER ii_batch_id
double il_batch_id
// RCB Ends, 12/09/2014
DataStore ids_batch_info
OLECUSTOMCONTROL iole_control
private string is_oleControl

end variables

forward prototypes
public function integer of_get_image ()
public function string of_getolecontrol ()
public subroutine of_setolecontrol (string as_olecontrol)
public function double of_get_doc_id ()
public subroutine of_remove_document (double arg_l_doc_id)
public subroutine of_retrieve (double arg_batch_id, any arg_ole_control)
end prototypes

public function integer of_get_image ();/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/13/07   SF  37930   Use gs_bscan_path when opening up files              *
*  01/19/16   RCB 44987   Use Adobe's LoadFile() method if configured to do so.*
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
*******************************************************************************/

BLOB lblb_image, lblb_data
ContextKeyword lcx_key
INTEGER li_return, li_file_num, li_writes, li_count
LONG ll_image_length, ll_CurrentPos, ll_current_row, ll_image_id
STRING ls_keyword, ls_display_text, ls_path_array[]


ll_current_row = ids_batch_info.GetRow()

IF ll_current_row = 0 THEN
	//iole_control.Object.navigate('C:\bscan\blank.pdf')
	// RCB Begins, 01/19/2016 (TPR 44987)
	IF of_getOLEControl() = 'ADOBE' THEN
		iole_control.Object.LoadFile(gs_bscan_path + 'blank.pdf')
	ELSE
	// RCB Ends, 01/19/2016
		iole_control.Object.navigate(gs_bscan_path + 'blank.pdf') //TPR 37930
		
	END IF
	This.Visible = FALSE
	RETURN -1
END IF

ll_image_id = ids_batch_info.GetItemNumber(ll_current_row, 'image_id')

SELECTBLOB page_image
      INTO :lblb_image 
      FROM doc_page_image 
     WHERE image_id = :ll_image_id
	  USING gnv_tr_db2;
//     USING SQLSHIST; //47353 05/14/2021 Suresh W


IF len(lblb_image) = 0 THEN RETURN -1

// write out the image to a temporary file
li_return = this.GetContextService("ContextKeyword", lcx_key)

ls_keyword = 'TEMP'
li_return = lcx_key.GetContextKeywords(ls_keyword, ls_path_array)

li_file_num = FileOpen(ls_path_array[1] + "\" + string(ll_image_id) + ".pdf", StreamMode!, Write!, LockReadWrite!, Replace!)

ll_image_length = Len(lblb_image)

If ll_image_length > 32765 Then

   If Mod(ll_image_length, 32765) = 0 Then

      li_writes = ll_image_length / 32765

   Else

      li_writes = (ll_image_length / 32765) + 1

   End if

Else

   li_writes = 1

End if

 

ll_CurrentPos = 1

 

For li_count = 1 To li_writes

   lblb_data = BlobMid(lblb_image, ll_CurrentPos, 32765)

   ll_CurrentPos += 32765

   IF FileWrite(li_file_num, lblb_data) = -1 THEN

      RETURN -1

	END IF

NEXT

FileClose(li_file_num)

iole_control.SetRedraw(FALSE)

// RCB Begins, 01/19/2016 (TPR 44987)
IF of_getOLEControl() = 'ADOBE' THEN
	iole_control.Object.LoadFile(ls_path_array[1] + '\' + String(ll_image_id) + '.pdf')
ELSE
// RCB Ends, 01/19/2016
	iole_control.Object.navigate(ls_path_array[1] + "\" +string(ll_image_id) + ".pdf")
	
END IF

iole_control.SetRedraw(TRUE)

ls_display_text = "Page " +  string(ids_batch_info.getrow()) + " of " + string(ids_batch_info.rowcount() ) + " Doc ID: " + string(ids_batch_info.GetItemNumber(ll_current_row, 'doc_id'))
//string(ids_batch_info.GetItemNumber(ll_current_row, 'page_num')) + " of doc " + string(ids_batch_info.GetItemNumber(ll_current_row, 'doc_id'))

st_document.text = ls_display_text

RETURN 0

end function

public function string of_getolecontrol ();// ====================================================================
// WHEN        WHO  TPR    WHAT
// ----------  ---  -----  --------------------------------------------
// 01/20/2016  RCB  44987  Get the OLE control that we should be using.
// ====================================================================

RETURN is_OLEControl
end function

public subroutine of_setolecontrol (string as_olecontrol);// ====================================================================
// WHEN        WHO  TPR    WHAT
// ----------  ---  -----  --------------------------------------------
// 01/20/2016  RCB  44987  Set the OLE control that we should be using.
// ====================================================================

is_OLEControl = Upper(as_OLEControl)

end subroutine

public function double of_get_doc_id ();
RETURN ids_batch_info.GetItemNumber(ids_batch_info.GetRow(), 'doc_id')
end function

public subroutine of_remove_document (double arg_l_doc_id);
/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

string ls_filter
long   ll_current_row, ll_new_row, ll_row_count
int    li_rc 

ll_current_row = ids_batch_info.GetRow()

li_rc = ids_batch_info.RowsDiscard(ll_current_row, ll_current_row, Primary!)

//ls_filter = "doc_id<>" + string(arg_l_doc_id)
//
//li_rc = ids_batch_info.SetFilter(ls_filter)
//
//li_rc = ids_batch_info.Filter()
//
//li_rc = ids_batch_info.Object.doc_id [1]

il_row_count = ids_batch_info.Retrieve (  il_batch_id )

IF  il_row_count > 0 THEN

	IF ll_current_row > 1 THEN	
	   ll_new_row = ll_current_row - 1
		li_rc = ids_batch_info.SetRow(ll_new_row)
		THIS.of_get_image()
	ELSEIF ll_current_row = 1 THEN
		li_rc = ids_batch_info.SetRow(1)
		THIS.of_get_image()
	ELSE
		THIS.of_get_image()
	END IF
	
ELSE
	parent.triggerevent('ue_reset_batch')
	THIS.of_get_image()
END IF

// 03/26/2021 SBW TPR 47353  - Replace SQLCA with gnv_tr_db2
gnv_image_cntrl.of_update_doc_pages( il_row_count  )


//update the count of documents
end subroutine

public subroutine of_retrieve (double arg_batch_id, any arg_ole_control);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
*  stacey, arg_batch_id data type changed from integer to long
************************************************************/

IF not isValid(ids_batch_info) THEN
	ids_batch_info = CREATE DataStore
	ids_batch_info.DataObject = 'd_batch_document_listing'
	//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2 for d_batch_document_listing
	ids_batch_info.SetTransObject(gnv_tr_db2)
	iole_control = arg_ole_control
END IF

il_row_count = ids_batch_info.Retrieve(arg_batch_id)

// RCB Begins, 12/09/2014
//ii_batch_id = arg_batch_id
il_batch_id = arg_batch_id
// RCB Ends, 12/09/2014

IF il_row_count = 0 THEN
	MessageBox("Scan", "There a no documents in this batch to review")
	RETURN
END IF

ids_batch_info.SetRow(1)

pb_first.Enabled = TRUE
pb_last.Enabled  = TRUE
pb_next.Enabled  = TRUE
pb_prior.Enabled = TRUE

THIS.of_get_image()
end subroutine

on uo_image_cntrl.create
this.cb_delete=create cb_delete
this.st_document=create st_document
this.pb_last=create pb_last
this.pb_next=create pb_next
this.pb_prior=create pb_prior
this.pb_first=create pb_first
this.Control[]={this.cb_delete,&
this.st_document,&
this.pb_last,&
this.pb_next,&
this.pb_prior,&
this.pb_first}
end on

on uo_image_cntrl.destroy
destroy(this.cb_delete)
destroy(this.st_document)
destroy(this.pb_last)
destroy(this.pb_next)
destroy(this.pb_prior)
destroy(this.pb_first)
end on

event destructor;IF isValid(ids_batch_info) THEN
	DESTROY ids_batch_info
END IF
end event

type cb_delete from pfc_u_cb within uo_image_cntrl
integer x = 466
integer y = 164
integer taborder = 40
boolean enabled = false
string text = "&Delete"
boolean default = true
end type

event clicked;call super::clicked;

/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

int   li_ret, li_batch_doc_count
double  ll_doc_id

ll_doc_id = of_get_doc_id()

li_ret = MessageBox("Scan", "Do you really want to delete document #" + string(ll_doc_id) + " from this batch?", Question!, YesNo!, 1)

IF li_ret = 2 THEN RETURN

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001402 with DBSD1402
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
// Delete the document from the batch
DECLARE DBSD1402 PROCEDURE FOR DBSD1402
        p_lvi_doc_id = :ll_doc_id
USING gnv_tr_db2;

EXECUTE DBSD1402;

IF gnv_tr_db2.SQLCode <> 0 AND &
   gnv_tr_db2.SQLCode <> 100 THEN
	MessageBox("Scan", "There was an error deleting your document (1402)" + "~n~r" + &
	            "Error Text: " + gnv_tr_db2.SQLErrText + "~n~r" + &
					"Error Num : " + string(gnv_tr_db2.SQLDBCode))
END IF


// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes
close DBSD1402;

// retrieve the number of documents in the batch so it can be adjusted
// after the document has been deleted

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0000360 with DBSD0360
//TPR 47353 03/26/2021 Suresh W - Replace gnv_tr_db2 with gnv_tr_db2
DECLARE DBSD0360 PROCEDURE FOR DBSD0360
        p_batch_id = :il_batch_id	// RCB Begins/Ends, 12/09/2014 Changed from ii_batch_id to il_batch_id.
		  
USING gnv_tr_db2;

EXECUTE DBSD0360;

IF gnv_tr_db2.SQLCode <> 0 THEN
	MessageBox("Scan", "There was an error deleting your document (0360 a)" + "~n~r" + &
	            "Error Text: " + gnv_tr_db2.SQLErrText + "~n~r" + &
					"Error Num : " + string(gnv_tr_db2.SQLDBCode))
					// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes
					close DBSD0360;
					RETURN
END IF

FETCH DBSD0360 INTO :li_batch_doc_count;

IF gnv_tr_db2.SQLCode <> 0 THEN
//	MessageBox("Scan", "There was an error deleting your document  (0360 b)" + "~n~r" + &
//	            "Error Text: " + gnv_tr_db2.SQLErrText + "~n~r" + &
//					"Error Num : " + string(gnv_tr_db2.SQLDBCode))
     li_batch_doc_count = 1
	CLOSE DBSD0360;
//	RETURN
	
ELSE
	CLOSE DBSD0360;
END IF

// decrement the document count
li_batch_doc_count = li_batch_doc_count - 1

//
//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001391 with DBSD0391
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1391 PROCEDURE FOR DBSD1391
            p_agr_batch_id = :il_batch_id,	// RCB Begins/Ends, 12/09/2014 Changed from ii_batch_id to il_batch_id.
		  p_agr_batch_update_status = 'BS',
		  p_agr_doc_in_batch = :li_batch_doc_count
		  
USING gnv_tr_db2;

EXECUTE DBSD1391;

IF gnv_tr_db2.SQLCode <> 0 AND &
   gnv_tr_db2.SQLCode <> 100 THEN
	MessageBox("Scan", "There was an error deleting your document (1391) " + "~n~r" + &
	            "Error Text: " + gnv_tr_db2.SQLErrText + "~n~r" + &
					"Error Num : " + string(gnv_tr_db2.SQLDBCode))
END IF

of_remove_document(ll_doc_id)

// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes
CLOSE DBSD1391;

end event

type st_document from u_st within uo_image_cntrl
integer x = 215
integer y = 32
integer width = 859
integer height = 92
string text = ""
alignment alignment = center!
end type

type pb_last from u_pb within uo_image_cntrl
integer x = 1189
integer y = 32
integer width = 101
integer taborder = 30
boolean enabled = false
string text = ""
string picturename = "VCRLast!"
string powertiptext = "Last Document"
end type

event clicked;call super::clicked;LONG ll_image_id

ids_batch_info.SetRow(il_row_count)
of_get_image()
end event

type pb_next from u_pb within uo_image_cntrl
integer x = 1079
integer y = 32
integer width = 101
integer taborder = 20
boolean enabled = false
string text = ""
string picturename = "VCRNext!"
string powertiptext = "Next Document"
end type

event clicked;call super::clicked;long ll_next_row


IF ids_batch_info.GetRow() >= il_row_count THEN RETURN

ll_next_row = ids_batch_info.GetRow() + 1

ids_batch_info.SetRow(ll_next_row)

of_get_image()
end event

type pb_prior from u_pb within uo_image_cntrl
integer x = 110
integer y = 32
integer width = 101
integer taborder = 20
boolean enabled = false
string text = ""
boolean originalsize = false
string picturename = "VCRPrior!"
string powertiptext = "Previous Document"
end type

event clicked;call super::clicked;long ll_previous_row


IF ids_batch_info.GetRow() = 1 THEN RETURN

ll_previous_row = ids_batch_info.GetRow() - 1

ids_batch_info.SetRow(ll_previous_row)

of_get_image()


end event

type pb_first from u_pb within uo_image_cntrl
integer y = 32
integer width = 101
integer taborder = 10
boolean enabled = false
string text = ""
string picturename = "VCRFirst!"
string powertiptext = "First Document"
end type

event clicked;call super::clicked;ids_batch_info.SetRow(1)
of_get_image()
end event

