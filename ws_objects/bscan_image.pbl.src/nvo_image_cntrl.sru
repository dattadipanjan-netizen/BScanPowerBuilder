$PBExportHeader$nvo_image_cntrl.sru
forward
global type nvo_image_cntrl from nonvisualobject
end type
end forward

global type nvo_image_cntrl from nonvisualobject
end type
global nvo_image_cntrl nvo_image_cntrl

type variables
double il_current_batch_id
double il_current_document_id
double il_current_page_id
end variables

forward prototypes
public function long of_new_page_id ()
public function integer of_update_batch_status_doc_count (string arg_s_update_status, integer arg_i_docs_in_batch)
public function integer of_update_doc_pages (integer arg_i_num_pages)
public function long of_insert_image (ref blob arg_blb_image)
public function long of_reset_doc_ids ()
public function double of_delete_batch (double arg_i_batch_id)
public function integer of_delete_document_page (double arg_i_doc_id)
public function double of_new_batch_id ()
public function double of_new_doc_id ()
public function double of_new_document (string arg_s_type, integer arg_i_num_pages, string arg_s_reject, datetime arg_dt_create_dt)
public function double of_new_document_page (integer arg_i_page_num, integer arg_i_page_res, string arg_s_page_file, string arg_s_page_dir, long arg_l_image_id)
public function integer of_new_image_batch_cntrl (double arg_l_batch_id, string arg_s_batch_status, datetime arg_dt_form_dt, datetime arg_dt_create_dt, string arg_s_oper_id, string arg_s_company_num, string arg_s_division_num, string arg_s_local_office_code, string arg_s_phys_loc, string arg_s_desc, integer arg_i_batch_doc_counter)
public function DOUBLE of_get_batch_id ()
private function DOUBLE of_increment_image_cntrl (integer arg_i_increment_type)
end prototypes

public function long of_new_page_id ();il_current_page_id = THIS.of_increment_image_cntrl(3)

RETURN il_current_page_id
end function

public function integer of_update_batch_status_doc_count (string arg_s_update_status, integer arg_i_docs_in_batch);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

Integer li_rc

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001391 with DBSD1391
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1391 PROCEDURE FOR DBSD1391
     p_agr_batch_id				 = :il_current_batch_id,
	p_agr_batch_update_status = :arg_s_update_status,
	p_agr_doc_in_batch			 = :arg_i_docs_in_batch 
	USING gnv_tr_db2;
	
EXECUTE DBSD1391;

IF gnv_tr_db2.SQLCode <> 0 OR &
   gnv_tr_db2.SQLCode <> 100 THEN
   CLOSE DBSD1391;
   RETURN -1

END IF

FETCH DBSD1391 into :li_rc;

// Check if FETCH was successful
IF (gnv_tr_db2.SQLCODE <> 0) THEN
   CLOSE DBSD1391;
   RETURN li_rc
END IF

CLOSE DBSD1391;

RETURN li_rc


end function

public function integer of_update_doc_pages (integer arg_i_num_pages);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

integer li_rc

IF il_current_document_id = 0 THEN RETURN 0

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001401 with DBSD1401
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1401 PROCEDURE FOR DBSD1401
     p_lvi_doc_id 	= :il_current_document_id,
	p_lvi_num_pages = :arg_i_num_pages 
	USING gnv_tr_db2;
	
EXECUTE DBSD1401;

IF gnv_tr_db2.SQLCode <> 0 THEN
   CLOSE DBSD1401;
   RETURN -1

END IF

FETCH DBSD1401 into :li_rc;

// Check if FETCH was successful
IF (gnv_tr_db2.SQLCODE <> 0) THEN
   CLOSE DBSD1401;
   RETURN li_rc
END IF

CLOSE DBSD1401;


RETURN li_rc

end function

public function long of_insert_image (ref blob arg_blb_image);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  12/08/2014  RCB  INSERT the (ANSI) string representation of the blob - not the blob itself.
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
***********************************************************/

blob lblb_image,  pdfimage
LONG   ll_identity, ll_id, ll_error
STRING ls_sql, ls_blob_ANSI

//TPR 47353 05/14/2021 Suresh W
// Get the ID from DB2 Proc:
DECLARE DBSD4100 PROCEDURE FOR DBSD4100
USING gnv_tr_db2;

EXECUTE DBSD4100;  

CHOOSE CASE gnv_tr_db2.SQLCode 
CASE 0
                FETCH DBSD4100 INTO :ll_id;

                CHOOSE CASE gnv_tr_db2.SQLCode 
                CASE 0
                                ll_error = 0
                CASE ELSE
                                ll_error = 1
                END CHOOSE
CASE ELSE
                ll_error = 1
END CHOOSE 

CLOSE DBSD4100;

if ll_error = 1 then
	// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
     messagebox('', "nvo_image_cntrl, of_insert_image, DBSD4100: " + gnv_tr_db2.SQLERRTEXT	)	
     RETURN -1
end if
             
pdfimage =	 arg_blb_image
//now update the record with the blob  
UPDATEBLOB doc_page_image 
                SET page_image = :pdfimage
WHERE  image_id = :ll_id
using gnv_tr_db2;

if gnv_tr_db2.sqlnrows = 0 or gnv_tr_db2.sqlcode <> 0 then
	// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
     messagebox('', "nvo_image_cntrl, of_insert_image, UPDATEBLOB: " + gnv_tr_db2.SQLERRTEXT	)
     return -1
end if

return ll_id

//
//ls_sql = "INSERT INTO doc_page_image (page_image) VALUES (?)"
//
//PREPARE SQLSA FROM :ls_sql USING SQLSHIST;
//
//// RCB Begins, 12/08/2014
////EXECUTE SQLSA USING :arg_blb_image;
//ls_blob_ANSI = String(arg_blb_image, EncodingANSI!)
//EXECUTE SQLSA USING :ls_blob_ANSI;
//// RCB Ends, 12/08/2014
//
//CHOOSE CASE SQLSHIST.SQLCode
//
//        CASE 0
//
//        CASE ELSE
//                MessageBox("Scan Error", SQLSHIST.SQLErrText + "SQL code is: " +  string(SQLSHIST.SQLCode))
//
//END CHOOSE
//
//
//// Now get the identity value that was just generated
//ls_sql = "select @@identity"
//
//DECLARE fetch_cursor DYNAMIC CURSOR FOR SQLSA ;
//
//PREPARE SQLSA FROM :ls_sql USING SQLSHIST;
//IF SQLSHIST.SQLCode <> 0 THEN
//	MessageBox("Scan Error", "Unable to prepare fetch identity value from image insert. SQL Error is: " + SQLSHIST.SQLErrText + " SQL Code is: " + string(SQLSHIST.SQLCode))
//   RETURN -1
//END IF
//
//OPEN DYNAMIC fetch_cursor;
//
//FETCH fetch_cursor INTO :ll_identity;
//IF SQLSHIST.SQLCode <> 0 THEN
//	MessageBox("Scan Error", "Unable to execute fetch identity value from image insert. SQL Error is: " + SQLSHIST.SQLErrText + " SQL Code is: " + string(SQLSHIST.SQLCode))
//   RETURN -1
//END IF
//
//CLOSE fetch_cursor; 
//
//
//UPDATEBLOB doc_page_image
//       SET page_image = :arg_blb_image
//     WHERE image_id  = :ll_identity
//     USING SQLSHIST;
//
//CHOOSE CASE SQLSHIST.SQLCode
//
//            CASE 0
//            CASE -1
//                   MessageBox("Scan Error", "Unable to insert image")
//
//END CHOOSE
//
//COMMIT USING SQLSHIST;
//
//RETURN ll_identity
end function

public function long of_reset_doc_ids ();///////////////////////////////////////////////////////////////////////////////
// Date    Init   TPR    Description                                        
// --------  ----  -----  --------------------------------------------------- 
// 6/21/07   SF    39058  This is called right after a batch has been finalized
//                        It's possible the user might want to start a new batch
//                        and needs numbers defaulted back to zero.
//                        This is correcting problem when next batch, in
//                        w_main_bascan (ue_scan), was updating prior document
//                        document number to zero.
///////////////////////////////////////////////////////////////////////////////

il_current_document_id = 0
il_current_page_id  = 0

RETURN 0
end function

public function double of_delete_batch (double arg_i_batch_id);/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/19/06   SF   35380  Display Error Message                                *
*  03/26/2021 SBW TPR 47353 03/26/2021 - Replace pa_A0001403 with DBSD1403
*                            TPR 47353 03/26/2021- Replace SQLCA with gnv_tr_db2                                                                           *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
*******************************************************************************/

double  li_rc
string	ls_error
//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001403 with DBSD1403
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1403 PROCEDURE FOR DBSD1403
    lvi_doc_id 	= :arg_i_batch_id
	USING gnv_tr_db2;
	
EXECUTE DBSD1403;

IF gnv_tr_db2.SQLCode <> 0 THEN
	// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
	ls_error = "nvo_image_cntrl, of_delete_batch, execute,  DBSD1403" + gnv_tr_db2.SQLERRTEXT
     CLOSE DBSD1403;
	MessageBox ("Error", ls_error, StopSign!)
   RETURN -1

END IF

FETCH DBSD1403 into :li_rc;

// Check if FETCH was successful
IF (gnv_tr_db2.SQLCODE <> 0) THEN
	// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
	ls_error = "nvo_image_cntrl, of_delete_batch, fetch, DBSD1403" + gnv_tr_db2.SQLERRTEXT
     CLOSE DBSD1403;
	MessageBox ("Error", ls_error, StopSign!)
   RETURN li_rc
END IF

CLOSE DBSD1403;

RETURN li_rc
end function

public function integer of_delete_document_page (double arg_i_doc_id);/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/19/06   SF   35380  Display Error Message                                *
*  03/26/2021 SBW TPR 47353 03/26/2021 - Replace pa_A0001402 with DBSD1402
/                            TPR 47353 03/26/2021 - Replace SQLCA with gnv_tr_db2           
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes*
*******************************************************************************/

string   ls_error
// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
ls_error = "nvo_image_cntrl, of_delete_document_page, DBSD1402" + gnv_tr_db2.SQLERRTEXT
integer li_rc

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001402 with DBSD1402
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1402 PROCEDURE FOR DBSD1402
     p_lvi_doc_id 	= :arg_i_doc_id
	USING gnv_tr_db2;
	
EXECUTE DBSD1402;

IF gnv_tr_db2.SQLCode <> 0 THEN
     // 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
	ls_error = "nvo_image_cntrl, of_delete_document_page, execute,  DBSD1402" + gnv_tr_db2.SQLERRTEXT
   CLOSE DBSD1402;
	MessageBox ("Error", ls_error, StopSign!)
	RETURN -1
END IF

FETCH DBSD1402 into :li_rc;

// Check if FETCH was successful
IF (gnv_tr_db2.SQLCODE <> 0) THEN
     // 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
	ls_error = "nvo_image_cntrl, of_delete_document_page, fetch, DBSD1402" + gnv_tr_db2.SQLERRTEXT
     CLOSE DBSD1402;
	MessageBox ("Error", ls_error, StopSign!)
   RETURN li_rc
END IF

CLOSE DBSD1402;

RETURN li_rc
end function

public function double of_new_batch_id ();il_current_batch_id = THIS.of_increment_image_cntrl(1)

RETURN il_current_batch_id
end function

public function double of_new_doc_id ();il_current_document_id = THIS.of_increment_image_cntrl(2)
RETURN il_current_document_id
end function

public function double of_new_document (string arg_s_type, integer arg_i_num_pages, string arg_s_reject, datetime arg_dt_create_dt);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

//TPR 39058, Convert li_rc from integer to long

double    ll_rc		//TPR39058
string  ls_image_type
string  ls_location
string  ls_status
string  ls_date

ls_image_type = 'PDF'
ls_status     = 'BS'
ls_location   = 'M'

ll_rc = THIS.of_new_doc_id()		//TPR 39058

IF ll_rc = -1 THEN					//TPR 39058
   RETURN -1
END IF

//TPR 47353 06/11/2021 DTB  date changed to string
// format date 2021-06-15-15.04.45.072000
ls_date = string( arg_dt_create_dt,  'yyyy-MM-dd-hh.mm.ss' )

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001400 with DBSD1400
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1400 PROCEDURE FOR DBSD1400
     p_lvi_doc_id 			= :il_current_document_id,
     p_lvi_create_dt 		= :ls_date,
     p_lvs_status			= :ls_status,
	p_lvs_type 				= :arg_s_type,
	p_lvs_loc  				= :ls_location,
	p_lvi_num 				= :arg_i_num_pages,
	p_lvi_batch_id			= :il_current_batch_id,
	p_lvs_reject 			= :arg_s_reject,
	p_lvs_image_type_code = :ls_image_type
	USING gnv_tr_db2;
	
EXECUTE DBSD1400;

IF gnv_tr_db2.SQLCode <> 0 AND &
   gnv_tr_db2.SQLCode <> 100 THEN
   CLOSE DBSD1400;
   RETURN -1

END IF

//TPR 47353 06/11/2021 DTB  Added Close of cursors
CLOSE DBSD1400;

RETURN ll_rc// TPR 47353
//RETURN 1

end function

public function double of_new_document_page (integer arg_i_page_num, integer arg_i_page_res, string arg_s_page_file, string arg_s_page_dir, long arg_l_image_id);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/
//TPR 39058, Convert li_rc from integer to long

integer ll_rc											//TPR 39058

ll_rc = 0												//TPR 39058

ll_rc =  THIS.of_new_page_id ()					//TPR 39058

IF ll_rc = -1 THEN									//TPR 39058
   RETURN -1
END IF

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001399 with DBSD1399
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1399 PROCEDURE FOR DBSD1399
     p_lvi_page_id 	= :il_current_page_id,
	p_lvi_doc_id 	= :il_current_document_id,
	lp_vi_batch_id	= :il_current_batch_id,
	p_vi_page_num 	= :arg_i_page_num,
	p_lvi_page_res  = :arg_i_page_res,
	p_lvs_page_file = :arg_s_page_file,
	p_lvs_page_dir	= :arg_s_page_dir,
	p_lvn_image_id  = :arg_l_image_id
	USING gnv_tr_db2;

EXECUTE DBSD1399;

IF gnv_tr_db2.SQLCode <> 0 AND &
   gnv_tr_db2.SQLCode <> 100 THEN
   CLOSE DBSD1399;
   RETURN -1

END IF

//TPR 47353 06/11/2021 DTB  Added Close of cursors
CLOSE DBSD1399;

RETURN 0
end function

public function integer of_new_image_batch_cntrl (double arg_l_batch_id, string arg_s_batch_status, datetime arg_dt_form_dt, datetime arg_dt_create_dt, string arg_s_oper_id, string arg_s_company_num, string arg_s_division_num, string arg_s_local_office_code, string arg_s_phys_loc, string arg_s_desc, integer arg_i_batch_doc_counter);/*******************************************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  01/01/05   RFM  37010  Initial Deployment                                   *
*  04/19/06   SF   35380  Display Error Message       
*  03/26/2021 SBW TPR 47353 03/26/2021 - Replace pa_A0001398 with DBSD1398
*                            TPR 47353 03/26/2021- Replace SQLCA with gnv_tr_db2
*                                                                              *
*******************************************************************************/

string  ls_error

string ls_date1, ls_date2

//TPR 47353 06/11/2021 DTB  date changed to string
// format date 2021-06-15-15.04.45.072000
ls_date1 = string( arg_dt_form_dt, 'yyyy-MM-dd-hh.mm.ss' )
ls_date2 = string( arg_dt_create_dt, 'yyyy-MM-dd-hh.mm.ss' )

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001398 with DBSD1398
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1398 PROCEDURE FOR DBSD1398
     p_lvi_batch_id 				= :arg_l_batch_id,
	p_lv_batch_status 		= :arg_s_batch_status,
	p_lvd_form_dt 				= :ls_date1,
	p_lvd_create_dt 			= :ls_date2,
	p_lv_oper_id   				= :arg_s_oper_id,
	p_lv_company_num 		= :arg_s_company_num,
	p_lv_division_num 		= :arg_s_division_num,
	p_lv_local_office_code 	= :arg_s_local_office_code,
	p_lv_phys_loc 				= :arg_s_phys_loc,
	p_lv_desc 					= :arg_s_desc,
	p_lvi_batch_doc_counter 	= :arg_i_batch_doc_counter
	USING gnv_tr_db2;
	
EXECUTE DBSD1398;

IF (gnv_tr_db2.SQLCODE <> 0 AND &
    gnv_tr_db2.SQLCODE <> 100 ) THEN
	// 06/21/2021 DTB TPR 47353  - Converting to DB2 changes - changed error message
	ls_error = "nvo_image_cntrl, of_new_image_batch_cntrl, DBSD1398: " + gnv_tr_db2.SQLERRTEXT
   CLOSE DBSD1398;
	MessageBox ("Error", ls_error, StopSign!)
   RETURN -1
END IF

CLOSE DBSD1398;


RETURN 0




end function

public function DOUBLE of_get_batch_id ();RETURN il_current_batch_id
end function

private function DOUBLE of_increment_image_cntrl (integer arg_i_increment_type);/***********************************************************
*                                                                              *
*    Date    Init   TPR    Description                                         *
*  --------  ----  -----  ---------------------------------------------------  *
*  06/21/2021 DTB TPR 47353  - Converting to DB2 changes
************************************************************/

DOUBLE  ll_value

//TPR 47353 03/26/2021 Suresh W - Replace pa_A0001397 with DBSD1397
//TPR 47353 03/26/2021 Suresh W - Replace SQLCA with gnv_tr_db2
DECLARE DBSD1397 PROCEDURE FOR DBSD1397
   P_LVI_INPUT_PARM = :arg_i_increment_type
   USING gnv_tr_db2;
	
EXECUTE DBSD1397;

IF gnv_tr_db2.SQLCode <> 0 THEN
   CLOSE DBSD1397;
   RETURN -1

END IF

FETCH DBSD1397 into :ll_value;

// Check if FETCH was successful
IF (gnv_tr_db2.SQLCODE <> 0) THEN
   CLOSE DBSD1397;
   RETURN -1
END IF

CLOSE DBSD1397;


RETURN ll_value
end function

on nvo_image_cntrl.create
call super::create
TriggerEvent( this, "constructor" )
end on

on nvo_image_cntrl.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

