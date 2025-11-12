$PBExportHeader$uo_progressbar_horizontal.sru
$PBExportComments$RCB 12/09/2014
forward
global type uo_progressbar_horizontal from userobject
end type
type hpb_1 from hprogressbar within uo_progressbar_horizontal
end type
type st_1 from statictext within uo_progressbar_horizontal
end type
end forward

global type uo_progressbar_horizontal from userobject
integer width = 951
integer height = 80
long backcolor = 67108864
string text = "none"
long tabtextcolor = 33554432
long picturemaskcolor = 536870912
hpb_1 hpb_1
st_1 st_1
end type
global uo_progressbar_horizontal uo_progressbar_horizontal

forward prototypes
public subroutine of_setposition (integer ai_position)
public subroutine of_settext (string as_text)
end prototypes

public subroutine of_setposition (integer ai_position);// ======================================================
// WHEN        WHO  WHY
// ----------  ---  -------------------------------------
// 12/09/2014  RCB  Set the position of the progress bar.
// ======================================================

hpb_1.Position = ai_position
end subroutine

public subroutine of_settext (string as_text);// ===============================================================
// WHEN        WHO  WHY
// ----------  ---  ----------------------------------------------
// 12/09/2014  RCB  Set the (completion) text of the progress bar.
// ===============================================================

st_1.Text = as_text
end subroutine

on uo_progressbar_horizontal.create
this.hpb_1=create hpb_1
this.st_1=create st_1
this.Control[]={this.hpb_1,&
this.st_1}
end on

on uo_progressbar_horizontal.destroy
destroy(this.hpb_1)
destroy(this.st_1)
end on

type hpb_1 from hprogressbar within uo_progressbar_horizontal
integer width = 951
integer height = 80
integer transparency = 50
unsignedinteger maxposition = 100
integer setstep = 10
end type

type st_1 from statictext within uo_progressbar_horizontal
integer y = 10
integer width = 951
integer height = 70
integer textsize = -10
integer weight = 700
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long textcolor = 33554432
long backcolor = 67108864
alignment alignment = center!
boolean focusrectangle = false
end type

