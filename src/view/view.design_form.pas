unit view.design_form;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls;

type

  { TDesign_forms }

  TDesign_forms = class(TForm)
    btn_batal: TButton;
    btn_save: TButton;
    ed_alamat: TEdit;
    ed_nama: TEdit;
    Label1: TLabel;
    lbl_alamat: TLabel;
    lbl_nama: TLabel;
    lbl_srv_default: TLabel;
    Panel1: TPanel;
    sa: TEdit;
  private

  public

  end;

var
  Design_forms: TDesign_forms;

implementation

{$R *.lfm}

end.

