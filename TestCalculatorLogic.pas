program TestCalculatorLogic;

{$mode objfpc}{$H+}

uses
  SysUtils, CalculatorLogic;

var
  Calc: TCalculatorLogic;
  Failures: Integer = 0;

procedure Assert(Condition: Boolean; const Msg: string);
begin
  if not Condition then
  begin
    WriteLn('FAIL: ', Msg);
    Inc(Failures);
  end
  else
    WriteLn('PASS: ', Msg);
end;

procedure TestBasicArithmetic;
begin
  WriteLn('Testing Basic Arithmetic...');
  Calc.ClearAll;
  Calc.Digit('1');
  Calc.Digit('0');
  Calc.Add;
  Assert(Calc.Accumulator = 10, 'Accumulator should be 10 after adding 10');

  Calc.Digit('5');
  Calc.Add;
  Assert(Calc.Accumulator = 15, 'Accumulator should be 15 after adding 5');

  Calc.Digit('3');
  Calc.Subtract;
  Assert(Calc.Accumulator = 12, 'Accumulator should be 12 after subtracting 3');
end;

procedure TestMultiplication;
begin
  WriteLn('Testing Multiplication...');
  Calc.ClearAll;
  Calc.Digit('6');
  Calc.Multiply;
  Calc.Digit('7');
  Calc.PerformEquals;
  Assert(Calc.CurrentInput = '42.00', '6 * 7 should be 42.00');
end;

procedure TestTax;
begin
  WriteLn('Testing Tax...');
  Calc.ClearAll;
  Calc.Digit('1');
  Calc.Digit('0');
  Calc.SetTaxRate; // Set Tax to 10%

  Calc.Digit('1');
  Calc.Digit('0');
  Calc.Digit('0');
  Calc.TaxPlus;
  Assert(Calc.CurrentInput = '110.00', '100 + 10% tax should be 110.00');
end;

procedure TestCostSellMargin;
begin
  WriteLn('Testing Cost/Sell/Margin...');
  Calc.ClearAll;
  // Calculate Sell from Cost=80, Margin=20%
  Calc.Digit('8');
  Calc.Digit('0');
  Calc.EnterCost;
  Calc.Digit('2');
  Calc.Digit('0');
  Calc.EnterMargin;
  Assert(Calc.CurrentInput = '100.00', 'Sell should be 100.00 for Cost 80 and Margin 20%');
end;

begin
  Calc := TCalculatorLogic.Create;
  try
    TestBasicArithmetic;
    TestMultiplication;
    TestTax;
    TestCostSellMargin;
  finally
    Calc.Free;
  end;

  if Failures = 0 then
    WriteLn('All tests passed!')
  else
  begin
    WriteLn('Some tests failed!');
    Halt(1);
  end;
end.
