unit CalculatorLogic;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math;

type
  TRoundingMode = (rmUp, rm54, rmDown);
  TDecimalMode = (dmF, dm6, dm3, dm2, dm1, dm0, dmA);

  TCalculatorLogic = class
  private
    FAccumulator: Double;
    FOperand: Double;
    FMemory: Double;
    FGrandTotal: Double;
    FCurrentInput: string;
    FIsNewInput: Boolean;
    FLastOperator: char;
    FTaxRate: Double;
    FTape: TStringList;
    FRoundingMode: TRoundingMode;
    FDecimalMode: TDecimalMode;
    FGTEnabled: Boolean;
    FCost: Double;
    FSell: Double;
    FMargin: Double;

    function FormatValue(AValue: Double): string;
    procedure AddToTape(const AText: string; AValue: Double; ASymbol: string);
    function RoundValue(AValue: Double): Double;
  public
    constructor Create;
    destructor Destroy; override;

    procedure Digit(const ADigit: string);
    procedure DecimalPoint;
    procedure Clear;
    procedure ClearAll;

    procedure Add;
    procedure Subtract;
    procedure Multiply;
    procedure Divide;
    procedure PerformEquals;
    procedure Total;
    procedure Subtotal;

    procedure MemoryAdd;
    procedure MemorySubtract;
    procedure MemoryRecall;
    procedure MemoryClear;

    procedure TaxPlus;
    procedure TaxMinus;
    procedure SetTaxRate;

    procedure EnterCost;
    procedure EnterSell;
    procedure EnterMargin;

    property CurrentInput: string read FCurrentInput;
    property Tape: TStringList read FTape;
    property RoundingMode: TRoundingMode read FRoundingMode write FRoundingMode;
    property DecimalMode: TDecimalMode read FDecimalMode write FDecimalMode;
    property GTEnabled: Boolean read FGTEnabled write FGTEnabled;
    property Memory: Double read FMemory;
    property Accumulator: Double read FAccumulator;
  end;

implementation

constructor TCalculatorLogic.Create;
begin
  FTape := TStringList.Create;
  FTaxRate := 0;
  FDecimalMode := dm2;
  FRoundingMode := rm54;
  ClearAll;
end;

destructor TCalculatorLogic.Destroy;
begin
  FTape.Free;
  inherited;
end;

procedure TCalculatorLogic.Clear;
begin
  FCurrentInput := '0';
  FIsNewInput := True;
end;

procedure TCalculatorLogic.ClearAll;
begin
  FAccumulator := 0;
  FOperand := 0;
  FMemory := 0;
  FGrandTotal := 0;
  FLastOperator := #0;
  Clear;
  FTape.Clear;
  FTape.Add('          0. *');
end;

procedure TCalculatorLogic.Digit(const ADigit: string);
begin
  if FIsNewInput then
  begin
    FCurrentInput := ADigit;
    FIsNewInput := False;
  end
  else
  begin
    if Length(FCurrentInput) < 12 then
      FCurrentInput := FCurrentInput + ADigit;
  end;
end;

procedure TCalculatorLogic.DecimalPoint;
begin
  if FIsNewInput then
  begin
    FCurrentInput := '0.';
    FIsNewInput := False;
  end
  else if Pos('.', FCurrentInput) = 0 then
  begin
    FCurrentInput := FCurrentInput + '.';
  end;
end;

function TCalculatorLogic.RoundValue(AValue: Double): Double;
var
  LFactor: Double;
  LDecimals: Integer;
begin
  if FDecimalMode = dmF then Exit(AValue);

  case FDecimalMode of
    dm6: LDecimals := 6;
    dm3: LDecimals := 3;
    dm2: LDecimals := 2;
    dm1: LDecimals := 1;
    dm0: LDecimals := 0;
    dmA: LDecimals := 2; // Add mode is handled differently usually, but here we treat as 2 for rounding
    else LDecimals := 2;
  end;

  LFactor := Power(10, LDecimals);
  case FRoundingMode of
    rmUp: Result := Ceil(AValue * LFactor) / LFactor;
    rm54: Result := SimpleRoundTo(AValue, -LDecimals);
    rmDown: Result := Floor(AValue * LFactor) / LFactor;
  end;
end;

function TCalculatorLogic.FormatValue(AValue: Double): string;
var
  LDec: Integer;
  LFormat: string;
begin
  if FDecimalMode = dmF then
  begin
    Result := FloatToStr(AValue);
    Exit;
  end;

  case FDecimalMode of
    dm6: LDec := 6;
    dm3: LDec := 3;
    dm2: LDec := 2;
    dm1: LDec := 1;
    dm0: LDec := 0;
    dmA: LDec := 2;
    else LDec := 2;
  end;

  LFormat := '###,###,###,##0';
  if LDec > 0 then
    LFormat := LFormat + '.' + StringOfChar('0', LDec);

  Result := FormatFloat(LFormat, AValue);
end;

procedure TCalculatorLogic.AddToTape(const AText: string; AValue: Double; ASymbol: string);
begin
  FTape.Add(Format('%15s %s', [FormatValue(AValue), ASymbol]));
end;

procedure TCalculatorLogic.Add;
var
  LVal: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  if FDecimalMode = dmA then LVal := LVal / 100;

  FAccumulator := FAccumulator + LVal;
  AddToTape('', LVal, '+');
  FCurrentInput := FormatValue(FAccumulator);
  FIsNewInput := True;
end;

procedure TCalculatorLogic.Subtract;
var
  LVal: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  if FDecimalMode = dmA then LVal := LVal / 100;

  FAccumulator := FAccumulator - LVal;
  AddToTape('', LVal, '-');
  FCurrentInput := FormatValue(FAccumulator);
  FIsNewInput := True;
end;

procedure TCalculatorLogic.Multiply;
begin
  FOperand := StrToFloatDef(FCurrentInput, 0);
  FLastOperator := '*';
  AddToTape('', FOperand, 'x');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.Divide;
begin
  FOperand := StrToFloatDef(FCurrentInput, 0);
  FLastOperator := '/';
  AddToTape('', FOperand, '/');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.PerformEquals;
var
  LVal, LResult: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  LResult := 0;
  case FLastOperator of
    '*': LResult := FOperand * LVal;
    '/': if LVal <> 0 then LResult := FOperand / LVal;
  end;

  LResult := RoundValue(LResult);
  AddToTape('', LVal, '=');
  AddToTape('', LResult, '*');

  FCurrentInput := FormatValue(LResult);
  FIsNewInput := True;
  FLastOperator := #0;
end;

procedure TCalculatorLogic.Total;
begin
  AddToTape('', FAccumulator, '*');
  if FGTEnabled then
    FGrandTotal := FGrandTotal + FAccumulator;
  FAccumulator := 0;
  FIsNewInput := True;
end;

procedure TCalculatorLogic.Subtotal;
begin
  AddToTape('', FAccumulator, '<>');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.MemoryAdd;
var
  LVal: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  FMemory := FMemory + LVal;
  AddToTape('', LVal, 'M+');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.MemorySubtract;
var
  LVal: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  FMemory := FMemory - LVal;
  AddToTape('', LVal, 'M-');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.MemoryRecall;
begin
  FCurrentInput := FormatValue(FMemory);
  AddToTape('', FMemory, 'RM');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.MemoryClear;
begin
  FMemory := 0;
  AddToTape('Memory Cleared', 0, 'CM');
  FIsNewInput := True;
end;

procedure TCalculatorLogic.TaxPlus;
var
  LVal, LTax, LTotal: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  LTax := LVal * (FTaxRate / 100);
  LTotal := LVal + LTax;
  AddToTape('', LVal, 'T');
  AddToTape('', LTax, '+T');
  AddToTape('', LTotal, '*');
  FCurrentInput := FormatValue(LTotal);
  FIsNewInput := True;
end;

procedure TCalculatorLogic.TaxMinus;
var
  LVal, LTax, LPrice: Double;
begin
  LVal := StrToFloatDef(FCurrentInput, 0);
  LPrice := LVal / (1 + (FTaxRate / 100));
  LTax := LVal - LPrice;
  AddToTape('', LVal, 'T');
  AddToTape('', LTax, '-T');
  AddToTape('', LPrice, '*');
  FCurrentInput := FormatValue(LPrice);
  FIsNewInput := True;
end;

procedure TCalculatorLogic.SetTaxRate;
begin
  FTaxRate := StrToFloatDef(FCurrentInput, 0);
  FIsNewInput := True;
  FTape.Add('Tax Rate: ' + FloatToStr(FTaxRate) + '%');
end;

procedure TCalculatorLogic.EnterCost;
begin
  FCost := StrToFloatDef(FCurrentInput, 0);
  AddToTape('COST', FCost, '');
  if (FSell <> 0) and (FCost <> 0) then
  begin
    FMargin := (FSell - FCost) / FSell * 100;
    AddToTape('MARGIN%', FMargin, '*');
    FCurrentInput := FormatValue(FMargin);
  end
  else if (FMargin <> 0) and (FCost <> 0) then
  begin
    FSell := FCost / (1 - FMargin / 100);
    AddToTape('SELL', FSell, '*');
    FCurrentInput := FormatValue(FSell);
  end;
  FIsNewInput := True;
end;

procedure TCalculatorLogic.EnterSell;
begin
  FSell := StrToFloatDef(FCurrentInput, 0);
  AddToTape('SELL', FSell, '');
  if (FCost <> 0) and (FSell <> 0) then
  begin
    FMargin := (FSell - FCost) / FSell * 100;
    AddToTape('MARGIN%', FMargin, '*');
    FCurrentInput := FormatValue(FMargin);
  end
  else if (FMargin <> 0) and (FSell <> 0) then
  begin
    FCost := FSell * (1 - FMargin / 100);
    AddToTape('COST', FCost, '*');
    FCurrentInput := FormatValue(FCost);
  end;
  FIsNewInput := True;
end;

procedure TCalculatorLogic.EnterMargin;
begin
  FMargin := StrToFloatDef(FCurrentInput, 0);
  AddToTape('MARGIN%', FMargin, '');
  if (FCost <> 0) and (FMargin <> 0) then
  begin
    FSell := FCost / (1 - FMargin / 100);
    AddToTape('SELL', FSell, '*');
    FCurrentInput := FormatValue(FSell);
  end
  else if (FSell <> 0) and (FMargin <> 0) then
  begin
    FCost := FSell * (1 - FMargin / 100);
    AddToTape('COST', FCost, '*');
    FCurrentInput := FormatValue(FCost);
  end;
  FIsNewInput := True;
end;

end.
