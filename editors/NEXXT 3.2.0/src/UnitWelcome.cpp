//---------------------------------------------------------------------------

#include <vcl.h>
#pragma hdrstop

#include "UnitWelcome.h"
#include "UnitMain.h"
//---------------------------------------------------------------------------
#pragma package(smart_init)
#pragma resource "*.dfm"
TFormWelcome *FormWelcome;
//---------------------------------------------------------------------------
__fastcall TFormWelcome::TFormWelcome(TComponent* Owner)
	: TForm(Owner)
{
}
//---------------------------------------------------------------------------
void __fastcall TFormWelcome::Button1Click(TObject *Sender)
{
	ShellExecute(NULL, "open", "https://ko-fi.com/frankengraphics", "", NULL, SW_RESTORE);
	
}
//---------------------------------------------------------------------------
void __fastcall TFormWelcome::Button2Click(TObject *Sender)
{
	ShellExecute(NULL, "open", "https://www.patreon.com/frankengraphics", "", NULL, SW_RESTORE);	
}
//---------------------------------------------------------------------------
void __fastcall TFormWelcome::FormCreate(TObject *Sender)
{
	StaticText2->Caption = AnsiString("- CHR Editor: now resizable by mouse")
	+ "\n- CHR Editor: 'change tile' actions now wrap around the tileset"
	+ "\n- Gradient strip && accompanying 'pattern paint'-mode"
	+ "\n- Action: pin/unpin various toolboxes"
	+ "\n- Action: Set empty map spaces to null tile [Alt + U]"
	+ "\n- More presets for the brush editor [Shift + F4]"
	+ "\n- Various improvements && bugfixes: See changelog for details."
	;
	StaticText3->Caption = AnsiString("- Breakout toolbox w. more options for 'pattern paint' mode")
	+ "\n- Improvements to the Tiles [F3] tab"
	+ "\n- System palette librarian / browser"
	+ "\n- Basic export parser for metatile-based maps"
	+ "\n- Fixes to user-reported problems"
	;
	StaticText1->Caption = AnsiString("Thanks for using NEXXT! It's free && open source.")
	+ "\nHowever, it takes lots of time to develop,"
	+ " which wouldn't be possible for me on a normal dayjob."
	+ "\n\nIf possible, consider donating on ko-fi or subscribing to my patreon to help."
	+ " Thanks!  /FrankenGraphics"
	;
	StaticText4->Caption = AnsiString("Special thanks to:")
	+ "\nJo, Ratttz, Tursilion"
	+ "\nwho donated or joined"
	+ "\nsince last version.";
}
//---------------------------------------------------------------------------


void __fastcall TFormWelcome::FormClose(TObject *Sender,
      TCloseAction &Action)
{
	FormMain->CreateWelcomeConfig();
}
//---------------------------------------------------------------------------

