$PBExportHeader$uo_geturl.sru
forward
global type uo_geturl from internetresult
end type
end forward

global type uo_geturl from internetresult
end type
global uo_geturl uo_geturl

type variables

//TPR 47693 CWR 3950, Setup access code for bscan application -- Add uo_geturl.sru from 2022 chg
end variables

forward prototypes
public function integer internetdata (blob data)
end prototypes

public function integer internetdata (blob data);
//TPR 47665  CWR 3950, Setup access code for ccs application (+T47664)  start
gs_geturl = String(data, EncodingAnsi!)

return 0
end function

on uo_geturl.create
call super::create
TriggerEvent( this, "constructor" )
end on

on uo_geturl.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

