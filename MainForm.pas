unit MainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  CalculatorLogic;

type

  { TFrmMain }

  TFrmMain = class(TForm)
    Btn7: TButton;
    Btn8: TButton;
    Btn9: TButton;
    BtnDiv: TButton;
    Btn4: TButton;
    Btn5: TButton;
    Btn6: TButton;
    BtnMul: TButton;
    Btn1: TButton;
    Btn2: TButton;
    Btn3: TButton;
    BtnSub: TButton;
    Btn0: TButton;
    Btn00: TButton;
    BtnDot: TButton;
    BtnAdd: TButton;
    BtnEqual: TButton;
    BtnTotal: TButton;
    BtnSubtotal: TButton;
    BtnClear: TButton;
    BtnTaxPlus: TButton;
    BtnTaxMinus: TButton;
    BtnCost: TButton;
    BtnSell: TButton;
    BtnMargin: TButton;
    BtnMAdd: TButton;
    BtnMSub: TButton;
    BtnRMCM: TButton;
    BtnGT: TButton;
    DispMain: TEdit;
    MemoTape: TMemo;
    RGRounding: TRadioGroup;
    RGDecimal: TRadioGroup;
    procedure BtnDigitClick(Sender: TObject);
    procedure BtnDotClick(Sender: TObject);
    procedure BtnAddClick(Sender: TObject);
    procedure BtnSubClick(Sender: TObject);
    procedure BtnMulClick(Sender: TObject);
    procedure BtnDivClick(Sender: TObject);
    procedure BtnEqualClick(Sender: TObject);
    procedure BtnTotalClick(Sender: TObject);
    procedure BtnSubtotalClick(Sender: TObject);
    procedure BtnClearClick(Sender: TObject);
    procedure BtnTaxPlusClick(Sender: TObject);
    procedure BtnTaxMinusClick(Sender: TObject);
    procedure BtnCostClick(Sender: TObject);
    procedure BtnSellClick(Sender: TObject);
    procedure BtnMarginClick(Sender: TObject);
    procedure BtnMAddClick(Sender: TObject);
    procedure BtnMSubClick(Sender: TObject);
    procedure BtnRMCMClick(Sender: TObject);
    procedure BtnGTClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure RGDecimalSelectionChanged(Sender: TObject);
    procedure RGRoundingSelectionChanged(Sender: TObject);
  private
    FLogic: TCalculatorLogic;
    FLastMemoryClick: TDateTime;
    procedure UpdateDisplay;
  public

  end;

var
  FrmMain: TFrmMain;

implementation

{$R *.lfm}

{ TFrmMain }

procedure TFrmMain.FormCreate(Sender: TObject);
begin
  FLogic := TCalculatorLogic.Create;
  UpdateDisplay;
end;

procedure TFrmMain.FormDestroy(Sender: TObject);
begin
  FLogic.Free;
end;

procedure TFrmMain.UpdateDisplay;
begin
  DispMain.Text := FLogic.CurrentInput;
  MemoTape.Lines.Assign(FLogic.Tape);
  // Scroll to bottom
  MemoTape.SelStart := Length(MemoTape.Text);
end;

procedure TFrmMain.BtnDigitClick(Sender: TObject);
begin
  FLogic.Digit((Sender as TButton).Caption);
  UpdateDisplay;
end;

procedure TFrmMain.BtnDotClick(Sender: TObject);
begin
  FLogic.DecimalPoint;
  UpdateDisplay;
end;

procedure TFrmMain.BtnAddClick(Sender: TObject);
begin
  FLogic.Add;
  UpdateDisplay;
end;

procedure TFrmMain.BtnSubClick(Sender: TObject);
begin
  FLogic.Subtract;
  UpdateDisplay;
end;

procedure TFrmMain.BtnMulClick(Sender: TObject);
begin
  FLogic.Multiply;
  UpdateDisplay;
end;

procedure TFrmMain.BtnDivClick(Sender: TObject);
begin
  FLogic.Divide;
  UpdateDisplay;
end;

procedure TFrmMain.BtnEqualClick(Sender: TObject);
begin
  FLogic.PerformEquals;
  UpdateDisplay;
end;

procedure TFrmMain.BtnTotalClick(Sender: TObject);
begin
  FLogic.Total;
  UpdateDisplay;
end;

procedure TFrmMain.BtnSubtotalClick(Sender: TObject);
begin
  FLogic.Subtotal;
  UpdateDisplay;
end;

procedure TFrmMain.BtnClearClick(Sender: TObject);
begin
  // Handle single clear or double clear for Clear All
  FLogic.Clear;
  UpdateDisplay;
end;

procedure TFrmMain.BtnTaxPlusClick(Sender: TObject);
begin
  FLogic.TaxPlus;
  UpdateDisplay;
end;

procedure TFrmMain.BtnTaxMinusClick(Sender: TObject);
begin
  FLogic.TaxMinus;
  UpdateDisplay;
end;

procedure TFrmMain.BtnCostClick(Sender: TObject);
begin
  FLogic.EnterCost;
  UpdateDisplay;
end;

procedure TFrmMain.BtnSellClick(Sender: TObject);
begin
  FLogic.EnterSell;
  UpdateDisplay;
end;

procedure TFrmMain.BtnMarginClick(Sender: TObject);
begin
  FLogic.EnterMargin;
  UpdateDisplay;
end;

procedure TFrmMain.BtnMAddClick(Sender: TObject);
begin
  FLogic.MemoryAdd;
  UpdateDisplay;
end;

procedure TFrmMain.BtnMSubClick(Sender: TObject);
begin
  FLogic.MemorySubtract;
  UpdateDisplay;
end;

procedure TFrmMain.BtnRMCMClick(Sender: TObject);
begin
  if Now - FLastMemoryClick < EncodeTime(0, 0, 0, 500) then
  begin
    FLogic.MemoryClear;
  end
  else
  begin
    FLogic.MemoryRecall;
  end;
  FLastMemoryClick := Now;
  UpdateDisplay;
end;

procedure TFrmMain.BtnGTClick(Sender: TObject);
begin
  FLogic.GTEnabled := not FLogic.GTEnabled;
  if FLogic.GTEnabled then BtnGT.Caption := 'GT [ON]' else BtnGT.Caption := 'GT [OFF]';
end;

procedure TFrmMain.RGDecimalSelectionChanged(Sender: TObject);
begin
  FLogic.DecimalMode := TDecimalMode(RGDecimal.ItemIndex);
end;

procedure TFrmMain.RGRoundingSelectionChanged(Sender: TObject);
begin
  FLogic.RoundingMode := TRoundingMode(RGRounding.ItemIndex);
end;

end.
