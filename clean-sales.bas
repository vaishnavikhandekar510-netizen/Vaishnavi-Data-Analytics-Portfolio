Attribute VB_Name = "SalesCleaning"
Option Explicit
' Active sheet: headers in row 1; order ID in column A.
Sub CleanSales()
    Dim ws As Worksheet, lastRow As Long, lastCol As Long, c As Range
    Set ws = ActiveSheet
    lastRow = ws.Cells(ws.Rows.Count, 1).End(xlUp).Row
    lastCol = ws.Cells(1, ws.Columns.Count).End(xlToLeft).Column
    If lastRow < 2 Then Exit Sub
    For Each c In ws.Range(ws.Cells(2, 1), ws.Cells(lastRow, lastCol))
        If VarType(c.Value) = vbString And Not c.HasFormula Then c.Value = Trim(c.Value)
    Next c
    ws.Range(ws.Cells(1, 1), ws.Cells(lastRow, lastCol)).RemoveDuplicates Columns:=1, Header:=xlYes
End Sub
