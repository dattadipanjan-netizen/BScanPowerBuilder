$PBExportHeader$w_login_error.srw
forward
global type w_login_error from window
end type
type mle_1 from multilineedit within w_login_error
end type
type cb_1 from commandbutton within w_login_error
end type
end forward

global type w_login_error from window
integer width = 2843
integer height = 1552
boolean titlebar = true
string title = "BSCAN Install"
boolean controlmenu = true
windowtype windowtype = response!
long backcolor = 67108864
string icon = "AppIcon!"
boolean center = true
mle_1 mle_1
cb_1 cb_1
end type
global w_login_error w_login_error

on w_login_error.create
this.mle_1=create mle_1
this.cb_1=create cb_1
this.Control[]={this.mle_1,&
this.cb_1}
end on

on w_login_error.destroy
destroy(this.mle_1)
destroy(this.cb_1)
end on

type mle_1 from multilineedit within w_login_error
integer x = 123
integer y = 88
integer width = 2587
integer height = 1036
integer taborder = 10
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
long textcolor = 33554432
string text = "There is an issue with BSCAN install.~r~n~r~nSteps on how to reinstall BSCAN.~r~n1. Rename folder c:\ccs_tools_bscan to c:\ccs_tools_bscan_x~r~n2. Restart PC.  Not shutdown.  Restart.~r~n3. Submit ITRC Software Request for Bscan.  This will push package name CCS BScan to Software Center.~r~n4. If you need QAI, Submit ITRC Software Request for QAI.  This will push package name CCS QAI to Software Center.~r~n5. Wait about 15 to 30 minutes for ITRC to be processed. Then go to Software Center.~r~n6. Install package that is specifically named CCS Bscan.  Note: If package button says uninstall vs install, that’s ok.  Click on button.  It will change to Install.  Click on Install button.~r~n7.  Manually create BScan Desktop Shortcut (C:\CCS_Tool_BSCAN\bscan.exe)"
boolean border = false
borderstyle borderstyle = stylelowered!
end type

type cb_1 from commandbutton within w_login_error
integer x = 1166
integer y = 1260
integer width = 402
integer height = 112
integer taborder = 10
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Arial"
string text = "OK"
end type

event clicked;
close ( parent )
end event

