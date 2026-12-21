# Excel VBA sales cleaning

Synthetic data for demonstrating the CleanSales macro in clean-sales.bas.

1. Open vba-sales-sample.csv in desktop Excel and save a copy as an Excel Macro-Enabled Workbook (.xlsm).
2. Press Alt+F11, then File > Import File, and select clean-sales.bas from your local copy.
3. Return to the worksheet containing the sample data. Run CleanSales using Alt+F8.
4. Verify that the region values are trimmed and duplicate OrderID 1002 is removed. The result should have 4 data rows, total revenue 445000 and total profit 83750.

The macro changes the active sheet and removes duplicates by the first column; use a copy. This is a test procedure, not a claim of execution. Excel desktop is required; follow your organization's macro policy.
