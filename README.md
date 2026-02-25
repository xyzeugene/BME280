# Sharp EL-1801 Calculator Emulation

This is a Lazarus/Free Pascal project that emulates the Sharp EL-1801 10-key printing calculator.

## Features

- **10-key Layout**: Standard keyboard layout for professional calculations.
- **12-digit Display**: Accurate representation of the fluorescent display.
- **Tape Output**: Digital emulation of the paper roll (Tape).
- **Special Functions**:
  - Cost, Sell, Margin calculations.
  - Tax+ and Tax- functions.
  - Memory functions (M+, M-, RM/CM).
  - Grand Total (GT) support.
  - Rounding selector (Up, 5/4, Down).
  - Decimal selector (F, 6, 3, 2, 1, 0, Add Mode).

## How to Build

1. Install [Lazarus IDE](https://www.lazarus-ide.org/).
2. Open `SharpEL1801.lpi` in Lazarus.
3. Press `F9` or select `Run > Build` to compile.

## Project Structure

- `SharpEL1801.lpi`: Lazarus Project Information.
- `SharpEL1801.lpr`: Main program source.
- `MainForm.pas` / `.lfm`: Main form UI and event handling.
- `CalculatorLogic.pas`: Core calculator logic (separated for testability).
- `TestCalculatorLogic.pas`: Unit tests for the calculator logic.

## Testing

To run the unit tests:
```bash
fpc TestCalculatorLogic.pas
./TestCalculatorLogic
```
